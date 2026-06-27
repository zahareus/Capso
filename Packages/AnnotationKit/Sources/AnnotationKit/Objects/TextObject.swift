import Foundation
import CoreGraphics
import AppKit

/// Visual preset for text annotations, mirroring CleanShot X's style picker.
public enum TextStyle: String, CaseIterable, Sendable {
    case standard       // Plain text, system font
    case rounded        // Text on a rounded-pill background
    case outlined       // Text with outline stroke, no fill
    case mono           // Monospace font, no background
    case box            // Text on a rectangular background
    case monoBox        // Monospace font on a rectangular background
    case roundedBox     // Text on a rounded-rectangle background
    case whiteLabel     // CleanShot-style: black text on a fixed white rounded panel

    public var usesMonoFont: Bool {
        self == .mono || self == .monoBox
    }

    public var hasBackground: Bool {
        switch self {
        case .rounded, .box, .monoBox, .roundedBox, .whiteLabel: return true
        default: return false
        }
    }

    public var cornerRadius: CGFloat {
        switch self {
        case .rounded: return .greatestFiniteMagnitude  // pill shape
        case .roundedBox, .whiteLabel: return 8
        default: return 0
        }
    }

    public var isOutlined: Bool { self == .outlined }

    /// Background fill that ignores the chosen stroke color. `nil` means the
    /// background (when present) follows the user's selected color.
    public var fixedBackgroundColor: NSColor? {
        self == .whiteLabel ? .white : nil
    }

    /// Text color that ignores the chosen stroke color. `nil` means the text
    /// color follows the default rules for the style.
    public var fixedTextColor: NSColor? {
        self == .whiteLabel ? .black : nil
    }

    public var label: String {
        switch self {
        case .standard: return "Standard"
        case .rounded: return "Rounded"
        case .outlined: return "Outlined"
        case .mono: return "Mono"
        case .box: return "Box"
        case .monoBox: return "Mono Box"
        case .roundedBox: return "Rounded Box"
        case .whiteLabel: return "Black on White"
        }
    }
}

public final class TextObject: AnnotationObject, @unchecked Sendable {
    public let id = ObjectID()
    public var style: StrokeStyle
    public var text: String
    public var origin: CGPoint
    public var fontSize: CGFloat
    public var fontName: String
    public var textStyle: TextStyle

    public init(text: String, origin: CGPoint, fontSize: CGFloat = 48, fontName: String = ".AppleSystemUIFont", style: StrokeStyle = StrokeStyle(), textStyle: TextStyle = .standard) {
        self.text = text
        self.origin = origin
        self.fontSize = fontSize
        self.fontName = fontName
        self.style = style
        self.textStyle = textStyle
    }

    private var effectiveFontName: String {
        textStyle.usesMonoFont ? "SF Mono" : fontName
    }

    private var attributes: [NSAttributedString.Key: Any] {
        let font = NSFont(name: effectiveFontName, size: fontSize) ?? NSFont.systemFont(ofSize: fontSize, weight: .medium)
        let fgColor: NSColor
        if let fixed = textStyle.fixedTextColor {
            // Style forces its own text color regardless of stroke color.
            fgColor = fixed
        } else if textStyle.hasBackground {
            // White text on colored background
            fgColor = .white
        } else if textStyle.isOutlined {
            fgColor = .clear  // drawn via stroke
        } else {
            fgColor = style.color.nsColor.withAlphaComponent(style.opacity)
        }
        return [
            .font: font,
            .foregroundColor: fgColor,
        ]
    }

    /// Padding around text for styles with backgrounds.
    private var padding: CGFloat {
        textStyle.hasBackground ? fontSize * 0.3 : 0
    }

    public var bounds: CGRect {
        let size = (text as NSString).size(withAttributes: attributes)
        let p = padding
        return CGRect(
            origin: CGPoint(x: origin.x - p, y: origin.y - p),
            size: CGSize(width: size.width + p * 2, height: size.height + p * 2)
        )
    }

    public func hitTest(point: CGPoint, threshold: CGFloat) -> Bool {
        bounds.insetBy(dx: -threshold, dy: -threshold).contains(point)
    }

    public func render(in ctx: CGContext) {
        let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: true)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = nsCtx

        let textSize = (text as NSString).size(withAttributes: attributes)
        let p = padding
        let bgRect = CGRect(
            origin: CGPoint(x: origin.x - p, y: origin.y - p),
            size: CGSize(width: textSize.width + p * 2, height: textSize.height + p * 2)
        )

        let bgColor = textStyle.fixedBackgroundColor ?? style.color.nsColor.withAlphaComponent(style.opacity)

        if textStyle.hasBackground {
            let radius: CGFloat
            if textStyle.cornerRadius == .greatestFiniteMagnitude {
                radius = bgRect.height / 2  // pill
            } else {
                radius = textStyle.cornerRadius
            }
            let path = NSBezierPath(roundedRect: bgRect, xRadius: radius, yRadius: radius)
            bgColor.setFill()
            path.fill()
        }

        if textStyle.isOutlined {
            // Draw outlined text using stroke
            let font = NSFont(name: effectiveFontName, size: fontSize) ?? NSFont.systemFont(ofSize: fontSize, weight: .medium)
            let outlineAttrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor.clear,
                .strokeColor: bgColor,
                .strokeWidth: NSNumber(value: -3.0),
            ]
            (text as NSString).draw(at: origin, withAttributes: outlineAttrs)
        } else {
            (text as NSString).draw(at: origin, withAttributes: attributes)
        }

        NSGraphicsContext.restoreGraphicsState()
    }

    public func move(by delta: CGSize) {
        origin.x += delta.width
        origin.y += delta.height
    }

    public func copy() -> any AnnotationObject {
        TextObject(text: text, origin: origin, fontSize: fontSize, fontName: fontName, style: style, textStyle: textStyle)
    }
}
