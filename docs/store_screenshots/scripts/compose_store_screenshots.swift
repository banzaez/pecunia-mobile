import Foundation
import AppKit
import CoreGraphics

struct Slide {
    let inputFile: String
    let outputFile: String
    let badge: String
    let titleLine1: String
    let titleLine2: String
    let subtitle: String
}

let slides: [Slide] = [
    Slide(
        inputFile: "screen_1_home.png",
        outputFile: "01_overview.png",
        badge: "PECUNIA • PERSONAL FINANCE",
        titleLine1: "All Finances",
        titleLine2: "at a Glance",
        subtitle: "Track balances, wallets & daily cash flow"
    ),
    Slide(
        inputFile: "screen_2_transactions.png",
        outputFile: "02_transactions.png",
        badge: "INSTANT ENTRY",
        titleLine1: "Log Expenses",
        titleLine2: "in Seconds",
        subtitle: "Fast transactions with smart categories"
    ),
    Slide(
        inputFile: "screen_3_lists.png",
        outputFile: "03_lists.png",
        badge: "SMART SHOPPING LISTS",
        titleLine1: "Plan & Track",
        titleLine2: "Every Trip",
        subtitle: "Checklists, item prices & live budget limits"
    ),
    Slide(
        inputFile: "screen_4_loans.png",
        outputFile: "04_loans.png",
        badge: "LOANS & CREDITS",
        titleLine1: "Stay Ahead",
        titleLine2: "of Every Debt",
        subtitle: "Track loans, credit cards & payment dates"
    ),
    Slide(
        inputFile: "screen_5_analytics.png",
        outputFile: "05_analytics.png",
        badge: "VISUAL ANALYTICS",
        titleLine1: "Clear Spending",
        titleLine2: "Insights",
        subtitle: "See exactly where your money goes each month"
    ),
]

struct FormFactor {
    let rawSubdir: String
    let outDir: String
    let canvasW: CGFloat
    let canvasH: CGFloat
    let deviceW: CGFloat
    let deviceH: CGFloat
    let bezel: CGFloat
    let outerRadius: CGFloat
    let innerRadius: CGFloat
    let bottomMargin: CGFloat
    let badgeSize: CGFloat
    let pillYTop: CGFloat
    let titleSize: CGFloat
    let titleY1: CGFloat
    let titleY2: CGFloat
    let subSize: CGFloat
    let subY: CGFloat
}

let projectDir = FileManager.default.currentDirectoryPath
let rawBaseDir = "\(projectDir)/store_screenshots/scripts/raw_screens"

let formFactors = [
    FormFactor(
        rawSubdir: "phone",
        outDir: "\(projectDir)/store_screenshots/phone",
        canvasW: 1290,
        canvasH: 2796,
        deviceW: 940,
        deviceH: 2034,
        bezel: 22,
        outerRadius: 112,
        innerRadius: 92,
        bottomMargin: 110,
        badgeSize: 24,
        pillYTop: 136,
        titleSize: 88,
        titleY1: 224,
        titleY2: 320,
        subSize: 34,
        subY: 444
    ),
    FormFactor(
        rawSubdir: "tablet",
        outDir: "\(projectDir)/store_screenshots/tablet",
        canvasW: 1600,
        canvasH: 2560,
        deviceW: 1240,
        deviceH: 1984,
        bezel: 26,
        outerRadius: 64,
        innerRadius: 42,
        bottomMargin: 76,
        badgeSize: 24,
        pillYTop: 72,
        titleSize: 88,
        titleY1: 150,
        titleY2: 244,
        subSize: 34,
        subY: 364
    ),
]

let colorSpace = CGColorSpaceCreateDeviceRGB()

func drawText(
    _ text: String,
    font: NSFont,
    color: NSColor,
    centerX: CGFloat,
    canvasH: CGFloat,
    yTopDown: CGFloat,
    letterSpacing: CGFloat = 0
) {
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: style,
        .kern: letterSpacing,
    ]
    let str = NSAttributedString(string: text, attributes: attrs)
    let size = str.size()
    let rect = CGRect(
        x: centerX - size.width / 2.0,
        y: canvasH - yTopDown - size.height,
        width: size.width,
        height: size.height
    )
    str.draw(in: rect)
}

