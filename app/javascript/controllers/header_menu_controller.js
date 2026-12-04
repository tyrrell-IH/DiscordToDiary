import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "panel"]

  toggle() {
    this.setOpen(this.panelTarget.hidden)
  }

  setOpen(open) {
    this.panelTarget.hidden = !open
    this.buttonTarget.setAttribute("aria-expanded", String(open))
    this.buttonTarget.setAttribute(
      "aria-label",
      open ? "メニューを閉じる" : "メニューを開く"
    )
  }
}
