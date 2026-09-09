# GP Admin — Guia de Padrões do Projeto

Base reusada pelo Giovanni pra novos serviços de cliente. Rails 8.1, PostgreSQL, componentes RubyUI (Phlex) + views em ERB, Tailwind CSS v4, Turbo + Stimulus, Solid Queue/Cache/Cable, Active Storage.

## Regra #1: sempre usar componentes RubyUI existentes

Antes de escrever `<input>`, `<select>`, `<button>` puro ou CSS do zero, verificar `app/components/ruby_ui/` — se já existe um componente pronto (`Input`, `Select`, `Button`, `Card`, `Badge`, `Dialog`, `DataTable`...), usar ele em vez de HTML cru. Não criar componente customizado paralelo pra algo que o RubyUI já resolve.

Se o componente existe na gem mas ainda não foi instalado no projeto: `bin/rails generate ruby_ui:component <nome>` (copia o código pra `app/components/ruby_ui/` e os Stimulus controllers pra `app/javascript/controllers/ruby_ui/` — vira código nosso, editável).

Componentes que renderizam a partir do **retorno** do bloco (não do efeito colateral, ex: `SelectValue`) só aceitam bloco de uma linha (`{ }`) com uma expressão simples — se precisar de lógica condicional, computa a string numa variável Ruby antes e passa ela pro bloco.

## Regra #2: sempre priorizar helper do Rails antes de HTML cru

`label_tag`/`f.label` em vez de `<label>`, `link_to` em vez de `<a href>`, `form_with` em vez de `<form>`, `button_to`/`f.submit` em vez de `<button>` de submit manual, etc. Mesma lógica da Regra #1: o framework já resolve isso (helper de `for=`/`id=` corretos, CSRF token, sanitização) — só escreve tag HTML pura quando não existe helper Rails equivalente pro que está sendo feito.

## Regra #3: nunca fazer query em view

`Model.find`, `Model.order.each`, `Model.where`... nada disso na view — view é só pra mostrar. Toda query mora no controller, populada em `@` (ex: `@categories = Category.order(:name)` num `before_action`), a view só itera/lê o que já veio pronto.

## Estilo de código

- Pensar como dev sênior: considerar trade-off de arquitetura, evitar solução ingênua — mas também evitar over-engineering (YAGNI). Resolver o problema de hoje, não o hipotético de amanhã.
- Em caso de dúvida sobre uma decisão (arquitetura, nome de campo, comportamento visual, o que popular num filtro), perguntar antes de implementar — não assumir.
- Seguir o padrão que já existe no projeto antes de inventar um novo (nome de partial, estrutura de controller, i18n, Stimulus controller).

## Padrão de listagem

Estabelecido em `users` — usar como referência pra qualquer listagem nova (o cliente que herdar essa base provavelmente vai ter as próprias, tipo produtos/pedidos/categorias):

- **Sem tabela HTML** — usa `Card` do RubyUI. Pensa mobile/tablet-first, não só desktop.
- **1 card por linha** (não grid de N colunas) — o conteúdo interno do card se reorganiza (empilha) em tela pequena via flex responsivo, mas nunca vira grid lado a lado.
- **Campos de meta-informação (telefone/perfil/data...) usam `grid` com largura fixa por coluna** (ex: `sm:grid-cols-[140px_140px_160px]`), não `flex flex-wrap` — com `flex-wrap`, cada campo ocupa só a largura do próprio conteúdo, então a coluna seguinte começa numa posição X diferente em cada card (um nome de perfil mais longo desalinha tudo). Grid de largura fixa mantém as colunas alinhadas entre todos os cards, como se fosse tabela.
- **Resultados dentro de `turbo_frame_tag`** (ex: `turbo_frame_tag "users"` em `_list.html.erb`) — filtro e paginação atualizam só essa área, sem recarregar a página inteira. O form de filtro fica *fora* do frame (partial separado), então precisa apontar pro frame explicitamente com `data: { turbo_frame: "users" }` no `form_with` — qualquer link/form que já nasce *dentro* do frame (como a paginação) não precisa disso, mira automático. Trade-off: a URL não é atualizada nessa navegação (sem `data-turbo-action: advance`), então F5 na página perde o filtro visualmente — decisão consciente, avaliar caso a caso se compensa adicionar o `advance`.
- **Filtros**: card com título ("Filtros") + campos `Input`/`Select` do RubyUI, form GET, auto-submit via `app/javascript/controllers/filters_controller.js` (Stimulus compartilhado — não escrever JS de filtro novo, reusar esse).
- **Query de filtro**: cada campo filtrável vira um scope no model, que se auto-desliga quando o valor está em branco (`if x.present?` dentro do scope) — Rails ignora a condição e mantém a chain se o scope retornar `nil`. Controller só encadeia: `User.search(...).filter_by_role(...).filter_by_active(...)`, sem nenhum `if` visível no controller.
- **`before_action :load_user`** (ou equivalente) pra ações que operam num registro específico (`update`, `destroy`...) — não repete `Model.find(params[:id])` dentro de cada action.
- **Carregar a lista pra re-renderizar é chamada manual no fim de cada action, não callback**: `index` calcula `@page` a partir de `params[:page]` e chama `load_users`; `create`/`update`/`destroy` fazem o mesmo (com `@page = 1` em `create`, já que sempre volta pro início) antes do `respond_to`. Não dá pra usar `after_action` aqui — ele roda **depois** que a action já renderizou (implícito ou via `respond_to`), então uma variável de instância setada nele nunca chega na view daquele mesmo request (`undefined method 'each' for nil`). A repetição de `@page = ...` + `load_users` em cada action é o preço de manter o dado disponível a tempo do render.
- **`*_params` (strong params) sempre por último** nos métodos privados do controller — depois de `load_*`/`filtered_*`.
- **Paginação**: `DataTablePagination`/`DataTablePaginationBar` (RubyUI), sempre passando `query:` com os filtros ativos — senão perde o filtro ao trocar de página.
- **Selects com `params[...]` sem model**: sempre passar `selected:` explícito (o helper `f.select`/o `SelectValue` não infere sozinho o valor atual a partir da URL).
- **Placeholder de campo**: escreve o texto direto no componente (`placeholder: "..."`), não passa por i18n — é texto instrutivo, não conteúdo central da tela.

