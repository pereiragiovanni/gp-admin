import { Turbo } from "@hotwired/turbo-rails"

const BUTTON_BASE = "whitespace-nowrap inline-flex items-center justify-center rounded-md font-medium transition-colors px-4 py-2 h-9 text-sm focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-ring"
const BUTTON_OUTLINE = "border border-input bg-background shadow-sm hover:bg-accent hover:text-accent-foreground"
const BUTTON_DESTRUCTIVE = "bg-destructive text-white shadow-sm hover:bg-destructive/90"

Turbo.config.forms.confirm = (message) => {
  return new Promise((resolve) => {
    const dialog = document.createElement("dialog")
    dialog.className = "fixed left-[50%] top-[50%] z-50 w-[calc(100%-2rem)] max-w-md translate-x-[-50%] translate-y-[-50%] gap-4 border bg-background p-6 shadow-lg rounded-lg backdrop:bg-background/80 backdrop:backdrop-blur-sm open:animate-in open:fade-in-0 open:zoom-in-95"

    dialog.innerHTML = `
      <p class="text-sm text-gray-700 mb-6">${message}</p>
      <div class="flex justify-end gap-3">
        <button type="button" value="cancel" class="${BUTTON_BASE} ${BUTTON_OUTLINE}">Cancelar</button>
        <button type="button" value="confirm" class="${BUTTON_BASE} ${BUTTON_DESTRUCTIVE}">Confirmar</button>
      </div>
    `

    dialog.querySelector('[value="cancel"]').addEventListener("click", () => dialog.close())
    dialog.querySelector('[value="confirm"]').addEventListener("click", () => dialog.close("confirm"))
    dialog.addEventListener("click", (e) => {
      if (e.target === dialog) dialog.close()
    })

    dialog.addEventListener("close", () => {
      resolve(dialog.returnValue === "confirm")
      dialog.remove()
      document.body.classList.remove("overflow-hidden")
    })

    document.body.appendChild(dialog)
    document.body.classList.add("overflow-hidden")
    dialog.showModal()
  })
}
