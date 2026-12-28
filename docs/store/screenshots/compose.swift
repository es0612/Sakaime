// ストア用の画像を作る: 無地の背景に一言を置き、その下に本物の画面を縮めて置く。画面の中身は描き変えない。
// 使い方（Mac、リポジトリの一番上で）: swift docs/store/screenshots/compose.swift
// 入力は docs/store/screenshots/raw/ の 4 枚、出力は docs/store/screenshots/ の 4 枚（1320x2868）と一覧の sheet.png。
import AppKit
import CoreText
import ImageIO
import UniformTypeIdentifiers

typealias RGB = (CGFloat, CGFloat, CGFloat)
struct Shot { let name: String; let lines: [String]; let background: RGB; let text: RGB }

/// 色はアプリの Palette.swift と同じ値。
let ink: RGB = (0.063, 0.141, 0.173), coral: RGB = (1.0, 0.451, 0.333), white: RGB = (1, 1, 1)
let shots = [
    Shot(name: "1-seno", lines: ["「完了」って、", "どこまで？"], background: ink, text: white),
    Shot(name: "2-answer", lines: ["1台を回して、", "伏せて答える"], background: coral, text: ink),
    Shot(name: "3-book", lines: ["決めた線は、", "ことば帳に残る"], background: ink, text: white),
    Shot(name: "4-topics", lines: ["仕事も家族も、", "21語から"], background: coral, text: ink),
]
let width = 1320, height = 2868
let folder = URL(fileURLWithPath: "docs/store/screenshots")
let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

func color(_ c: RGB) -> CGColor { CGColor(colorSpace: sRGB, components: [c.0, c.1, c.2, 1])! }

func load(_ url: URL) -> CGImage {
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fail("読めない: \(url.path)") }
    return image
}

func save(_ image: CGImage, _ url: URL) {
    guard let out = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fail("書けない: \(url.path)")
    }
    CGImageDestinationAddImage(out, image, nil)
    guard CGImageDestinationFinalize(out) else { fail("書けない: \(url.path)") }
}

/// 透明なし。ストアは透明のある PNG を受け付けない。
func canvas(_ width: Int, _ height: Int) -> CGContext {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: sRGB, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.interpolationQuality = .high
    return context
}

func compose(_ shot: Shot, screen: CGImage) -> CGImage {
    let w = CGFloat(width), h = CGFloat(height)
    let context = canvas(width, height)
    context.setFillColor(color(shot.background))
    context.fill(CGRect(x: 0, y: 0, width: w, height: h))

    let fontSize = w * 0.108, lineHeight = fontSize * 1.28, top = h * 0.035
    let font = CTFontCreateWithName("HiraginoSans-W8" as CFString, fontSize, nil)
    guard CTFontCopyPostScriptName(font) as String == "HiraginoSans-W8" else { fail("ヒラギノ角ゴ W8 が無い") }
    for (i, text) in shot.lines.enumerated() {
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
            .font: font, .init(kCTForegroundColorAttributeName as String): color(shot.text),
        ]))
        let box = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        guard box.width < w * 0.92 else { fail("一言が幅に入らない: \(text)") }
        context.textPosition = CGPoint(x: (w - box.width) / 2 - box.minX, y: h - top - lineHeight * CGFloat(i) - fontSize)
        CTLineDraw(line, context)
    }

    let areaTop = top + lineHeight * 2 + h * 0.022, bottom = h * 0.03
    let scale = min((h - areaTop - bottom) / CGFloat(screen.height), w * 0.88 / CGFloat(screen.width))
    let size = CGSize(width: CGFloat(screen.width) * scale, height: CGFloat(screen.height) * scale)
    let frame = CGRect(x: (w - size.width) / 2, y: h - areaTop - size.height, width: size.width, height: size.height)
    context.addPath(CGPath(roundedRect: frame, cornerWidth: w * 0.08, cornerHeight: w * 0.08, transform: nil))
    context.clip()
    context.draw(screen, in: frame)
    return context.makeImage()!
}

let images = shots.map { shot -> CGImage in
    let image = compose(shot, screen: load(folder.appendingPathComponent("raw/\(shot.name).png")))
    save(image, folder.appendingPathComponent("\(shot.name).png"))
    return image
}
let gap = 40, cellWidth = 600, cellHeight = cellWidth * height / width
let sheet = canvas(gap + (cellWidth + gap) * images.count, cellHeight + gap * 2)
sheet.setFillColor(color((0.95, 0.95, 0.95)))
sheet.fill(CGRect(x: 0, y: 0, width: sheet.width, height: sheet.height))
for (i, image) in images.enumerated() {
    sheet.draw(image, in: CGRect(x: gap + (cellWidth + gap) * i, y: gap, width: cellWidth, height: cellHeight))
}
save(sheet.makeImage()!, folder.appendingPathComponent("sheet.png"))
