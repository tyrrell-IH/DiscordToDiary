import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "panel"]

  toggle() {
    this.setOpen(this.panelTarget.hidden)
  }

  close() {
    this.setOpen(false)
  }

  closeOutside(event) {
    if (this.element.contains(event.target)) return

    this.close()
  }

  closeWithEscape() {
    if (this.panelTarget.hidden) return

    this.close()
    this.buttonTarget.focus()
  }

  setOpen(open) {
    this.panelTarget.hidden = !open
    this.buttonTarget.setAttribute("aria-expanded", String(open))
    this.buttonTarget.setAttribute(
      "aria-label",
      open ? "メニューを閉じる" : "メニューを開く"
    )
  }

  visibilityLoaded(event) {
    const saved = event.target.querySelector(
      '[data-save-succeeded="true"]'
    )

    if (!saved) return

    this.close()
    this.buttonTarget.focus()
  }
}
