(() => {
  const drawer = document.getElementById("site-nav");
  const openButton = document.getElementById("open-mobile-menu-btn");
  const closeButton = document.getElementById("close-mobile-menu-btn");

  if (!drawer || !openButton || !closeButton) return;

  const desktop = window.matchMedia("(min-width: 1100px)");
  let previousFocus = null;

  function setOpen(open, restoreFocus = false) {
    const mobileOpen = !desktop.matches && open;
    drawer.classList.toggle("is-open", mobileOpen);
    document.body.classList.toggle("nav-open", mobileOpen);
    openButton.setAttribute("aria-expanded", String(mobileOpen));
    drawer.inert = !desktop.matches && !mobileOpen;

    if (mobileOpen) {
      previousFocus = document.activeElement;
      closeButton.focus();
    } else if (restoreFocus && previousFocus instanceof HTMLElement) {
      previousFocus.focus();
      previousFocus = null;
    }
  }

  openButton.addEventListener("click", () => setOpen(true));
  closeButton.addEventListener("click", () => setOpen(false, true));

  drawer.addEventListener("click", (event) => {
    if (event.target.closest("a")) setOpen(false);
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && drawer.classList.contains("is-open")) {
      setOpen(false, true);
    }
  });

  desktop.addEventListener("change", () => setOpen(false));
  setOpen(false);
})();
