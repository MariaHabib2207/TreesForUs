// Draws the family tree connector lines from the real position of each card,
// so couples, uneven subtrees and every breakpoint stay aligned.
const SVG_NS = "http://www.w3.org/2000/svg";

let observer = null;
let frame = null;

function drawTree(tree) {
  let svg = tree.querySelector(":scope > #tree-connectors");
  if (!svg) {
    svg = document.createElementNS(SVG_NS, "svg");
    svg.id = "tree-connectors";
    svg.setAttribute("aria-hidden", "true");
    tree.prepend(svg);
  }

  const treeRect = tree.getBoundingClientRect();
  // Keeps coordinates right if an ancestor is zoomed with transform: scale()
  const scale = treeRect.width / tree.offsetWidth || 1;

  const box = (el) => {
    const r = el.getBoundingClientRect();
    const left = (r.left - treeRect.left) / scale;
    const top = (r.top - treeRect.top) / scale;
    const width = r.width / scale;
    const height = r.height / scale;
    return {
      x: left + width / 2,
      y: top + height / 2,
      top,
      bottom: top + height
    };
  };

  let d = "";

  tree.querySelectorAll(".tree-node").forEach((node) => {
    const branch = node.querySelector(":scope > .member-and-children > .children-branch");
    if (!branch) return;

    const couple = node.querySelector(":scope > .member-and-children > .couple-row");
    const card = couple.querySelector(":scope > .card-wrapper > .card");
    const connector = couple.querySelector(":scope > .couple-connector");

    // Each line ends on the child's own card, never on the child's partner
    const children = Array.from(
      branch.querySelectorAll(
        ":scope > .children-row > .child-column > .tree-node > .member-and-children > .couple-row > .card-wrapper:first-child > .card"
      )
    ).map(box);
    if (!children.length) return;

    // With a partner the line starts at the heart, otherwise under the card
    const start = connector
      ? box(connector)
      : { x: box(card).x, y: box(card).bottom };

    const childTop = Math.min(...children.map((c) => c.top));
    const armHeight = parseFloat(getComputedStyle(tree).getPropertyValue("--arm-h")) || 28;
    const barY = childTop - Math.min(14, armHeight / 2);

    const xs = [start.x, ...children.map((c) => c.x)];

    d += `M${start.x} ${start.y}V${barY}`;
    d += `M${Math.min(...xs)} ${barY}H${Math.max(...xs)}`;
    children.forEach((c) => {
      d += `M${c.x} ${barY}V${c.top}`;
    });
  });

  let path = svg.querySelector("path");
  if (!path) {
    path = document.createElementNS(SVG_NS, "path");
    svg.appendChild(path);
  }
  path.setAttribute("d", d);

  // Switches off the CSS fallback lines
  tree.classList.add("js-wired");
}

function scheduleDraw() {
  cancelAnimationFrame(frame);
  frame = requestAnimationFrame(() => {
    document.querySelectorAll(".family-tree").forEach(drawTree);
  });
}

function init() {
  // Safe to call more than once: the old observer is always dropped first
  if (observer) observer.disconnect();

  observer = new ResizeObserver(scheduleDraw);
  document
    .querySelectorAll(".family-tree, .family-tree .card")
    .forEach((el) => observer.observe(el));

  scheduleDraw();
}

document.addEventListener("turbo:load", init);
document.addEventListener("turbo:frame-load", init);
window.addEventListener("load", init);
window.addEventListener("resize", scheduleDraw);
document.fonts?.ready.then(scheduleDraw);
init();
