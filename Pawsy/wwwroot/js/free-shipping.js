(() => {
  const CART_KEY = "pawsy-cart";
  const THRESHOLD_GROSZE = 20000;

  const currency = new Intl.NumberFormat("pl-PL", {
    style: "currency",
    currency: "PLN",
  });

  function formatMoney(grosze) {
    return currency.format(grosze / 100);
  }

  function getCartTotal() {
    let cart;

    try {
      cart = JSON.parse(localStorage.getItem(CART_KEY) || "[]");
    } catch {
      return 0;
    }

    if (!Array.isArray(cart)) return 0;

    return cart.reduce((total, item) => {
      const price = item.priceGrosze;
      const quantity = item.quantity;

      if (
        !Number.isSafeInteger(price) ||
        price < 0 ||
        !Number.isSafeInteger(quantity) ||
        quantity <= 0
      ) {
        return total;
      }

      return total + price * quantity;
    }, 0);
  }

  function refreshFreeShipping() {
    const container = document.getElementById("free-shipping");

    if (!container) return;

    const total = getCartTotal();
    const missing = Math.max(0, THRESHOLD_GROSZE - total);

    const progress = Math.min(100, (total / THRESHOLD_GROSZE) * 100);

    container.hidden = total === 0;

    const message = document.getElementById("free-shipping-message");

    message.textContent =
      missing === 0
        ? "Masz darmową dostawę!"
        : `Do darmowej dostawy brakuje Ci ${formatMoney(missing)}`;

    document.getElementById("free-shipping-current").textContent =
      formatMoney(total);

    document.getElementById("free-shipping-fill").style.width = `${progress}%`;

    document
      .getElementById("free-shipping-progress")
      .setAttribute("aria-valuenow", String(Math.min(200, total / 100)));
  }

  // Umożliwia odświeżenie po zmianach w shop.js.
  window.PawsyDelivery = {
    refresh: refreshFreeShipping,
  };

  document.addEventListener("DOMContentLoaded", refreshFreeShipping);

  window.addEventListener("storage", (event) => {
    if (event.key === CART_KEY) {
      refreshFreeShipping();
    }
  });
})();
