(() => {
  const log = (...a) => console.log("[GFN Esc]", ...a);
  // 1) que GeForce NOW crea que es Google Chrome (sin rastro de Brave)
  try {
    const brands = [{ brand: "Google Chrome", version: "157" }, { brand: "Chromium", version: "157" }, { brand: "Not=A?Brand", version: "24" }];
    const orig = navigator.userAgentData;
    if (orig) {
      const fake = new Proxy(orig, {
        get(t, p) {
          if (p === "brands") return brands;
          if (p === "getHighEntropyValues")
            return (h) => t.getHighEntropyValues(h).then(v => Object.assign({}, v, { brands, fullVersionList: brands }));
          const v = t[p];
          return typeof v === "function" ? v.bind(t) : v;
        }
      });
      Object.defineProperty(Navigator.prototype, "userAgentData", { get: () => fake, configurable: true });
    }
    Object.defineProperty(Navigator.prototype, "brave", { get: () => undefined, configurable: true });
    try { delete navigator.brave; } catch (e) {}
  } catch (e) {}

  // 2) bloqueo de teclado SIEMPRE completo (con Esc) mientras haya pantalla completa
  const kb = navigator.keyboard;
  if (!kb || !kb.lock) { log("este navegador no tiene navigator.keyboard.lock (¿Shields?)"); return; }
  const realLock = kb.lock.bind(kb);
  const lockAll = () => {
    if (!document.fullscreenElement) return Promise.resolve();
    return realLock().then(() => log("bloqueo de teclado activo: Esc corto = juego, mantener Esc = salir"))
                     .catch(e => log("no se pudo bloquear el teclado:", e && e.message));
  };
  // si GeForce NOW pide bloquear solo algunas teclas, bloquear todas (incluida Esc)
  kb.lock = () => lockAll();
  // que GeForce NOW no lo suelte mientras siga en pantalla completa
  kb.unlock = () => { if (!document.fullscreenElement) try { Keyboard.prototype.unlock.call(kb); } catch (e) {} };
  // al entrar a pantalla completa (por el motivo que sea)
  const onFs = () => { if (document.fullscreenElement) { lockAll(); setTimeout(lockAll, 500); } };
  document.addEventListener("fullscreenchange", onFs, true);
  document.addEventListener("webkitfullscreenchange", onFs, true);
  // y justo después de cada petición de pantalla completa
  const rf = Element.prototype.requestFullscreen;
  Element.prototype.requestFullscreen = function (...a) {
    const p = rf.apply(this, a);
    if (p && p.then) p.then(() => lockAll(), () => {});
    return p;
  };
  log("cargada");
})();
