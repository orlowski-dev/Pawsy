(() => {
  const form = document.getElementById("header-search-form");
  const input = document.getElementById("site-search");
  const button = document.getElementById("search-btn");
  if (!form || !input || !button) return;

  const desktop = window.matchMedia("(min-width: 1100px)");

  const setOpen = (open) => {
    const expanded = !desktop.matches && open;
    form.classList.toggle("is-open", expanded);
    button.setAttribute("aria-expanded", String(expanded));
    if (expanded) input.focus();
  };

  form.addEventListener("submit", (event) => {
    if (!desktop.matches && !form.classList.contains("is-open")) {
      event.preventDefault();
      setOpen(true);
      return;
    }
    if (!input.value.trim()) {
      event.preventDefault();
      input.focus();
    }
  });

  document.addEventListener("pointerdown", (event) => {
    if (!form.contains(event.target) && form.classList.contains("is-open")) {
      setOpen(false);
    }
  });
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && form.classList.contains("is-open")) {
      setOpen(false);
      button.focus();
    }
  });
  desktop.addEventListener("change", () => setOpen(false));
})();
