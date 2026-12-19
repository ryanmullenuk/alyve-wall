// Renders the 1024 px app icon in the Redhead Games house style shared with ThinkSync and MeetCost:
// a charcoal base with a soft lime glow, dim stacked bars, and a lime card holding the ribbon "A" in ink.
// Usage: swiftc -O -parse-as-library Tools/MakeIcon.swift -o /tmp/makeicon
//        /tmp/makeicon Tools/logo-a.png AlyveWall/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

@main
struct MakeIcon {
    static let space = CGColorSpace(name: CGColorSpace.sRGB)!

    static func c(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
        CGColor(srgbRed: r / 255, green: g / 255, blue: b / 255, alpha: a)
    }

    static func main() {
        let args = CommandLine.arguments
        guard args.count >= 3, let logo = NSImage(contentsOfFile: args[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            fatalError("usage: makeicon <logo.png> <out.png>")
        }
        let size = 1024
        let s = CGFloat(size)
        let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        let tint: (CGFloat, CGFloat, CGFloat) = (212, 245, 150)
        let accent = c(tint.0, tint.1, tint.2)
        let ink = c(22, 26, 24)

        // Charcoal base, lighter at the top, with a soft accent glow (same values as ThinkSync and MeetCost).
        let base = CGGradient(colorsSpace: space, colors: [c(40, 44, 42), c(17, 19, 18)] as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(base, start: CGPoint(x: 0, y: s), end: CGPoint(x: 0, y: 0), options: [])
        let glow = CGGradient(colorsSpace: space, colors: [c(tint.0, tint.1, tint.2, 0.20), c(tint.0, tint.1, tint.2, 0)] as CFArray, locations: [0, 1])!
        ctx.drawRadialGradient(glow, startCenter: CGPoint(x: s / 2, y: s / 2), startRadius: 0,
                               endCenter: CGPoint(x: s / 2, y: s / 2), endRadius: s * 0.6, options: [])

        func card(_ rect: CGRect, radius: CGFloat, fill: CGColor, shadow: CGFloat, sheen: CGFloat) {
            let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 40, color: c(0, 0, 0, shadow))
            ctx.addPath(path); ctx.setFillColor(fill); ctx.fillPath()
            ctx.restoreGState()
            ctx.saveGState()
            ctx.addPath(path); ctx.clip()
            let g = CGGradient(colorsSpace: space, colors: [c(255, 255, 255, sheen), c(255, 255, 255, 0)] as CFArray, locations: [0, 1])!
            ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: rect.maxY), end: CGPoint(x: 0, y: rect.midY), options: [])
            ctx.restoreGState()
        }

        // Stacked bars above and below, slimmer and dimmer towards the edges.
        let x: CGFloat = 196, w: CGFloat = 632
        let surface = c(52, 58, 55), dim = c(46, 51, 48)
        card(CGRect(x: x + 40, y: 786, width: w - 80, height: 70), radius: 35, fill: dim, shadow: 0.3, sheen: 0.06)
        card(CGRect(x: x, y: 686, width: w, height: 84), radius: 42, fill: surface, shadow: 0.35, sheen: 0.08)
        card(CGRect(x: x, y: 254, width: w, height: 84), radius: 42, fill: surface, shadow: 0.35, sheen: 0.08)
        card(CGRect(x: x + 40, y: 168, width: w - 80, height: 70), radius: 35, fill: dim, shadow: 0.3, sheen: 0.06)

        // The lime card, with the ribbon "A" in ink.
        let hero = CGRect(x: x - 24, y: 360, width: w + 48, height: 304)
        card(hero, radius: 76, fill: accent, shadow: 0.5, sheen: 0.22)

        // Tint the logo: draw it into a transparent layer, then flood it with ink where it is opaque.
        let tinted = CGContext(data: nil, width: logo.width, height: logo.height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                               bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let full = CGRect(x: 0, y: 0, width: logo.width, height: logo.height)
        tinted.draw(logo, in: full)
        tinted.setBlendMode(.sourceIn)
        tinted.setFillColor(ink)
        tinted.fill(full)
        let mark = tinted.makeImage()!

        // The glyph spans about 83% of its artwork, so size the artwork for a ~200 px tall "A".
        let drawn: CGFloat = 250 / 0.83
        let rect = CGRect(x: hero.midX - drawn / 2, y: hero.midY - drawn / 2 + 4, width: drawn, height: drawn)
        ctx.interpolationQuality = .high
        ctx.draw(mark, in: rect)

        let out = URL(fileURLWithPath: args[2])
        let d = CGImageDestinationCreateWithURL(out as CFURL, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(d, ctx.makeImage()!, nil)
        CGImageDestinationFinalize(d)
        print("wrote \(out.path)")
    }
}
