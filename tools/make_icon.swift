import AppKit

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(px)
    let rect = NSRect(x: 0, y: 0, width: s, height: s)

    let bg = NSBezierPath(roundedRect: rect.insetBy(dx: s * 0.04, dy: s * 0.04),
                          xRadius: s * 0.22, yRadius: s * 0.22)
    NSGradient(starting: NSColor(red: 0.08, green: 0.55, blue: 0.40, alpha: 1),
               ending: NSColor(red: 0.02, green: 0.25, blue: 0.22, alpha: 1))!.draw(in: bg, angle: -90)

    // crescent moon
    let moon = NSBezierPath(ovalIn: NSRect(x: s * 0.20, y: s * 0.22, width: s * 0.58, height: s * 0.58))
    let cut = NSBezierPath(ovalIn: NSRect(x: s * 0.36, y: s * 0.28, width: s * 0.5, height: s * 0.5))
    NSGraphicsContext.saveGraphicsState()
    moon.addClip()
    let p = NSBezierPath(rect: rect)
    p.append(cut)
    p.windingRule = .evenOdd
    NSColor.white.setFill()
    p.fill()
    NSGraphicsContext.restoreGraphicsState()

    // heart
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: s * 0.26),
        .foregroundColor: NSColor(red: 1.0, green: 0.82, blue: 0.35, alpha: 1)
    ]
    NSAttributedString(string: "♥", attributes: attrs).draw(at: NSPoint(x: s * 0.52, y: s * 0.38))

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let out = CommandLine.arguments[1]
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
let sizes: [(String, Int)] = [
    ("icon_16x16", 16), ("icon_16x16@2x", 32), ("icon_32x32", 32), ("icon_32x32@2x", 64),
    ("icon_128x128", 128), ("icon_128x128@2x", 256), ("icon_256x256", 256), ("icon_256x256@2x", 512),
    ("icon_512x512", 512), ("icon_512x512@2x", 1024)
]
for (name, px) in sizes {
    try! render(px).write(to: URL(fileURLWithPath: "\(out)/\(name).png"))
}
