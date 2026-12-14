// Pruebas de la ventana principal: ícono en el Dock, apertura al iniciar, badge y secciones.
import AppKit

extension DriverTests {
    static func mainWindowTests() {
        print("Ícono en el Dock")
        check(Settings(defaults: UserDefaults(suiteName: "cheddar-tests-dock-\(UUID())")!).dockIconMode == .whileWindowOpen,
              "por defecto: Solo con la ventana abierta")
        check(DockIconMode.allCases == [.whileWindowOpen, .always, .never], "orden: Solo con la ventana (predeterminado) / Siempre / Nunca")
        check(DockPolicy.showsInDock(mode: .always, windowVisible: false), "Siempre: sigue en el Dock con la ventana cerrada")
        check(DockPolicy.showsInDock(mode: .always, windowVisible: true), "Siempre: en el Dock con la ventana abierta")
        check(DockPolicy.showsInDock(mode: .whileWindowOpen, windowVisible: true), "Solo con la ventana: aparece al abrirla")
        check(!DockPolicy.showsInDock(mode: .whileWindowOpen, windowVisible: false), "Solo con la ventana: sale del Dock al cerrarla (o con ⌘Q)")
        check(!DockPolicy.showsInDock(mode: .never, windowVisible: true), "Nunca: ni con la ventana abierta")
        check(!DockPolicy.showsInDock(mode: .never, windowVisible: false), "Nunca: solo barra de menú")

        print("Ventana principal al iniciar")
        let manual = SplashContext(enabled: true, launchedAsLoginItem: false, backgroundArgument: false,
                                   systemUptime: 3600, reduceMotion: false)
        check(DockPolicy.opensWindowAtLaunch(manual), "apertura manual → abre la ventana")
        var c = manual; c.enabled = false
        check(DockPolicy.opensWindowAtLaunch(c), "con la animación desactivada igual abre la ventana")
        c = manual; c.launchedAsLoginItem = true
        check(!DockPolicy.opensWindowAtLaunch(c), "ítem de inicio → no abre la ventana (solo Dock y barra)")
        c = manual; c.backgroundArgument = true
        check(!DockPolicy.opensWindowAtLaunch(c), "--background → no abre la ventana")
        c = manual; c.systemUptime = 30
        check(!DockPolicy.opensWindowAtLaunch(c), "recién encendida la Mac → no abre la ventana")

        print("Badge del Dock con batería baja")
        func badge(_ p: Int?, charging: Bool? = nil, enabled: Bool = true, inDock: Bool = true) -> String? {
            DockPolicy.badge(percent: p, charging: charging, threshold: 15, enabled: enabled, inDock: inDock)
        }
        check(badge(9) == "9%", "bajo el umbral → muestra el %")
        check(badge(15) == "15%", "justo en el umbral → muestra el %")
        check(badge(16) == nil, "sobre el umbral → sin badge")
        check(badge(9, charging: true) == nil, "cargando → sin badge")
        check(badge(nil) == nil, "sin lectura → sin badge")
        check(badge(9, enabled: false) == nil, "opción desactivada → sin badge")
        check(badge(9, inDock: false) == nil, "fuera del Dock → sin badge")

        print("Barra de menú: rueda de queso")
        /// The image drawn at 1x (pixel rows from the top).
        func bitmap(_ image: NSImage) -> NSBitmapImageRep {
            let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(image.size.width.rounded(.up)),
                                       pixelsHigh: Int(image.size.height.rounded(.up)), bitsPerSample: 8, samplesPerPixel: 4,
                                       hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
            image.draw(in: NSRect(origin: .zero, size: image.size))
            NSGraphicsContext.restoreGraphicsState()
            return rep
        }
        let wheel = StatusIcon.wheel(percent: 24, kind: .mouse, color: nil)
        check(wheel.size == NSSize(width: 16, height: 16) && !wheel.isTemplate, "rueda de 16 × 16 pt, a color (no template)")
        check(DeviceKind.allCases.allSatisfy { StatusIcon.image(style: .wheel, kind: $0, percent: 50, color: nil)?.size == wheel.size },
              "la rueda para todos los tipos de dispositivo")
        check(wheel.accessibilityDescription == L("Mouse battery")
              && StatusIcon.wheel(percent: 50, kind: .keyboard).accessibilityDescription == L("Keyboard battery")
              && StatusIcon.wheel(percent: nil, kind: .headset).accessibilityDescription == L("Headset battery"),
              "VoiceOver: batería según el tipo")
        // Pixels 45° to each side of 12 o'clock, inside the paste.
        let pixels = bitmap(wheel)
        let right = pixels.colorAt(x: 10, y: 5), left = pixels.colorAt(x: 5, y: 5)
        check(right.map { $0.alphaComponent > 0.9 && $0.redComponent > 0.9 && $0.blueComponent < 0.3 } == true
              && left.map { $0.alphaComponent < 0.1 } == true, "24 %: la cuña parte de las 12 en sentido horario")
        check(bitmap(StatusIcon.wheel(percent: nil)).colorAt(x: 10, y: 5).map { $0.alphaComponent < 0.1 } == true,
              "sin lectura: solo el contorno")
        check(bitmap(StatusIcon.wheel(percent: 24, color: .systemRed)).colorAt(x: 10, y: 5)
              .map { $0.redComponent > 0.8 && $0.greenComponent < 0.4 } == true, "nivel crítico: la cuña en rojo")
        check(IconStyle(rawValue: "mouseLevel") == .wheel, "el estilo guardado del ícono anterior carga como rueda")

        print("Barra de menú: cargando")
        let charging = StatusIcon.withChargingBolt(wheel)
        check(charging.size.width > wheel.size.width && !charging.isTemplate, "cargando: rayo junto a la rueda")
        check(charging.accessibilityDescription == L("Mouse battery") + ", " + L("charging"), "VoiceOver: \"…, cargando\"")
        let boltRep = bitmap(charging)
        let bolt = (Int(wheel.size.width) + 1 ..< boltRep.pixelsWide).flatMap { x in
            (0 ..< boltRep.pixelsHigh).compactMap { boltRep.colorAt(x: x, y: $0) }
        }.filter { $0.alphaComponent > 0.8 }
        check(!bolt.isEmpty && bolt.allSatisfy { $0.greenComponent > $0.redComponent + 0.2 }, "junto a la rueda el rayo es verde")
        if let symbol = StatusIcon.symbol(kind: .headset) {
            check(StatusIcon.withChargingBolt(symbol).isTemplate, "Símbolo del sistema: el rayo sigue siendo template")
        }
        let textOnly = StatusIcon.withChargingBolt(nil)
        check(textOnly.size.width > 0 && textOnly.isTemplate && textOnly.accessibilityDescription == L("charging"),
              "Solo texto: el rayo solo, antes del %")
        let fresh = MouseState(percent: 62, charging: true, updated: Date())
        var asleep = fresh; asleep.stale = true
        check(fresh.isChargingNow && !asleep.isChargingNow, "rayo solo con lectura fresca (apagado cargando → sin rayo)")
        let cards = [fresh, asleep].map { MouseCardModel(name: "", brand: "", experimental: false, state: $0) }
        check(cards.map(\.isCharging) == [fresh, asleep].map(\.isChargingNow), "barra de menú y tarjeta: misma regla")
        check(!StatusIcon.showsPercentage(style: .wheel, setting: false, hasReading: true),
              "Rueda de queso: sin % si está desactivado (también headsets: la rueda dibuja el nivel)")
        check(!StatusIcon.showsPercentage(style: .systemSymbol, setting: false, hasReading: true),
              "Símbolo del sistema: respeta la opción")
        check(StatusIcon.showsPercentage(style: .wheel, setting: true, hasReading: true), "con la opción: muestra el %")
        check(StatusIcon.showsPercentage(style: .textOnly, setting: false, hasReading: true)
              && StatusIcon.showsPercentage(style: .wheel, setting: false, hasReading: false),
              "Solo texto o sin lectura: siempre texto")

        print("Secciones de la ventana")
        check(MainSection.allCases == [.devices, .tools, .configuration, .preferences, .about], "orden de la barra lateral")
        check(MainSection.forKeyEquivalent(",") == .preferences, "⌘, → Preferencias")
        check(MainSection.forKeyEquivalent("d") == .tools, "⌘D → Herramientas")
        check(MainSection.forKeyEquivalent("o") == .devices, "⌘O → Dispositivos")
        check(MainSection.forKeyEquivalent("x") == nil, "atajo desconocido → nada")
        let router = MainRouter()
        check(router.section == .devices, "abre en Dispositivos")
        router.open(tool: .polling, vidPid: "3151:402D")
        check(router.section == .tools && router.tool == .polling && router.toolVidPid == "3151:402D",
              "Medir desde Configurar → Herramientas con el mouse preseleccionado")
        let token = router.toolToken
        router.open(tool: .dpi, vidPid: nil)
        check(router.toolToken != token && router.tool == .dpi && router.toolVidPid == nil, "cada apertura reinicia la herramienta")
        router.configure(mouseID: "abc")
        check(router.section == .configuration && router.configurationMouseID == "abc", "Configurar… → Configuración del mouse")
    }
}

