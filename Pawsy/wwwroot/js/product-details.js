// Obsługa szczegółów produktu — nie zapisujemy tu koszyka niezależnie od shop.js.
document.addEventListener("DOMContentLoaded", () => {
  const root = document.querySelector("#product-details");
  if (!root) return;

  const track = root.querySelector("#pd-track");
  const slides = [...root.querySelectorAll(".pd-slide")];
  const thumbnails = [...root.querySelectorAll(".pd-thumb")];
  const counter = root.querySelector("#pd-counter");
  const quantityDisplay = root.querySelector("#pd-quantity");
  const feedback = root.querySelector("#pd-feedback");
  const addButton = root.querySelector("#pd-add-cart");
  const favoritesButtons = [...root.querySelectorAll(".pd-favorite")];
  let quantity = 1;

  const product = {
    id: root.dataset.id,
    name: root.dataset.name,
    priceGrosze: Math.round(Number(root.dataset.price) * 100),
    image: root.dataset.image,
  };

  const changeQuantity = (difference) => {
    quantity = Math.max(1, Math.min(999, quantity + difference));
    quantityDisplay.textContent = String(quantity);
    root.querySelector("#pd-minus").disabled = quantity === 1;
    root.querySelector("#pd-plus").disabled = quantity === 999;
  };
  root.querySelector("#pd-minus").addEventListener("click", () => changeQuantity(-1));
  root.querySelector("#pd-plus").addEventListener("click", () => changeQuantity(1));
  changeQuantity(0);

  const goToImage = (index) => {
    const slide = slides[index];
    if (!slide) return;
    track.scrollTo({ left: index * track.clientWidth, behavior: "smooth" });
    updateImage(index);
  };

  function updateImage(index) {
    if (counter) counter.textContent = `${index + 1} / ${slides.length}`;
    thumbnails.forEach((button, i) => {
      button.classList.toggle("is-active", i === index);
      button.setAttribute("aria-pressed", String(i === index));
    });
  }
  thumbnails.forEach((button) => {
    button.addEventListener("click", () => goToImage(Number(button.dataset.index)));
  });
  let scrollFrame = null;
  track.addEventListener("scroll", () => {
    if (scrollFrame) cancelAnimationFrame(scrollFrame);
    scrollFrame = requestAnimationFrame(() => {
      const index = Math.min(slides.length - 1, Math.max(0, Math.round(track.scrollLeft / track.clientWidth)));
      updateImage(index);
    });
  }, { passive: true });

  function showFeedback(message) {
    feedback.textContent = message;
  }

  function favoriteIsSaved() {
    try {
      const saved = JSON.parse(localStorage.getItem("pawsy-favorites") ?? "[]");
      return Array.isArray(saved) && saved.some((p) => p?.id === product.id);
    } catch { return false; }
  }
  function refreshFavorites() {
    const active = favoriteIsSaved();
    favoritesButtons.forEach((button) => {
      button.classList.toggle("is-favorite", active);
      button.setAttribute("aria-pressed", String(active));
      button.setAttribute("aria-label", active ? "Usuń z ulubionych" : "Dodaj do ulubionych");
    });
  }
  refreshFavorites();

  favoritesButtons.forEach(button => button.addEventListener("click", () => {
    document.dispatchEvent(new CustomEvent("pawsy:toggle-favorite", { detail: { product } }));
    refreshFavorites();
    showFeedback(favoriteIsSaved() ? "Dodano do ulubionych" : "Usunięto z ulubionych");
  }));

  addButton.addEventListener("click", () => {
    document.dispatchEvent(new CustomEvent("pawsy:add-to-cart", { detail: { product, quantity } }));
    addButton.classList.remove("is-added");
    void addButton.offsetWidth;
    addButton.classList.add("is-added");
    showFeedback(`Dodano ${quantity} szt. do koszyka`);
    clearTimeout(addButton._animationTimer);
    addButton._animationTimer = setTimeout(() => addButton.classList.remove("is-added"), 850);
  });

  root.querySelectorAll(".pd-share").forEach(button => button.addEventListener("click", async () => {
    const share = { title: product.name, url: window.location.href };
    try {
      if (navigator.share) {
        await navigator.share(share);
      } else if (navigator.clipboard?.writeText) {
        await navigator.clipboard.writeText(share.url);
        showFeedback("Link do produktu skopiowany");
      } else {
        showFeedback("Skopiuj adres strony z paska przeglądarki");
      }
    } catch (error) {
      if (error.name !== "AbortError") showFeedback("Nie udało się udostępnić linku");
    }
  }));

  const back = root.querySelector("#pd-back");
  back.addEventListener("click", (event) => {
    try {
      if (document.referrer && new URL(document.referrer).origin === window.location.origin && window.history.length > 1) {
        event.preventDefault();
        window.history.back();
      }
    } catch { /* Użyj domyślnego adresu katalogu */ }
  });

  window.addEventListener("storage", (event) => {
    if (event.key === "pawsy-favorites") refreshFavorites();
  });
});
