import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["viewport", "sizer", "canvas", "label"]

  connect() {
    this.scale = 1
    // offsetWidth/Height ignore CSS transforms, so this tracks the natural size
    this.observer = new ResizeObserver(() => this.apply())
    this.observer.observe(this.canvasTarget)
    this.viewportTarget.addEventListener("wheel", this.onWheel, { passive: false })
    this.viewportTarget.addEventListener("pointerdown", this.onDown)
    requestAnimationFrame(() => this.fit())
  }

  disconnect() {
    this.observer.disconnect()
    this.viewportTarget.removeEventListener("wheel", this.onWheel)
    this.viewportTarget.removeEventListener("pointerdown", this.onDown)
  }

  in()  { this.zoomTo(this.scale * 1.2) }
  out() { this.zoomTo(this.scale / 1.2) }
  reset() { this.zoomTo(1) }

  fit() {
    const v = this.viewportTarget, c = this.canvasTarget
    this.zoomTo(Math.min(v.clientWidth / c.offsetWidth, v.clientHeight / c.offsetHeight, 1))
    v.scrollTo(0, 0)
  }

  fullscreen() {
    document.fullscreenElement ? document.exitFullscreen() : this.element.requestFullscreen?.()
  }

  key(e) {
    if (e.key === "+" || e.key === "=") this.in()
    else if (e.key === "-") this.out()
    else if (e.key === "0") this.reset()
  }

  // Zoom around a point so the content under the cursor/center stays put
  zoomTo(next, cx = this.viewportTarget.clientWidth / 2, cy = this.viewportTarget.clientHeight / 2) {
    const v = this.viewportTarget
    const x = (v.scrollLeft + cx) / this.scale
    const y = (v.scrollTop + cy) / this.scale
    this.scale = Math.min(Math.max(next, 0.2), 3)
    this.apply()
    v.scrollLeft = x * this.scale - cx
    v.scrollTop  = y * this.scale - cy
  }

  apply() {
    const c = this.canvasTarget
    c.style.transform = `scale(${this.scale})`
    this.sizerTarget.style.width  = `${c.offsetWidth  * this.scale}px`
    this.sizerTarget.style.height = `${c.offsetHeight * this.scale}px`
    this.labelTarget.textContent = `${Math.round(this.scale * 100)}%`
  }

  onWheel = (e) => {
    if (!(e.ctrlKey || e.metaKey)) return            // plain wheel scrolls normally
    e.preventDefault()
    const r = this.viewportTarget.getBoundingClientRect()
    this.zoomTo(this.scale * (e.deltaY < 0 ? 1.1 : 1 / 1.1), e.clientX - r.left, e.clientY - r.top)
  }

  onDown = (e) => {                                   // drag to pan with a mouse
    if (e.pointerType !== "mouse" || e.button !== 0) return
    const v = this.viewportTarget
    const start = { x: e.clientX, y: e.clientY, l: v.scrollLeft, t: v.scrollTop }
    v.setPointerCapture(e.pointerId)
    const move = (m) => { v.scrollLeft = start.l - (m.clientX - start.x); v.scrollTop = start.t - (m.clientY - start.y) }
    const up = () => { v.removeEventListener("pointermove", move); v.removeEventListener("pointerup", up) }
    v.addEventListener("pointermove", move)
    v.addEventListener("pointerup", up)
  }
}