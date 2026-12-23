import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "url", "copyBtn"]

  connect() {
    this.onOutside = (e) => { if (!this.element.contains(e.target)) this.close() }
    this.onKey = (e) => { if (e.key === "Escape") this.close() }
    document.addEventListener("click", this.onOutside)
    document.addEventListener("keydown", this.onKey)
  }

  disconnect() {
    document.removeEventListener("click", this.onOutside)
    document.removeEventListener("keydown", this.onKey)
  }

  toggle() {
    this.panelTarget.style.display = this.panelTarget.style.display === "none" ? "block" : "none"
  }

  close() { this.panelTarget.style.display = "none" }

  async copy() {
    await navigator.clipboard.writeText(this.urlTarget.value)
    const btn = this.copyBtnTarget
    btn.textContent = "Copied ✓"
    setTimeout(() => (btn.textContent = "Copy"), 1500)
  }
}