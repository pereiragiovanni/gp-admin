import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { delay: { type: Number, default: 0 } }

  submit() {
    if (this.delayValue > 0) {
      clearTimeout(this.timeout)
      this.timeout = setTimeout(() => this.element.requestSubmit(), this.delayValue)
    } else {
      this.element.requestSubmit()
    }
  }

  clear(event) {
    event.preventDefault()
    window.location = this.element.action.split("?")[0]
  }
}
