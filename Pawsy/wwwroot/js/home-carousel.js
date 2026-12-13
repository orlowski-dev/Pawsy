document.addEventListener("DOMContentLoaded", () => {
  const carousel = document.getElementById("home-carousel");
  if (!carousel) return;

  const slides = [...carousel.querySelectorAll(".home-carousel__slide")];
  const dots = [...carousel.querySelectorAll("[data-carousel-dot]")];
  const previous = carousel.querySelector("[data-carousel-prev]");
  const next = carousel.querySelector("[data-carousel-next]");
  const status = carousel.querySelector("#home-carousel-status");
  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
  const autoplayDelay = 6000;
  let current = 0;
  let intervalId = null;
  let startX = null;

  function showSlide(index, announce = true) {
    current = (index + slides.length) % slides.length;
    slides.forEach((slide, i) => {
      const active = i === current;
      slide.classList.toggle("is-active", active);
      slide.setAttribute("aria-hidden", String(!active));
      slide.inert = !active;
    });
    dots.forEach((dot, i) => {
      const active = i === current;
      dot.classList.toggle("is-active", active);
      if (active) dot.setAttribute("aria-current", "true");
      else dot.removeAttribute("aria-current");
    });
    if (announce && status)
      status.textContent = `Baner ${current + 1} z ${slides.length}`;
  }

  function stopAutoplay() {
    if (intervalId !== null) window.clearInterval(intervalId);
    intervalId = null;
  }

  function startAutoplay() {
    stopAutoplay();
    if (
      reduceMotion.matches ||
      document.hidden ||
      carousel.contains(document.activeElement)
    )
      return;
    intervalId = window.setInterval(
      () => showSlide(current + 1, false),
      autoplayDelay,
    );
  }

  function change(index) {
    showSlide(index);
    startAutoplay();
  }

  previous?.addEventListener("click", () => change(current - 1));
  next?.addEventListener("click", () => change(current + 1));
  dots.forEach((dot, i) => dot.addEventListener("click", () => change(i)));

  // Przewijanie dotykiem. Gest musi być w większości poziomy,
  // aby nie blokować pionowego przewijania strony.
  const slidesArea = carousel.querySelector(".home-carousel__slides");
  let startY = null;
  slidesArea.addEventListener(
    "touchstart",
    (event) => {
      if (event.touches.length !== 1) return;
      startX = event.touches[0].clientX;
      startY = event.touches[0].clientY;
      stopAutoplay();
    },
    { passive: true },
  );
  slidesArea.addEventListener(
    "touchend",
    (event) => {
      if (startX === null || startY === null || !event.changedTouches.length)
        return;
      const dx = event.changedTouches[0].clientX - startX;
      const dy = event.changedTouches[0].clientY - startY;
      startX = null;
      startY = null;
      if (Math.abs(dx) >= 45 && Math.abs(dx) > Math.abs(dy) * 1.3) {
        change(current + (dx < 0 ? 1 : -1));
      } else startAutoplay();
    },
    { passive: true },
  );
  slidesArea.addEventListener("touchcancel", () => {
    startX = null;
    startY = null;
    startAutoplay();
  });

  // Ruch kursora nie zatrzymuje automatycznego przewijania.
  // Kliknięcie kropki lub strzałki nadal natychmiast zmienia slajd.
  carousel.addEventListener("focusin", stopAutoplay);
  carousel.addEventListener("focusout", () =>
    window.requestAnimationFrame(startAutoplay),
  );
  document.addEventListener("visibilitychange", startAutoplay);
  reduceMotion.addEventListener("change", startAutoplay);

  showSlide(0, false);
  startAutoplay();
});