for ff in formFactors {
    try FileManager.default.createDirectory(atPath: ff.outDir, withIntermediateDirectories: true)
    let rawDir = "\(rawBaseDir)/\(ff.rawSubdir)"
    let W = ff.canvasW
    let H = ff.canvasH

    for slide in slides {
        guard let nsScreen = NSImage(contentsOfFile: "\(rawDir)/\(slide.inputFile)"),
              let cgScreen = nsScreen.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            fatalError("Failed to load \(rawDir)/\(slide.inputFile)")
        }

        guard let ctx = CGContext(
            data: nil,
            width: Int(W),
            height: Int(H),
            bitsPerComponent: 8,
            bytesPerRow: Int(W) * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            fatalError("Failed to create CGContext")
        }

        // 1. Obsidian base background
        ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [5.0/255.0, 8.0/255.0, 10.0/255.0, 1.0])!)
        ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

        // 2. Ambient emerald glow behind device
        let bgClear: [CGFloat] = [5.0/255.0, 8.0/255.0, 10.0/255.0, 0.0]
        let glowCenter = CGPoint(x: W / 2, y: H * 0.42)
        let c1 = CGColor(colorSpace: colorSpace, components: [22.0/255.0, 163.0/255.0, 74.0/255.0, 0.28])!
        let c2 = CGColor(colorSpace: colorSpace, components: [14.0/255.0, 65.0/255.0, 36.0/255.0, 0.14])!
        let c3 = CGColor(colorSpace: colorSpace, components: bgClear)!
        if let grad = CGGradient(colorsSpace: colorSpace, colors: [c1, c2, c3] as CFArray, locations: [0.0, 0.45, 1.0]) {
            ctx.drawRadialGradient(grad, startCenter: glowCenter, startRadius: 40, endCenter: glowCenter, endRadius: W * 0.72, options: [])
        }

        // Subtle top glow
        let topGlowCenter = CGPoint(x: W * 0.5, y: H * 0.92)
        let tc1 = CGColor(colorSpace: colorSpace, components: [34.0/255.0, 197.0/255.0, 94.0/255.0, 0.14])!
        let tc2 = CGColor(colorSpace: colorSpace, components: bgClear)!
        if let topGrad = CGGradient(colorsSpace: colorSpace, colors: [tc1, tc2] as CFArray, locations: [0.0, 1.0]) {
            ctx.drawRadialGradient(topGrad, startCenter: topGlowCenter, startRadius: 10, endCenter: topGlowCenter, endRadius: W * 0.55, options: [])
        }

        // 3. Draw typography using NSGraphicsContext
        let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: false)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = nsCtx

        // Badge pill
        let badgeFont = NSFont.systemFont(ofSize: ff.badgeSize, weight: .semibold)
        let badgeAttrs: [NSAttributedString.Key: Any] = [
            .font: badgeFont,
            .foregroundColor: NSColor(calibratedRed: 74/255, green: 222/255, blue: 128/255, alpha: 1.0),
            .kern: 2.2,
        ]
        let badgeStr = NSAttributedString(string: slide.badge, attributes: badgeAttrs)
        let badgeSize = badgeStr.size()
        let pillW = badgeSize.width + 56
        let pillH: CGFloat = 50
        let pillX = (W - pillW) / 2.0
        let pillRect = CGRect(x: pillX, y: H - ff.pillYTop - pillH, width: pillW, height: pillH)
        let pillPath = CGPath(roundedRect: pillRect, cornerWidth: pillH / 2, cornerHeight: pillH / 2, transform: nil)
        ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [34.0/255.0, 197.0/255.0, 94.0/255.0, 0.12])!)
        ctx.addPath(pillPath)
        ctx.fillPath()
        ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [34.0/255.0, 197.0/255.0, 94.0/255.0, 0.35])!)
        ctx.setLineWidth(2.0)
        ctx.addPath(pillPath)
        ctx.strokePath()
        badgeStr.draw(at: CGPoint(x: pillX + 28, y: H - ff.pillYTop - pillH + (pillH - badgeSize.height) / 2 + 1))

        // Headline
        let titleFont = NSFont.systemFont(ofSize: ff.titleSize, weight: .bold)
        drawText(slide.titleLine1, font: titleFont, color: .white, centerX: W / 2, canvasH: H, yTopDown: ff.titleY1, letterSpacing: -1.5)
        drawText(slide.titleLine2, font: titleFont, color: .white, centerX: W / 2, canvasH: H, yTopDown: ff.titleY2, letterSpacing: -1.5)

        // Subtitle
        let subFont = NSFont.systemFont(ofSize: ff.subSize, weight: .regular)
        let subColor = NSColor(calibratedRed: 156/255, green: 163/255, blue: 175/255, alpha: 1.0)
        drawText(slide.subtitle, font: subFont, color: subColor, centerX: W / 2, canvasH: H, yTopDown: ff.subY, letterSpacing: -0.2)

        NSGraphicsContext.restoreGraphicsState()

        // 4. Device bezel & screen
        let outerW = ff.deviceW + ff.bezel * 2
        let outerH = ff.deviceH + ff.bezel * 2
        let outerX = (W - outerW) / 2.0
        let outerY = ff.bottomMargin

        let outerRect = CGRect(x: outerX, y: outerY, width: outerW, height: outerH)
        let outerPath = CGPath(roundedRect: outerRect, cornerWidth: ff.outerRadius, cornerHeight: ff.outerRadius, transform: nil)

        // Soft drop shadow
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -24), blur: 70, color: CGColor(colorSpace: colorSpace, components: [0, 0, 0, 0.75])!)
        ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [18.0/255.0, 22.0/255.0, 26.0/255.0, 1.0])!)
        ctx.addPath(outerPath)
        ctx.fillPath()
        ctx.restoreGState()

        // Metallic titanium rim
        ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [68.0/255.0, 76.0/255.0, 86.0/255.0, 0.85])!)
        ctx.setLineWidth(4.0)
        ctx.addPath(outerPath)
        ctx.strokePath()

        // Inner screen clip
        let screenRect = CGRect(x: outerX + ff.bezel, y: outerY + ff.bezel, width: ff.deviceW, height: ff.deviceH)
        let screenPath = CGPath(roundedRect: screenRect, cornerWidth: ff.innerRadius, cornerHeight: ff.innerRadius, transform: nil)
        ctx.saveGState()
        ctx.addPath(screenPath)
        ctx.clip()
        ctx.interpolationQuality = .high
        ctx.draw(cgScreen, in: screenRect)
        ctx.restoreGState()

        if let outImg = ctx.makeImage() {
            let rep = NSBitmapImageRep(cgImage: outImg)
            if let png = rep.representation(using: .png, properties: [:]) {
                try png.write(to: URL(fileURLWithPath: "\(ff.outDir)/\(slide.outputFile)"))
                print("Generated \(ff.outDir)/\(slide.outputFile)")
            }
        }
    }
}
