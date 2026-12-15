import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["fieldset"]

  start() {
    this.fieldsetTarget.disabled = true
  }

  finish() {
    this.fieldsetTarget.disabled = false
  }
}
