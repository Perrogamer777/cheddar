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

        print("Menú: las tarjetas entran y se llenan al abrirlo")
        let begin = MenuCardMotion.start(0), done = MenuCardMotion.end(0), fill = MenuCardMotion.fillDuration
        check(begin >= 0.12 && begin <= 0.18, "espera ~0,15 s a que el menú aparezca")
        check(fill >= 0.9 && fill <= 1.0, "se llena en ~0,9–1 s")
        check(MenuCardMotion.percent(85, t: 0, reduced: false) == 0 && MenuCardMotion.barFraction(85, t: 0, reduced: false) == 0,
              "al abrir: 0 % y barra vacía")
        check(MenuCardMotion.percent(85, t: begin - 0.01, reduced: false) == 0
              && MenuCardMotion.barFraction(85, t: begin - 0.01, reduced: false) == 0, "durante la espera: sigue vacía")
        let half = MenuCardMotion.percent(85, t: begin + fill / 2, reduced: false)
        let halfBar = MenuCardMotion.barFraction(85, t: begin + fill / 2, reduced: false)
        check(half > 20 && half < 85 && halfBar > 0.2 && halfBar < 0.85, "a mitad: valor parcial")
        check(abs(Double(half) / 100 - halfBar) < 0.01, "el porcentaje sigue a la barra")
        check(MenuCardMotion.percent(85, t: done, reduced: false) == 85
              && abs(MenuCardMotion.barFraction(85, t: done, reduced: false) - 0.85) < 1e-9, "al terminar: valor real")
        check(MenuCardMotion.percent(85, t: 0, reduced: true) == 85 && MenuCardMotion.barFraction(85, t: 0, reduced: true) == 0.85,
              "Reducir movimiento → valor real de inmediato")
        let ease = stride(from: 0.0, through: 1.0, by: 0.02).map(MenuCardMotion.fillEase)
        check(zip(ease, ease.dropFirst()).allSatisfy { $0 <= $1 + 1e-9 } && (ease.max() ?? 2) <= 1,
              "llenado suave: monótono y sin pasarse")
        check(MenuCardMotion.entrance(0, reduced: false) == 0 && MenuCardMotion.entrance(begin, reduced: false) == 0,
              "la tarjeta empieza invisible")
        let midEntrance = MenuCardMotion.entrance(begin + MenuCardMotion.entranceDuration / 2, reduced: false)
        check(midEntrance > 0 && midEntrance < 1, "a mitad de la entrada: semitransparente")
        check(MenuCardMotion.entrance(begin + MenuCardMotion.entranceDuration, reduced: false) == 1, "luego opaca y en su lugar")
        check(MenuCardMotion.entrance(0, reduced: true) == 1, "Reducir movimiento → visible de inmediato")
        let gap = MenuCardMotion.start(1) - begin
        check(gap >= 0.05 && gap <= 0.07, "escalonadas ~0,06 s por tarjeta")
        check(MenuCardMotion.entrance(begin + 0.03, index: 0, reduced: false) > 0
              && MenuCardMotion.entrance(begin + 0.03, index: 1, reduced: false) == 0
              && MenuCardMotion.percent(85, t: begin + 0.03, index: 1, reduced: false) == 0, "la segunda entra después")
        check(MenuCardMotion.needsFrames(elapsed: 0.1, reduced: false), "anima mientras entra y se llena")
        check(!MenuCardMotion.needsFrames(elapsed: done, reduced: false), "después se detiene")
        check(MenuCardMotion.needsFrames(elapsed: done, index: 1, reduced: false), "la siguiente termina más tarde")
        check(!MenuCardMotion.needsFrames(elapsed: nil, reduced: false), "menú cerrado → sin cuadros")
        check(!MenuCardMotion.needsFrames(elapsed: 0.1, reduced: true), "Reducir movimiento → sin cuadros")
        check(SplashMath.rise(0.2, delay: 0.3) == 0 && SplashMath.rise(0.8, delay: 0.3) == 1, "Rise: de 0 a 1 en 0,45 s")

        print("Menú: tarjeta cargando")
        check(MenuCardMotion.needsFrames(elapsed: 30, charging: true, reduced: false), "cargando: anima mientras el menú siga abierto")
        check(!MenuCardMotion.needsFrames(elapsed: nil, charging: true, reduced: false), "cargando con el menú cerrado → sin cuadros")
        check(!MenuCardMotion.needsFrames(elapsed: 30, charging: true, reduced: true), "cargando con Reducir movimiento → estático")
        check(MenuCardMotion.boltPulse(0, reduced: false) == 1 && MenuCardMotion.boltPulse(0.8, reduced: false) < 0.01,
              "el rayo respira (1 → 0 en 0,8 s)")
        check(MenuCardMotion.boltPulse(0.8, reduced: true) == 1, "Reducir movimiento → rayo fijo")
        let now = Date()
        func card(_ percent: Int? = 62, charging: Bool?, stale: Bool = false) -> MouseCardModel {
            MouseCardModel(name: "Cloud Flight", brand: "HyperX", experimental: false,
                           state: MouseState(percent: percent, charging: charging, updated: now, stale: stale), kind: .headset)
        }
        check(card(charging: true).isCharging && !card(charging: false).isCharging && !card(charging: nil).isCharging,
              "\"Cargando\" solo con charging == true")
        check(!card(charging: true, stale: true).isCharging, "lectura vieja (dormido) → sin \"Cargando\"")
        check(card(nil, charging: true).isCharging && card(nil, charging: true).statusText(now: now) == L("%@ · charging", "HyperX"),
              "cargando sin nivel (\"--\") → igual \"Cargando\" y rayo")
        check(card(charging: false).accessibilityLevel == "62%", "VoiceOver lee el % real, no el que va contando")
        check(card(charging: true).accessibilityLevel == "62%, " + L("charging"), "VoiceOver: \"62 %, cargando\"")
        check(card(nil, charging: true).accessibilityLevel == L("no reading") + ", " + L("charging"),
              "VoiceOver sin nivel: \"sin lectura, cargando\"")

        print("Menú: estado de cada dispositivo")
        let unsupported = MouseCardModel(name: "Keychron (Link receiver)", brand: "Keychron", experimental: true,
                                         state: MouseState(), kind: .keyboard,
                                         helpURL: URL(string: "https://github.com/Wachitugo/cheddar/issues/2"))
        check(!card(charging: false).needsStatus && !card(charging: true).needsStatus, "lectura fresca → la fila solo lleva el nombre")
        check(card(charging: false, stale: true).needsStatus, "lectura vieja → \"En reposo · última lectura …\" bajo el nombre")
        check(unsupported.needsStatus, "sin soporte → \"Batería aún no soportada\" bajo el nombre")
        func label(_ model: MouseCardModel) -> String { model.accessibilityLabel(status: model.statusText(now: now)) }
        check(label(card(charging: false)) == "Cloud Flight, 62%"
              && label(card(charging: true)) == "Cloud Flight, 62%, " + L("charging"),
              "VoiceOver, lectura fresca: nombre y nivel, sin repetir la marca")
        check(label(card(charging: false, stale: true)) == "Cloud Flight, 62%, " + L("Asleep · last reading %@", L("just now")),
              "VoiceOver, lectura vieja: \"…, En reposo · última lectura …\"")
        check(label(unsupported) == "Keychron (Link receiver), " + L("no reading") + ", " + L("Battery not supported yet")
                  + ", " + L("Experimental"), "VoiceOver, sin soporte y experimental: lo dice todo")
        var experimental = card(charging: false); experimental.experimental = true
        check(label(experimental) == "Cloud Flight, 62%, " + L("Experimental"),
              "VoiceOver: \"Experimental\" también con lectura fresca")
        let settings = Settings(defaults: UserDefaults(suiteName: "cheddar-tests-charge-first-\(UUID())")!)
        check(!card(95, charging: false).chargeFirst(settings), "95 % con el umbral general (15 %) → sin \"Cargar primero\"")
        check(card(10, charging: false).chargeFirst(settings) && card(25, charging: false).chargeFirst(settings),
              "crítico (10 %) o bajo (25 %) → \"Cargar primero\"")
        check(!card(10, charging: true).chargeFirst(settings) && !card(nil, charging: false).chargeFirst(settings),
              "cargando o sin nivel → sin \"Cargar primero\"")
        var picky = card(40, charging: false); picky.threshold = 30
        check(picky.chargeFirst(settings) && !card(40, charging: false).chargeFirst(settings),
              "40 %: \"Cargar primero\" con un umbral propio de 30 %, no con el general")

        print("Menú: orden de los dispositivos")
        func arrange(_ devices: [MenuOrder.Device]) -> [String] {
            MenuOrder.arrange(devices).map { [$0.hero] + $0.rows } ?? []
        }
        check(MenuOrder.arrange([]) == nil, "sin dispositivos → estado vacío")
        check(arrange([("k2", 64, false), ("x11", 24, false), ("aj159", 82, false)]) == ["x11", "k2", "aj159"],
              "arriba el de menor nivel; el resto de menor a mayor")
        check(arrange([("flight", 10, true), ("k2", 70, false)]) == ["k2", "flight"],
              "uno cargando no va arriba si otro tiene nivel")
        check(arrange([("a", 80, true), ("b", 20, true)]) == ["b", "a"], "todos cargando → el de menor nivel")
        check(arrange([("flight", 30, true), ("link", nil, false)]) == ["flight", "link"],
              "tener nivel pesa más que no estar cargando")
        check(arrange([("a", nil, false), ("b", 50, false), ("c", nil, true), ("d", 30, false)]) == ["d", "b", "a", "c"],
              "sin nivel al final, en su orden")
        check(arrange([("a", nil, true), ("b", nil, false)]) == ["b", "a"], "nadie con nivel → primero el que no carga")
        check(arrange([("solo", 40, false)]) == ["solo"] && MenuOrder.arrange([("solo", nil, true)])?.rows == [],
              "un solo dispositivo: arriba, sin filas")
        check(arrange([("a", 50, false), ("b", 50, false), ("c", 50, false), ("d", 90, false), ("e", 50, true)])
              == ["a", "b", "c", "e", "d"], "empates: se mantiene el orden original")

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
