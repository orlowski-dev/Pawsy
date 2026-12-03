/* Pawsy checkout – interfejs frontendowy, bez zapisu zamówienia na serwerze. */
document.addEventListener("DOMContentLoaded", () => {
  const CART_KEY = "pawsy-cart";
  const ORDER_KEY = "pawsy-preview-order";
  const COURIER_FEE_GROSZE = 1599;
  const FREE_DELIVERY_THRESHOLD_GROSZE = 20000;
  const currency = new Intl.NumberFormat("pl-PL", {
    style: "currency",
    currency: "PLN",
  });
  const $ = (selector) => document.querySelector(selector);
  const formatMoney = (grosze) => currency.format(grosze / 100);
  const show = (node, visible) => {
    if (node) node.hidden = !visible;
  };
  const setText = (selector, value) => {
    const node = $(selector);
    if (node) node.textContent = value;
  };

  function readJson(storage, key) {
    try {
      return JSON.parse(storage.getItem(key) ?? "null");
    } catch {
      return null;
    }
  }

  function cartItems() {
    const source = readJson(localStorage, CART_KEY);
    if (!Array.isArray(source)) return [];
    return source.filter(
      (p) =>
        p &&
        typeof p.id === "string" &&
        typeof p.name === "string" &&
        typeof p.image === "string" &&
        Number.isSafeInteger(p.priceGrosze) &&
        p.priceGrosze >= 0 &&
        Number.isSafeInteger(p.quantity) &&
        p.quantity > 0,
    );
  }

  function subtotal(items) {
    return items.reduce(
      (sum, item) => sum + item.priceGrosze * item.quantity,
      0,
    );
  }

  function deliveryFee(method, subtotalGrosze) {
    if (method === "pickup") {
      return 0;
    }

    if (subtotalGrosze >= FREE_DELIVERY_THRESHOLD_GROSZE) {
      return 0;
    }

    return COURIER_FEE_GROSZE;
  }

  function deliveryName(method) {
    return method === "pickup" ? "Odbiór osobisty" : "Przesyłka kurierska";
  }
  function paymentName(method) {
    return method === "on-delivery" ? "Płatność przy odbiorze" : "Nie wybrano";
  }
  function displayDate(iso) {
    return new Date(iso).toLocaleString("pl-PL", {
      dateStyle: "short",
      timeStyle: "short",
    });
  }

  function productRow(product) {
    const row = document.createElement("div");
    row.className = "checkout-order-item";
    const img = document.createElement("img");
    img.src = product.image || "/images/products/placeholder.png";
    img.alt = "";
    img.loading = "lazy";
    img.onerror = () => {
      img.onerror = null;
      img.src = "/images/products/placeholder.png";
    };
    const info = document.createElement("div");
    const name = document.createElement("strong");
    name.textContent = product.name;
    const qty = document.createElement("span");
    qty.textContent = `${product.quantity} szt. × ${formatMoney(product.priceGrosze)}`;
    info.append(name, qty);
    const total = document.createElement("b");
    total.textContent = formatMoney(product.quantity * product.priceGrosze);
    row.append(img, info, total);
    return row;
  }

  function initCheckout() {
    if (!$("#checkout-page")) return;
    const initialItems = cartItems();
    show($("#checkout-empty"), !initialItems.length);
    show($("#checkout-content"), initialItems.length > 0);
    if (!initialItems.length) return;

    const form = $("#checkout-form");
    const addressPanel = $("#checkout-address-panel");
    const addressFields = ["street", "postalCode", "city"];
    const fields = [
      "firstName",
      "lastName",
      "email",
      "phone",
      ...addressFields,
    ];
    const messages = {
      firstName: "Podaj imię.",
      lastName: "Podaj nazwisko.",
      email: "Podaj prawidłowy adres e-mail.",
      phone: "Podaj numer telefonu (9–15 cyfr).",
      street: "Podaj ulicę i numer domu.",
      postalCode: "Podaj kod pocztowy w formacie 00-000.",
      city: "Podaj miejscowość.",
    };
    const selectedDelivery = () =>
      form.querySelector('input[name="delivery"]:checked')?.value ?? "courier";
    const selectedPayment = () =>
      form.querySelector('input[name="payment"]:checked')?.value ??
      "on-delivery";

    function refreshSummary() {
      const items = cartItems();

      const productsTotal = subtotal(items);
      const shipping = deliveryFee(selectedDelivery(), productsTotal);

      const finalTotal = productsTotal + shipping;

      $("#checkout-items").replaceChildren(...items.map(productRow));

      setText(
        "#checkout-count",
        items.reduce((sum, p) => sum + p.quantity, 0),
      );

      setText("#checkout-subtotal", formatMoney(productsTotal));

      setText(
        "#checkout-delivery-cost",
        shipping === 0 ? "Gratis" : formatMoney(shipping),
      );

      setText("#checkout-total", formatMoney(finalTotal));
    }

    function updateDelivery() {
      const pickup = selectedDelivery() === "pickup";
      show(addressPanel, !pickup);
      for (const name of addressFields) {
        const input = form.elements[name];
        input.required = !pickup;
        if (pickup) {
          input.removeAttribute("aria-invalid");
          const error = form.querySelector(`[data-error-for="${name}"]`);
          if (error) error.textContent = "";
        }
      }
      refreshSummary();
    }

    function validate(name) {
      const input = form.elements[name];
      if (addressFields.includes(name) && selectedDelivery() === "pickup")
        return true;
      const value = input.value.trim();
      let valid = value.length > 0 && input.validity.valid;
      if (name === "email")
        valid = valid && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
      if (name === "postalCode") valid = /^\d{2}-\d{3}$/.test(value);
      if (name === "phone")
        valid =
          /^[+\d ()-]+$/.test(value) &&
          value.replace(/\D/g, "").length >= 9 &&
          value.replace(/\D/g, "").length <= 15;
      input.setAttribute("aria-invalid", String(!valid));
      const error = form.querySelector(`[data-error-for="${name}"]`);
      if (error) error.textContent = valid ? "" : messages[name];
      return valid;
    }

    form
      .querySelectorAll('input[name="delivery"]')
      .forEach((radio) => radio.addEventListener("change", updateDelivery));
    fields.forEach((name) =>
      form.elements[name].addEventListener("blur", () => validate(name)),
    );
    updateDelivery();

    form.addEventListener("submit", async (event) => {
      event.preventDefault();
      let firstInvalid = null;
      for (const name of fields)
        if (!validate(name) && !firstInvalid)
          firstInvalid = form.elements[name];
      const consent = form.elements.confirmedData;
      const consentError = $("#checkout-consent-error");
      consentError.textContent = consent.checked
        ? ""
        : "Potwierdź poprawność danych zamówienia.";
      if (!consent.checked && !firstInvalid) firstInvalid = consent;
      if (firstInvalid) {
        firstInvalid.focus();
        return;
      }

      const items = cartItems();
      if (!items.length) {
        show($("#checkout-form-message"), true);
        setText(
          "#checkout-form-message",
          "Koszyk jest pusty. Wróć do koszyka i wybierz produkty.",
        );
        return;
      }

      const method = selectedDelivery();
      const message = $("#checkout-form-message");
      const submitButton = form.querySelector('button[type="submit"]');

      const token = form.querySelector(
        'input[name="__RequestVerificationToken"]',
      )?.value;

      if (!token) {
        show(message, true);
        setText(
          "#checkout-form-message",
          "Brak tokenu bezpieczeństwa. Odśwież stronę.",
        );
        return;
      }

      if (submitButton?.disabled) return;

      if (submitButton) submitButton.disabled = true;
      show(message, false);

      try {
        const request = {
          items: items.map((item) => ({
            productId: item.id,
            quantity: item.quantity,
          })),
        };

        const response = await fetch("/Orders", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            RequestVerificationToken: token,
          },
          body: JSON.stringify(request),
        });

        if (response.redirected) {
          throw new Error("Zaloguj się, aby złożyć zamówienie.");
        }

        if (!response.ok) {
          throw new Error(
            response.status === 401
              ? "Zaloguj się, aby złożyć zamówienie."
              : "Nie udało się zapisać zamówienia.",
          );
        }

        const result = await response.json();

        if (!result.orderId) {
          throw new Error("Nie otrzymano identyfikatora zamówienia.");
        }

        // Kopia danych do wyświetlenia na stronie potwierdzenia.
        const order = {
          number: result.orderId,
          createdAt: new Date().toISOString(),

          customer: Object.fromEntries(
            fields.map((name) => [
              name,
              addressFields.includes(name) && method === "pickup"
                ? ""
                : form.elements[name].value.trim(),
            ]),
          ),

          note: form.elements.note.value.trim(),
          delivery: method,
          payment: selectedPayment(),
          items,
          subtotalGrosze: subtotal(items),
          deliveryGrosze: deliveryFee(method, subtotal(items)),
          totalGrosze: subtotal(items) + deliveryFee(method, subtotal(items)),
        };

        try {
          sessionStorage.setItem(ORDER_KEY, JSON.stringify(order));
        } catch (error) {
          console.warn("Nie zapisano podglądu zamówienia.", error);
        }

        // Koszyk czyścimy dopiero po udanym zapisie w SQLite.
        localStorage.removeItem(CART_KEY);

        window.location.assign(
          `/Checkout/Confirmation?orderId=${encodeURIComponent(result.orderId)}`,
        );
      } catch (error) {
        show(message, true);
        setText(
          "#checkout-form-message",
          error.message || "Wystąpił błąd podczas składania zamówienia.",
        );
      } finally {
        if (submitButton) submitButton.disabled = false;
      }
    });
  }

  function getOrder() {
    const order = readJson(sessionStorage, ORDER_KEY);
    return order &&
      typeof order.number === "string" &&
      order.customer &&
      Array.isArray(order.items) &&
      Number.isSafeInteger(order.totalGrosze)
      ? order
      : null;
  }

  function initConfirmation() {
    if (!$("#order-confirmation-page")) return;
    const order = getOrder();
    show($("#confirmation-content"), !!order);
    show($("#confirmation-missing"), !order);
    if (!order) return;
    setText("#confirmation-number", `#${order.number}`);
    setText("#confirmation-date", displayDate(order.createdAt));
    setText(
      "#confirmation-delivery",
      order.delivery === "pickup" ? "Odbiór osobisty" : "2–4 dni robocze",
    );
  }

  function initDetails() {
    if (!$("#order-details-page")) return;
    const order = getOrder();
    show($("#details-content"), !!order);
    show($("#details-missing"), !order);
    if (!order) return;
    setText("#details-number", `Zamówienie #${order.number}`);
    setText("#details-date", displayDate(order.createdAt));
    setText(
      "#details-name",
      `${order.customer.firstName} ${order.customer.lastName}`,
    );
    setText("#details-email", order.customer.email);
    setText("#details-phone", order.customer.phone);
    setText("#details-delivery", deliveryName(order.delivery));
    setText(
      "#details-address",
      order.delivery === "pickup"
        ? "Odbiór w sklepie"
        : `${order.customer.street}, ${order.customer.postalCode} ${order.customer.city}`,
    );
    setText("#details-payment", paymentName(order.payment));
    show($("#details-note-row"), !!order.note);
    setText("#details-note", order.note || "");
    $("#details-items").replaceChildren(...order.items.map(productRow));
    setText("#details-subtotal", formatMoney(order.subtotalGrosze));
    setText("#details-delivery-cost", formatMoney(order.deliveryGrosze));
    setText("#details-total", formatMoney(order.totalGrosze));
  }

  initCheckout();
  initConfirmation();
  initDetails();
});
