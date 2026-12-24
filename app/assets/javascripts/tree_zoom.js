// Zoom in, zoom out, reset and fit for the dashboard family tree.
const MIN = 0.3;
const MAX = 2;
const STEP = 0.1;

let observer = null;

function setup(stage) {
  const scroll = stage.querySelector(".family-tree-scroll");
  const sizer = stage.querySelector(".tree-zoom-sizer");
  const tree = stage.querySelector(".family-tree");
  const label = stage.querySelector(".tree-zoom__level");
  let zoom = Number(stage.dataset.zoom) || 1;

  // transform doesn't change layout, so the sizer carries the scaled size
  const resize = () => {
    tree.style.transform = `scale(${zoom})`;
    sizer.style.width = `${tree.offsetWidth * zoom}px`;
    sizer.style.height = `${tree.offsetHeight * zoom}px`;
    label.textContent = `${Math.round(zoom * 100)}%`;
  };

  const zoomTo = (value, min = MIN) => {
    const next = Math.min(MAX, Math.max(min, value));
    // Keep whatever is in the middle of the view in the middle
    const half = scroll.clientWidth / 2;
    const offset = sizer.offsetLeft;
    const center = (scroll.scrollLeft + half - offset) / zoom;

    zoom = next;
    stage.dataset.zoom = zoom;
    resize();

    scroll.scrollTo({
      left: center * zoom + sizer.offsetLeft - half,
      behavior: "instant"
    });
  };

  const fit = () => {
    const style = getComputedStyle(scroll);
    const room = scroll.clientWidth - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight);
    // Very wide trees may need to go below the manual minimum
    zoomTo(Math.min(1, room / tree.offsetWidth), 0.1);
  };

  // Assigned rather than added, so running setup twice never doubles a click
  stage.querySelector(".tree-zoom").onclick = (event) => {
    const action = event.target.closest("[data-zoom]")?.dataset.zoom;
    if (action === "in") zoomTo(zoom + STEP);
    if (action === "out") zoomTo(zoom - STEP, Math.min(MIN, zoom));
    if (action === "reset") zoomTo(1);
    if (action === "fit") fit();
  };

  // Ctrl/⌘ + scroll, which is also what a trackpad pinch sends
  scroll.onwheel = (event) => {
    if (!event.ctrlKey && !event.metaKey) return;
    event.preventDefault();
    zoomTo(zoom * Math.exp(-event.deltaY * 0.002), Math.min(MIN, zoom));
  };

  observer.observe(tree);
  tree.zoomResize = resize;
  resize();
}

function init() {
  if (observer) observer.disconnect();
  observer = new ResizeObserver((entries) => {
    entries.forEach((entry) => entry.target.zoomResize?.());
  });
  document.querySelectorAll("[data-tree-zoom]").forEach(setup);
}

document.addEventListener("turbo:load", init);
document.addEventListener("turbo:frame-load", init);
init();
