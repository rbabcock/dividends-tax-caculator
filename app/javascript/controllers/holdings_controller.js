import { Controller } from "@hotwired/stimulus"

// Adds and removes stock rows in the dividend form.
export default class extends Controller {
  static targets = ["list", "template", "row"]

  add() {
    this.listTarget.append(this.templateTarget.content.cloneNode(true))
    this.rowTargets.at(-1).querySelector("input").focus()
  }

  remove(event) {
    event.target.closest("[data-holdings-target='row']").remove()
    if (this.rowTargets.length === 0) this.add()
  }
}
