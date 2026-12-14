import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "panel", "visibilityForm"]

  toggle() {
    const open = this.panelTarget.hidden

    if (open && this.hasVisibilityFormTarget) {
      this.visibilityFormTarget.reset()
    }

    this.setOpen(open)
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