extension DriverTests {
    static func dockPinTests() {
        print("Mantener en el Dock (persistent-apps)")
        let app = URL(fileURLWithPath: "/Applications/Cheddar.app")
        let id = "io.github.wachitugo.cheddar"
        func file(_ s: String, type: Int = 15) -> DockPin.Tile {
            ["tile-type": "file-tile", "tile-data": ["file-data": ["_CFURLString": s, "_CFURLStringType": type]] as [String: Any]]
        }
        let safari: DockPin.Tile = ["tile-data": ["bundle-identifier": "com.apple.Safari",
                                                 "file-data": ["_CFURLString": "file:///Applications/Safari.app/", "_CFURLStringType": 15]] as [String: Any]]
        check(!DockPin.isPinned([], bundleURL: app, bundleID: id), "Dock vacío → no fijado")
        check(!DockPin.isPinned([safari, ["tile-type": "spacer-tile"]], bundleURL: app, bundleID: id), "otras apps y separadores → no fijado")
        check(DockPin.isPinned([safari, file("file:///Applications/Cheddar.app/")], bundleURL: app, bundleID: id), "URL del bundle → fijado")
        check(DockPin.isPinned([file("file:///Applications/Cheddar.app")], bundleURL: app, bundleID: id), "sin barra final → fijado")
        check(DockPin.isPinned([file("/Applications/Cheddar.app", type: 0)], bundleURL: app, bundleID: id), "ruta POSIX (tipo 0) → fijado")
        check(DockPin.isPinned([["tile-data": ["bundle-identifier": id]]], bundleURL: URL(fileURLWithPath: "/Users/x/Cheddar.app"), bundleID: id),
              "mismo bundle id en otra ruta → fijado")
        check(!DockPin.isPinned([file("file:///Applications/Cheddar%20Old.app/")], bundleURL: app, bundleID: id), "otra app parecida → no fijado")
        let added = DockPin.adding(to: [safari], bundleURL: app, bundleID: id)
        check(added.count == 2 && DockPin.isPinned(added, bundleURL: app, bundleID: id), "agregar → queda al final y fijado")
        let tile = added.last?["tile-data"] as? [String: Any]
        let data = tile?["file-data"] as? [String: Any]
        check(added.last?["tile-type"] as? String == "file-tile" && data?["_CFURLString"] as? String == "file:///Applications/Cheddar.app/"
              && data?["_CFURLStringType"] as? Int == 15, "tile igual al de «Mantener en el Dock»")
        check(DockPin.adding(to: added, bundleURL: app, bundleID: id).count == 2, "agregar dos veces → no se duplica")
        let removed = DockPin.removing(from: added + [file("/Applications/Cheddar.app/", type: 0)], bundleURL: app, bundleID: id)
        check(removed.count == 1 && !DockPin.isPinned(removed, bundleURL: app, bundleID: id), "quitar → elimina todas sus entradas y deja las demás")
    }
}

