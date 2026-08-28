class RubyUiFormBuilder < ActionView::Helpers::FormBuilder
  def ruby_ui_input(method, type: :text, **options)
    id = options.delete(:id) { field_id(method) }
    value = options.delete(:value) { object.public_send(method) }

    @template.Input(type: type, name: field_name(method), id: id, value: value, **options)
  end

  def ruby_ui_password(method, **options)
    id = options.delete(:id) { field_id(method) }

    @template.InputPassword(name: field_name(method), id: id, **options)
  end

  def ruby_ui_switch(method, **options)
    id = options.delete(:id) { field_id(method) }
    checked = options.delete(:checked) { object.public_send(method) }

    @template.Switch(name: field_name(method), id: id, checked: checked, **options)
  end
end
