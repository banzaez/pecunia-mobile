import Foundation
import AppKit
import CoreGraphics

let projectDir = FileManager.default.currentDirectoryPath
let iconPath = "\(projectDir)/assets/app_icon/app_icon_1024.png"
let rawBaseDir = "\(projectDir)/store_screenshots/scripts/raw_screens"

struct FeatureVariant {
    let rawSubdir: String
    let outPath: String
    let isLight: Bool
}

let variants = [
    FeatureVariant(
        rawSubdir: "phone",
        outPath: "\(projectDir)/store_screenshots/feature_graphic_1024x500.png",
        isLight: false
    ),
]

guard let iconImg = NSImage(contentsOfFile: iconPath)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    fatalError("Failed to load app icon at \(iconPath)")
}

let W: CGFloat = 1024
let H: CGFloat = 500
let cs = CGColorSpaceCreateDeviceRGB()

for variant in variants {
    let rawDir = "\(rawBaseDir)/\(variant.rawSubdir)"
    let homePath = "\(rawDir)/screen_1_home.png"
    let analyticsPath = "\(rawDir)/screen_5_analytics.png"

    guard let homeImg = NSImage(contentsOfFile: homePath)?.cgImage(forProposedRect: nil, context: nil, hints: nil),
          let analyticsImg = NSImage(contentsOfFile: analyticsPath)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Failed to load source images from \(rawDir)")
    }

    let outDir = (variant.outPath as NSString).deletingLastPathComponent
    try FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

    guard let ctx = CGContext(
        data: nil,
        width: Int(W),
        height: Int(H),
        bitsPerComponent: 8,
        bytesPerRow: Int(W) * 4,
        space: cs,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        fatalError("Failed to create CGContext")
    }

    // 1. Background
    if variant.isLight {
        ctx.setFillColor(CGColor(colorSpace: cs, components: [244/255, 247/255, 245/255, 1])!)
    } else {
        ctx.setFillColor(CGColor(colorSpace: cs, components: [5/255, 8/255, 10/255, 1])!)
    }
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

    // 2. Emerald ambient glows
    let bgClear: [CGFloat]
    if variant.isLight {
        bgClear = [244.0/255.0, 247.0/255.0, 245.0/255.0, 0.0]
    } else {
        bgClear = [5.0/255.0, 8.0/255.0, 10.0/255.0, 0.0]
    }
    func drawGlow(center: CGPoint, radius: CGFloat, alpha: CGFloat) {
        let c1 = CGColor(colorSpace: cs, components: [22/255, 163/255, 74/255, alpha])!
        let c2 = CGColor(colorSpace: cs, components: [12/255, 58/255, 32/255, alpha * 0.45])!
        let c3 = CGColor(colorSpace: cs, components: bgClear)!
        if let g = CGGradient(colorsSpace: cs, colors: [c1, c2, c3] as CFArray, locations: [0.0, 0.45, 1.0]) {
            ctx.drawRadialGradient(g, startCenter: center, startRadius: 10, endCenter: center, endRadius: radius, options: [])
        }
    }

    drawGlow(center: CGPoint(x: 760, y: 240), radius: 420, alpha: variant.isLight ? 0.18 : 0.34)
    drawGlow(center: CGPoint(x: 150, y: 390), radius: 320, alpha: variant.isLight ? 0.12 : 0.22)

    // 3. Helper to draw a framed phone mockup
    func drawPhone(image: CGImage, x: CGFloat, y: CGFloat, w: CGFloat, angleDeg: CGFloat) {
        let h = w * (844.0 / 390.0)
        let bezel: CGFloat = 7
        let outerW = w + bezel * 2
        let outerH = h + bezel * 2

        ctx.saveGState()
        ctx.translateBy(x: x + outerW / 2, y: y + outerH / 2)
        ctx.rotate(by: angleDeg * .pi / 180.0)
        ctx.translateBy(x: -outerW / 2, y: -outerH / 2)

        let outerRect = CGRect(x: 0, y: 0, width: outerW, height: outerH)
        let outerPath = CGPath(roundedRect: outerRect, cornerWidth: 34, cornerHeight: 34, transform: nil)

        ctx.saveGState()
        ctx.setShadow(
            offset: CGSize(width: -8, height: -10),
            blur: variant.isLight ? 24 : 32,
            color: CGColor(colorSpace: cs, components: [0, 0, 0, variant.isLight ? 0.25 : 0.8])!
        )
        if variant.isLight {
            ctx.setFillColor(CGColor(colorSpace: cs, components: [232/255, 236/255, 239/255, 1])!)
        } else {
            ctx.setFillColor(CGColor(colorSpace: cs, components: [18/255, 22/255, 26/255, 1])!)
        }
        ctx.addPath(outerPath)
        ctx.fillPath()
        ctx.restoreGState()

        if variant.isLight {
            ctx.setStrokeColor(CGColor(colorSpace: cs, components: [203/255, 213/255, 225/255, 0.95])!)
        } else {
            ctx.setStrokeColor(CGColor(colorSpace: cs, components: [78/255, 88/255, 98/255, 0.9])!)
        }
        ctx.setLineWidth(2.0)
        ctx.addPath(outerPath)
        ctx.strokePath()

        let screenRect = CGRect(x: bezel, y: bezel, width: w, height: h)
        let screenPath = CGPath(roundedRect: screenRect, cornerWidth: 27, cornerHeight: 27, transform: nil)
        ctx.saveGState()
        ctx.addPath(screenPath)
        ctx.clip()
        ctx.interpolationQuality = .high
        ctx.draw(image, in: screenRect)
        ctx.restoreGState()

        ctx.restoreGState()
    }

    // Back phone (Analytics) + Front phone (Home)
    drawPhone(image: analyticsImg, x: 745, y: -155, w: 235, angleDeg: -7.5)
    drawPhone(image: homeImg, x: 545, y: -135, w: 255, angleDeg: -7.5)

    // 4. Left side: App Icon + Title + Subtitle + Feature Pills
    let iconSize: CGFloat = 92
    let iconRect = CGRect(x: 68, y: H - 72 - iconSize, width: iconSize, height: iconSize)
    let iconPathCG = CGPath(roundedRect: iconRect, cornerWidth: 22, cornerHeight: 22, transform: nil)

    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -6),
        blur: 20,
        color: CGColor(colorSpace: cs, components: [0, 0, 0, variant.isLight ? 0.20 : 0.65])!
    )
    ctx.setFillColor(CGColor(colorSpace: cs, components: [10/255, 14/255, 16/255, 1])!)
    ctx.addPath(iconPathCG)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(iconPathCG)
    ctx.clip()
    ctx.interpolationQuality = .high
    ctx.draw(iconImg, in: iconRect)
    ctx.restoreGState()

    ctx.setStrokeColor(CGColor(colorSpace: cs, components: [74/255, 222/255, 128/255, 0.35])!)
    ctx.setLineWidth(1.5)
    ctx.addPath(iconPathCG)
    ctx.strokePath()

    let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = nsCtx

    // Title "Pecunia"
    let titleColor = variant.isLight
        ? NSColor(calibratedRed: 17/255, green: 24/255, blue: 39/255, alpha: 1.0)
        : NSColor.white
    let titleAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 54, weight: .bold),
        .foregroundColor: titleColor,
        .kern: -1.0,
    ]
    NSAttributedString(string: "Pecunia", attributes: titleAttrs)
        .draw(at: CGPoint(x: 180, y: H - 72 - 60))

    // Small emerald label below title
    let tagColor = variant.isLight
        ? NSColor(calibratedRed: 21/255, green: 128/255, blue: 61/255, alpha: 1.0)
        : NSColor(calibratedRed: 74/255, green: 222/255, blue: 128/255, alpha: 1.0)
    let tagAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 15, weight: .semibold),
        .foregroundColor: tagColor,
        .kern: 1.4,
    ]
    NSAttributedString(string: "PERSONAL FINANCE", attributes: tagAttrs)
        .draw(at: CGPoint(x: 182, y: H - 72 - 85))

    // Main headline / tagline
    let subColor = variant.isLight
        ? NSColor(calibratedRed: 55/255, green: 65/255, blue: 81/255, alpha: 1.0)
        : NSColor(calibratedRed: 229/255, green: 231/255, blue: 235/255, alpha: 1.0)
    let subAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 28, weight: .semibold),
        .foregroundColor: subColor,
        .kern: -0.3,
    ]
    NSAttributedString(string: "Transactions, shopping lists\n& loans in one private app.", attributes: subAttrs)
        .draw(in: CGRect(x: 68, y: H - 292, width: 440, height: 84))

    // Feature pills
    let pills = ["Shopping Lists", "Loans & Debts", "100% Offline"]
    var px: CGFloat = 68
    let py: CGFloat = 96
    let pillFont = NSFont.systemFont(ofSize: 14, weight: .medium)
    let pillTextColor = variant.isLight
        ? NSColor(calibratedRed: 31/255, green: 41/255, blue: 55/255, alpha: 1.0)
        : NSColor(calibratedRed: 209/255, green: 213/255, blue: 219/255, alpha: 1.0)

    for label in pills {
        let s = NSAttributedString(string: label, attributes: [.font: pillFont, .foregroundColor: pillTextColor])
        let sz = s.size()
        let pw = sz.width + 28
        let ph: CGFloat = 34
        let pr = CGRect(x: px, y: py, width: pw, height: ph)
        let pp = CGPath(roundedRect: pr, cornerWidth: ph / 2, cornerHeight: ph / 2, transform: nil)
        if variant.isLight {
            ctx.setFillColor(CGColor(colorSpace: cs, components: [255/255, 255/255, 255/255, 0.85])!)
        } else {
            ctx.setFillColor(CGColor(colorSpace: cs, components: [255/255, 255/255, 255/255, 0.06])!)
        }
        ctx.addPath(pp)
        ctx.fillPath()
        ctx.setStrokeColor(CGColor(colorSpace: cs, components: [34/255, 197/255, 94/255, variant.isLight ? 0.35 : 0.30])!)
        ctx.setLineWidth(1.0)
        ctx.addPath(pp)
        ctx.strokePath()
        s.draw(at: CGPoint(x: px + 14, y: py + (ph - sz.height) / 2 + 1))
        px += pw + 10
    }

    NSGraphicsContext.restoreGraphicsState()

    if let outImg = ctx.makeImage() {
        let rep = NSBitmapImageRep(cgImage: outImg)
        if let png = rep.representation(using: .png, properties: [:]) {
            try png.write(to: URL(fileURLWithPath: variant.outPath))
            print("Wrote \(variant.outPath)")
        }
    }
}