extension DriverTests {
    static func quitTests() {
        print("⌘Q mantiene Cheddar en la barra de menú")
        check(Settings(defaults: UserDefaults(suiteName: "cheddar-tests-quit-\(UUID())")!).quitKeepsInMenuBar, "activado por defecto")
        func src(_ quitEvent: Bool, reason: Bool = false, sender: String? = nil, off: Bool = false) -> QuitSource {
            QuitPolicy.source(isQuitEvent: quitEvent, hasQuitReason: reason, senderBundleID: sender, poweringOff: off)
        }
        check(src(false) == .appMenu, "sin Apple Event → menú de la app / ⌘Q")
        check(src(true, sender: "com.apple.dock") == .dock, "evento del Dock → Dock")
        check(src(true, reason: true, sender: "com.apple.loginwindow") == .system, "con keyAEQuitReason → cierre de sesión/apagado")
        check(src(true, sender: "com.apple.loginwindow") == .system, "enviado por loginwindow → sistema")
        check(src(false, off: true) == .system, "durante willPowerOff → sistema")
        check(src(true, sender: "com.apple.finder") == .otherApp, "otra app / instalador → otra app")
        check(src(true) == .otherApp, "evento sin remitente conocido (script) → otra app")

        check(!QuitPolicy.shouldTerminate(.appMenu, keepInMenuBar: true), "⌘Q con el ajuste → solo cierra la ventana")
        check(!QuitPolicy.shouldTerminate(.dock, keepInMenuBar: true), "Dock → Salir con el ajuste → solo cierra la ventana")
        check(QuitPolicy.shouldTerminate(.appMenu, keepInMenuBar: false), "⌘Q sin el ajuste → sale (clásico)")
        check(QuitPolicy.shouldTerminate(.dock, keepInMenuBar: false), "Dock → Salir sin el ajuste → sale")
        check(QuitPolicy.shouldTerminate(.menuBarMenu, keepInMenuBar: true), "Salir del menú de la barra → sale siempre")
        check(QuitPolicy.shouldTerminate(.system, keepInMenuBar: true), "cerrar sesión / apagar → sale siempre")
        check(QuitPolicy.shouldTerminate(.otherApp, keepInMenuBar: true), "instaladores y scripts → salen siempre")
    }
}
