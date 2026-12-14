// Pruebas de la animación de inicio: cuándo se muestra, cuánto dura y sus curvas.
import Foundation

extension DriverTests {
    static func splashTests() {
        print("Animación de inicio: cuándo se muestra")
        let manual = SplashContext(enabled: true, launchedAsLoginItem: false, backgroundArgument: false,
                                   systemUptime: 3600, reduceMotion: false)
        check(SplashPolicy.mode(for: manual) == .full, "apertura manual → animación completa")
        var c = manual; c.reduceMotion = true
        check(SplashPolicy.mode(for: c) == .reduced, "Reducir movimiento → solo fundido")
        c = manual; c.enabled = false
        check(SplashPolicy.mode(for: c) == .none, "desactivada en Preferencias → nada")
        c = manual; c.launchedAsLoginItem = true
        check(SplashPolicy.mode(for: c) == .none, "abierta como ítem de inicio → nada")
        c = manual; c.backgroundArgument = true
        check(SplashPolicy.mode(for: c) == .none, "--background → nada")
        c = manual; c.systemUptime = 45
        check(SplashPolicy.mode(for: c) == .none, "recién encendida la Mac (heurística de inicio de sesión) → nada")
        c.reduceMotion = true; c.systemUptime = SplashPolicy.loginUptimeThreshold
        check(SplashPolicy.mode(for: c) == .reduced, "justo en el umbral de uptime → se muestra")

        print("Animación de inicio: duración")
        func dismiss(_ m: SplashMode, _ t: Double, reading: Bool, expecting: Bool = true) -> Bool {
            SplashPolicy.shouldDismiss(mode: m, elapsed: t, hasReading: reading, expectingReading: expecting)
        }
        check(!dismiss(.full, 1.0, reading: true), "no termina antes del mínimo (1,2 s)")
        check(!dismiss(.full, 1.5, reading: true), "con lectura dura ~1,6 s")
        check(dismiss(.full, 1.6, reading: true), "con lectura termina a los 1,6 s")
        check(dismiss(.full, 1.6, reading: false, expecting: false), "sin mouse compatible termina a los 1,6 s")
        check(!dismiss(.full, 1.8, reading: false), "esperando la primera lectura sigue un poco más")
        check(dismiss(.full, 2.0, reading: false), "nunca pasa de 2 s")
        check(dismiss(.reduced, 0.9, reading: true) && !dismiss(.reduced, 0.6, reading: true), "modo reducido: ~0,9 s")
        check(SplashPolicy.minimumDuration(.full) >= 1.2 && SplashPolicy.maximumDuration(.full) <= 2.0, "límites 1,2–2 s")

        print("Animación de inicio: curvas")
        check(SplashMath.fillCurve(0) == 0 && SplashMath.fillCurve(1) == 1, "curva del llenado de 0 a 1")
        let samples = stride(from: 0.0, through: 1.0, by: 0.05).map(SplashMath.fillCurve)
        check(zip(samples, samples.dropFirst()).allSatisfy { $0 <= $1 + 1e-9 }, "curva del llenado monótona")
        check(SplashMath.fillCurve(0.3) > 0.6, "el llenado arranca rápido (expo-out)")
        check(SplashMath.spring(0, response: 0.45, damping: 0.78) == 0, "resorte empieza en 0")
        check(abs(SplashMath.spring(3, response: 0.45, damping: 0.78) - 1) < 0.001, "resorte se asienta en 1")
        let bouncy = stride(from: 0.0, through: 1.0, by: 0.01).map { SplashMath.spring($0, response: 0.35, damping: 0.55) }
        check((bouncy.max() ?? 0) > 1.05, "agujeros con rebote (overshoot)")
        check(SplashMath.countUp(100, progress: 0) == 0 && SplashMath.countUp(100, progress: 1) == 100, "conteo 0 → 100 %")
        check(SplashMath.progress(0.5, start: 1, duration: 1) == 0 && SplashMath.progress(3, start: 1, duration: 1) == 1,
              "progreso acotado a 0…1")

        print("Menú: las tarjetas se llenan al abrirlo")
        let fill = MenuCardMotion.fillDuration
        check(MenuCardMotion.percent(85, t: 0, reduced: false) == 0 && MenuCardMotion.barFraction(85, t: 0, reduced: false) == 0,
              "al abrir: 0 % y barra vacía")
        check(MenuCardMotion.percent(85, t: fill / 2, reduced: false) == SplashMath.countUp(85, progress: 0.5),
              "a mitad: cuenta con la curva de la animación de inicio")
        check(MenuCardMotion.percent(85, t: fill, reduced: false) == 85 && MenuCardMotion.barFraction(85, t: fill, reduced: false) == 0.85,
              "al terminar (~0,55 s): valor real")
        check(MenuCardMotion.percent(85, t: 0, reduced: true) == 85 && MenuCardMotion.barFraction(85, t: 0, reduced: true) == 0.85,
              "Reducir movimiento → valor real de inmediato")
        check(fill >= 0.4 && fill <= 0.7, "dura ~0,5–0,6 s")
        check(MenuCardMotion.needsFrames(elapsed: 0.1, reduced: false), "anima mientras se llena")
        check(!MenuCardMotion.needsFrames(elapsed: fill, reduced: false), "después se detiene")
        check(!MenuCardMotion.needsFrames(elapsed: nil, reduced: false), "menú cerrado → sin cuadros")
        check(!MenuCardMotion.needsFrames(elapsed: 0.1, reduced: true), "Reducir movimiento → sin cuadros")

        print("Menú: tarjeta cargando")
        check(MenuCardMotion.needsFrames(elapsed: 30, charging: true, reduced: false), "cargando: anima mientras el menú siga abierto")
        check(!MenuCardMotion.needsFrames(elapsed: nil, charging: true, reduced: false), "cargando con el menú cerrado → sin cuadros")
        check(!MenuCardMotion.needsFrames(elapsed: 30, charging: true, reduced: true), "cargando con Reducir movimiento → estático")
        check(MenuCardMotion.boltPulse(0, reduced: false) == 1 && MenuCardMotion.boltPulse(0.8, reduced: false) < 0.01,
              "el rayo respira (1 → 0 en 0,8 s)")
        check(MenuCardMotion.boltPulse(0.8, reduced: true) == 1, "Reducir movimiento → rayo fijo")
        check(MenuCardMotion.shine(fill / 2, reduced: false) == nil, "sin brillo mientras se llena")
        check(MenuCardMotion.shine(fill, reduced: false) == 0 && MenuCardMotion.shine(fill + 2, reduced: false) == nil,
              "el brillo recorre la barra y descansa")
        check(MenuCardMotion.shine(fill + 0.5, reduced: true) == nil, "Reducir movimiento → sin brillo")
        let now = Date()
        func card(charging: Bool?, stale: Bool = false) -> MouseCardModel {
            MouseCardModel(name: "Cloud Flight", brand: "HyperX", experimental: false,
                           state: MouseState(percent: 62, charging: charging, updated: now, stale: stale), kind: .headset)
        }
        check(card(charging: true).isCharging && !card(charging: false).isCharging && !card(charging: nil).isCharging,
              "\"Cargando\" solo con charging == true")
        check(!card(charging: true, stale: true).isCharging, "lectura vieja (dormido) → sin \"Cargando\"")

        print("Animación de inicio: nombre corto")
        check(SplashStatus.shortName("AJAZZ AJ159 Pro", brand: "AJAZZ / Attack Shark") == "AJ159 Pro",
              "AJAZZ AJ159 Pro → AJ159 Pro (marca compartida)")
        check(SplashStatus.shortName("Logitech G305", brand: "Logitech") == "G305", "Logitech G305 → G305")
        check(SplashStatus.shortName("Attack Shark", brand: "Attack Shark") == "Attack Shark", "solo la marca se conserva")
        check(SplashStatus.shortName("Model O Wireless", brand: "Glorious") == "Model O Wireless", "sin prefijo de marca")

        print("Animación de inicio: tipo de dispositivo")
        check(SplashStatus.reading(name: "G305", percent: 80) == .reading(name: "G305", percent: 80, kind: .mouse),
              "sin tipo → mouse")
        check(SplashStatus.reading(name: "Cloud Flight", percent: 80, kind: .headset) != .reading(name: "Cloud Flight", percent: 80),
              "headset ≠ mouse (el ícono sigue el tipo)")
    }
}
