import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="cursor-to-end"
// Moves the caret to the end of the value when the input receives focus —
// useful for fields the browser autofocuses on dialog open (native <dialog>
// autofocus places the caret at position 0 by default).
export default class extends Controller {
  toEnd() {
    const el = this.element
    requestAnimationFrame(() => el.setSelectionRange(el.value.length, el.value.length))
  }
}
