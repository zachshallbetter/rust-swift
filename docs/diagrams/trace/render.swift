import AppKit
import Foundation
import ImageIO
import UniformTypeIdentifiers

struct Trace: Decodable {
    let state: String
    let action: String
    let rust: String
    let swift: String
}

enum Symbol { case file, terminal, package, check, window }

let width = 520
let height = 328
let pixelScale = 2
let fps = 12
let frames = 50
let border = color(0x353C46)
let background = color(0x0D1117)
let panel = color(0x161B22)
let foreground = color(0xF0F3F6)
let muted = color(0xAAB4C2)
let rustAccent = color(0xF6A56C)
let swiftAccent = color(0xB8A5FF)
let matched = color(0x60DC93)

func color(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16) / 255, green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}

func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

func path(_ points: [CGPoint], ink: NSColor, weight: CGFloat = 2) {
    let line = NSBezierPath()
    line.move(to: points[0])
    for p in points.dropFirst() { line.line(to: p) }
    line.lineWidth = weight
    line.lineJoinStyle = .round
    line.lineCapStyle = .round
    ink.setStroke()
    line.stroke()
}

func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, fill: NSColor, stroke: NSColor) {
    let shape = NSBezierPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), xRadius: 12, yRadius: 12)
    fill.setFill()
    shape.fill()
    stroke.setStroke()
    shape.stroke()
}

func label(_ value: String, x: CGFloat, y: CGFloat, size: CGFloat, ink: NSColor, code: Bool = false) {
    let font = code ? NSFont.monospacedSystemFont(ofSize: size, weight: .semibold)
        : NSFont.systemFont(ofSize: size, weight: .semibold)
    (value as NSString).draw(at: point(x, y), withAttributes: [.font: font, .foregroundColor: ink])
}

func icon(_ symbol: Symbol, x: CGFloat, y: CGFloat, ink: NSColor) {
    func draw(_ coords: [(CGFloat, CGFloat)]) {
        path(coords.map { point(x + $0.0, y + $0.1) }, ink: ink, weight: 1.7)
    }
    switch symbol {
    case .file:
        draw([(3, 1), (11, 1), (16, 6), (16, 18), (3, 18), (3, 1)])
        draw([(11, 1), (11, 6), (16, 6)])
    case .terminal:
        draw([(2, 3), (7, 8), (2, 13)])
        draw([(10, 13), (17, 13)])
    case .package:
        draw([(9, 1), (17, 5), (17, 14), (9, 18), (1, 14), (1, 5), (9, 1)])
        draw([(1, 5), (9, 9), (17, 5)])
        draw([(9, 9), (9, 18)])
    case .check:
        draw([(1, 9), (7, 15), (18, 3)])
    case .window:
        draw([(1, 2), (18, 2), (18, 16), (1, 16), (1, 2)])
        draw([(1, 6), (18, 6)])
    }
}

func wire(_ points: [CGPoint], ink: NSColor, time: Double, start: Double, finish: Double) {
    path(points, ink: border)
    let progress = CGFloat(min(1, max(0, (time - start) / (finish - start))))
    guard progress > 0 else { return }
    let sections = zip(points, points.dropFirst())
    let length = sections.reduce(CGFloat(0)) { $0 + hypot($1.1.x - $1.0.x, $1.1.y - $1.0.y) }
    var remaining = length * progress
    var traced = [points[0]]
    for (from, to) in sections {
        let distance = hypot(to.x - from.x, to.y - from.y)
        let fraction = min(1, remaining / distance)
        traced.append(point(from.x + (to.x - from.x) * fraction, from.y + (to.y - from.y) * fraction))
        remaining -= distance
        if remaining <= 0 { break }
    }
    path(traced, ink: ink)
    let tip = traced[traced.count - 1]
    ink.setFill()
    NSBezierPath(ovalIn: CGRect(x: tip.x - 3, y: tip.y - 3, width: 6, height: 6)).fill()
}

