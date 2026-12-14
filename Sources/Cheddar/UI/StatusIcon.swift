import AppKit

/// The menu bar item's icon: the cheese wheel cut down to the level (`wheel`), the device's SF
/// Symbol, or nothing (Text only), plus the charging bolt and the update dot.
enum StatusIcon {
    static let rind = NSColor(srgbRed: 0.608, green: 0.204, blue: 0.094, alpha: 1)    // #9B3418
    static let paste = NSColor(srgbRed: 1.0, green: 0.690, blue: 0.125, alpha: 1)     // #FFB020

    /// What's left of the wheel is the battery that's left: rind and paste sectors from 12 o'clock,
    /// clockwise through `percent`, over a dashed outline of the whole wheel (only the outline
    /// without a reading). `color` (critical level) paints both sectors. Not a template, it has
    /// colour: the outline resolves `labelColor` when drawn, so it follows the menu bar's appearance.
    static func wheel(percent: Int?, kind: DeviceKind = .mouse, color: NSColor? = nil) -> NSImage {
        let image = NSImage(size: NSSize(width: 16, height: 16), flipped: false) { rect in
            let center = NSPoint(x: rect.midX, y: rect.midY)
            let radius: CGFloat = 7.25
            let outline = NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y - radius,
                                                      width: 2 * radius, height: 2 * radius))
            outline.lineWidth = 1
            outline.setLineDash([2, 2], count: 2, phase: 0)
            NSColor.labelColor.withAlphaComponent(0.45).setStroke()
            outline.stroke()
            guard let percent, percent > 0 else { return true }
            // The rind covers the outline (its outer edge) where there's cheese.
            let rindRadius = radius + 0.5
            for (r, fill) in [(rindRadius, color ?? rind), (rindRadius * 0.78, color ?? paste)] {
                fill.setFill()
                sector(center: center, radius: r, fraction: CGFloat(min(percent, 100)) / 100).fill()
            }
            return true
        }
        image.isTemplate = false
        image.accessibilityDescription = batteryDescription(kind)
        return image
    }

    /// Pie sector from 12 o'clock, clockwise through `fraction` of the circle (y points up).
    private static func sector(center: NSPoint, radius: CGFloat, fraction: CGFloat) -> NSBezierPath {
        guard fraction < 1 else {
            return NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius))
        }
        let path = NSBezierPath()
        path.move(to: center)
        path.appendArc(withCenter: center, radius: radius, startAngle: 90, endAngle: 90 - 360 * fraction, clockwise: true)
        path.close()
        return path
    }

    static func symbol(kind: DeviceKind = .mouse, color: NSColor? = nil) -> NSImage? {
        let image = NSImage(systemSymbolName: kind.symbol, accessibilityDescription: batteryDescription(kind))
        guard let color else { return image }
        return image?.withSymbolConfiguration(.init(paletteColors: [color]))
    }

    /// "Mouse battery", "Keyboard battery", "Headset battery".
    private static func batteryDescription(_ kind: DeviceKind) -> String {
        switch kind {
        case .keyboard: L("Keyboard battery")
        case .headset: L("Headset battery")
        case .mouse, .other: L("Mouse battery")
        }
    }

    static func image(style: IconStyle, kind: DeviceKind = .mouse, percent: Int?, color: NSColor?) -> NSImage? {
        switch style {
        case .wheel: return wheel(percent: percent, kind: kind, color: color)
        case .systemSymbol: return symbol(kind: kind, color: color)
        case .textOnly: return nil
        }
    }

    /// Whether the percentage goes next to the icon: when the user asks for it, in the Text only
    /// style, and without a reading ("--").
    static func showsPercentage(style: IconStyle, setting: Bool, hasReading: Bool) -> Bool {
        setting || style == .textOnly || !hasReading
    }

    /// Adds a small bolt right of the icon (the device is charging), or returns the bolt alone when
    /// there's no icon (Text only style: it goes before the percentage). Keeps the template mode; on
    /// a colour icon (the wheel) the bolt is green unless `color` says otherwise.
    static func withChargingBolt(_ base: NSImage?, color: NSColor? = nil) -> NSImage {
        var config = NSImage.SymbolConfiguration(pointSize: 9, weight: .bold)
        if let tint = color ?? (base?.isTemplate == false ? .systemGreen : nil) {
            config = config.applying(.init(paletteColors: [tint]))
        }
        let bolt = NSImage(systemSymbolName: "bolt.fill", accessibilityDescription: nil)?.withSymbolConfiguration(config) ?? NSImage()
        let gap: CGFloat = base == nil ? 0 : 1.5
        let baseSize = base?.size ?? .zero
        let size = NSSize(width: baseSize.width + gap + bolt.size.width, height: max(baseSize.height, bolt.size.height))
        let image = NSImage(size: size, flipped: false) { _ in
            base?.draw(in: NSRect(x: 0, y: (size.height - baseSize.height) / 2, width: baseSize.width, height: baseSize.height))
            bolt.draw(in: NSRect(x: size.width - bolt.size.width, y: (size.height - bolt.size.height) / 2,
                                 width: bolt.size.width, height: bolt.size.height))
            return true
        }
        image.isTemplate = base?.isTemplate ?? (color == nil)
        image.accessibilityDescription = [base?.accessibilityDescription, L("charging")].compactMap { $0 }.joined(separator: ", ")
        return image
    }

    /// Agrega un puntito arriba a la derecha (hay una actualización disponible): negro en un ícono
    /// *template* (sigue el tema de la barra), azul en uno a color (la rueda).
    static func withUpdateBadge(_ base: NSImage) -> NSImage {
        let dot: CGFloat = 4.5
        let size = NSSize(width: base.size.width + dot * 0.6, height: base.size.height)
        let image = NSImage(size: size, flipped: false) { _ in
            base.draw(in: NSRect(origin: .zero, size: base.size))
            let rect = NSRect(x: size.width - dot, y: size.height - dot, width: dot, height: dot)
            // Recorta un anillo alrededor del punto para que se lea sobre el contorno o la corteza.
            NSGraphicsContext.current?.compositingOperation = .clear
            NSBezierPath(ovalIn: rect.insetBy(dx: -1, dy: -1)).fill()
            NSGraphicsContext.current?.compositingOperation = .sourceOver
            (base.isTemplate ? NSColor.black : .systemBlue).setFill()
            NSBezierPath(ovalIn: rect).fill()
            return true
        }
        image.isTemplate = base.isTemplate
        image.accessibilityDescription = (base.accessibilityDescription ?? "Cheddar") + ", " + L("update available")
        return image
    }
}