## Avatar sem foto

`avatar_src(user)` (`app/helpers/avatar_helper.rb`) — nunca usa ícone genérico nem imagem estática de fallback. Sem foto anexada, gera um SVG (inicial do nome + cor consistente por usuário, estilo Gmail) e devolve como data URI, usável em qualquer `image_tag`. Sempre retorna algo utilizável como `src=` de uma tag `<img>` de verdade — importante porque a tela de settings troca `img.src` via JS ao trocar de foto (`avatar_preview_controller.js`), então o fallback não pode ser uma `<div>`.

## Migrations

Ordem das colunas em `create_table`: **FK (`references`) primeiro**, depois `active` (quando a tabela tiver), depois `name`/`slug`/qualquer outra — é o padrão do Giovanni pra toda tabela nova.

## Ação de deletar (destroy)

Usa `link_to path, data: { turbo_method: :delete, turbo_confirm: "..." }`, nunca `button_to`. `Button` (RubyUI) sempre renderiza `<button>` — colocar ele dentro do bloco de um `button_to` gera `<button>` dentro de `<button>` (HTML inválido, quebra o clique/confirm). `data-turbo-method`/`data-turbo-confirm` funcionam em cima de link (`<a href>`), que é o que o Turbo intercepta — não precisa de form nem de `button_to`. Padrão já usado no logout (`DropdownMenuItem(href: ..., data_turbo_method: "delete")`).

## Caixa de confirmação (`data-turbo-confirm`)

Não usa o `confirm()` nativo do navegador (feio, sem estilo). `app/javascript/turbo_confirm.js` sobrescreve `Turbo.config.forms.confirm` **uma vez, globalmente** — qualquer `data: { turbo_confirm: "..." }` do sistema inteiro (existente ou futuro) já usa o modal estilizado automaticamente, sem precisar tocar em cada link. Não confundir com `AlertDialog` do RubyUI (que exige declarar Trigger/Content manualmente em cada lugar) — a solução aqui é no nível do Turbo, não um componente por uso.

## Switch (toggle) — cor não segue `--primary`

`app/components/ruby_ui/switch/switch.rb` usa `has-checked:bg-green-500` (não `bg-primary` como vem por padrão da gem). "Ligado/desligado" é convenção universal de UX (verde = on, cinza = off) — diferente de botão/link/badge, que fazem sentido seguir a cor de marca. Vale pra qualquer switch do sistema, não só o campo `active`.

## Linha de conexão da árvore no submenu da sidebar

`app/views/shared/_nav_items.html.erb` — cada item filho desenha **só o pedaço da linha que é dele** (metade de cima sempre, metade de baixo só se não for o último item), em vez de 1 linha "tronco" compartilhada com fim em pixel fixo (`bottom-4` chutado). Isso fecha certinho não importa quantos itens o submenu tenha — o chute em pixel só funciona por acaso pra uma quantidade específica de itens.

## Banco de dados

**Nunca** rodar migration, `db:migrate`, `db:rollback`, `db:reset`, alterar `schema.rb` ou mexer em dado direto no banco sem confirmação explícita do Giovanni antes.