func render(_ trace: Trace, time: Double) -> CGImage {
    let context = CGContext(data: nil, width: width * pixelScale, height: height * pixelScale,
                            bitsPerComponent: 8, bytesPerRow: width * pixelScale * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.translateBy(x: 0, y: CGFloat(height * pixelScale))
    context.scaleBy(x: CGFloat(pixelScale), y: -CGFloat(pixelScale))
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: true)
    defer { NSGraphicsContext.restoreGraphicsState() }

    box(0.5, 0.5, CGFloat(width - 1), CGFloat(height - 1), fill: background, stroke: border)
    path([point(260, 74), point(260, 86)], ink: border)
    wire([point(260, 86), point(134, 86), point(134, 104)],
         ink: rustAccent, time: time, start: 0.45, finish: 1.2)
    wire([point(260, 86), point(386, 86), point(386, 104)],
         ink: swiftAccent, time: time, start: 0.65, finish: 1.4)
    wire([point(134, 202), point(134, 226), point(127, 226), point(127, 252)],
         ink: rustAccent, time: time, start: 1.65, finish: 2.2)
    wire([point(348, 202), point(348, 230), point(231, 230), point(231, 252)],
         ink: swiftAccent, time: time, start: 1.83, finish: 2.42)
    wire([point(447, 202), point(447, 252)], ink: swiftAccent, time: time, start: 1.83, finish: 2.42)

    box(110, 16, 300, 58, fill: panel, stroke: border)
    icon(.file, x: 127, y: 31, ink: muted)
    label("Example input", x: 153, y: 25, size: 15, ink: muted)
    label("\(trace.state) + \(trace.action)", x: 153, y: 44, size: 19, ink: foreground, code: true)

    box(24, 104, 220, 98, fill: panel, stroke: rustAccent)
    icon(.terminal, x: 40, y: 120, ink: rustAccent)
    label("Rust reference", x: 65, y: 117, size: 18, ink: foreground)
    label("rustc", x: 40, y: 143, size: 15, ink: muted, code: true)
    if time >= 1.55 { label(trace.rust, x: 40, y: 166, size: 23, ink: rustAccent, code: true) }

    box(276, 104, 220, 98, fill: panel, stroke: swiftAccent)
    icon(.package, x: 292, y: 120, ink: swiftAccent)
    label("Generated Swift", x: 317, y: 117, size: 18, ink: foreground)
    label("rust-swift compile", x: 292, y: 143, size: 15, ink: muted, code: true)
    if time >= 1.73 { label(trace.swift, x: 292, y: 166, size: 23, ink: swiftAccent, code: true) }

    let verified = time >= 2.5 && trace.rust == trace.swift
    box(24, 252, 270, 60, fill: verified ? color(0x13261D) : panel, stroke: verified ? matched : border)
    if verified { icon(.check, x: 40, y: 273, ink: matched) }
    label(verified ? "Outputs match" : "Compare outputs", x: 68, y: 269, size: 20, ink: verified ? matched : foreground)

    box(328, 252, 168, 60, fill: panel, stroke: border)
    icon(.window, x: 343, y: 266, ink: swiftAccent)
    label("Swift app", x: 368, y: 262, size: 19, ink: foreground)
    label("Imports package", x: 343, y: 286, size: 14, ink: muted)
    return context.makeImage()!
}

func save(_ image: CGImage, to file: URL) {
    let writer = CGImageDestinationCreateWithURL(file as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(writer, image, nil)
    precondition(CGImageDestinationFinalize(writer), "Could not write \(file.path)")
}

let arguments = CommandLine.arguments
precondition(arguments.count == 3, "Usage: swift render.swift trace.json output-directory")
let trace = try JSONDecoder().decode(Trace.self, from: Data(contentsOf: URL(fileURLWithPath: arguments[1])))
precondition(trace.rust == trace.swift, "The two compilers returned different results")
let output = URL(fileURLWithPath: arguments[2], isDirectory: true)
let sequence = output.appendingPathComponent("frames", isDirectory: true)
try FileManager.default.createDirectory(at: sequence, withIntermediateDirectories: true)
for frame in 0..<frames {
    let image = render(trace, time: Double(frame) / Double(fps))
    save(image, to: sequence.appendingPathComponent(String(format: "%03d.png", frame)))
    if frame == frames - 1 { save(image, to: output.appendingPathComponent("trace-still.png")) }
}
