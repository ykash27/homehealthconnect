import SwiftUI

enum HH {
    static let bg = Color(hex: 0x04080F)
    static let surface = Color(hex: 0x0B1120)
    static let surfaceUp = Color(hex: 0x111827)
    static let border = Color(hex: 0x1F2D45)
    static let blue = Color(hex: 0x2D7EF8)
    static let purple = Color(hex: 0x7C5AF8)
    static let teal = Color(hex: 0x0DC8A4)
    static let amber = Color(hex: 0xF59E0B)
    static let red = Color(hex: 0xF43F5E)
    static let green = Color(hex: 0x10B981)
    static let text = Color(hex: 0xF0F6FF)
    static let textMid = Color(hex: 0x94A3B8)
    static let textDim = Color(hex: 0x3D5166)

    static func risk(_ level: String) -> Color {
        switch level {
        case "high": return red
        case "medium": return amber
        default: return green
        }
    }

    static func status(_ value: String) -> Color {
        switch value {
        case "approved", "available": return green
        case "pending", "in-visit": return amber
        case "paid", "scheduled": return blue
        case "open": return teal
        case "invoiced": return purple
        default: return textMid
        }
    }

    static func money(_ value: Double) -> String {
        value.formatted(.currency(code: "USD"))
    }

    static func agencyColor(_ id: String) -> Color {
        switch id {
        case "ag2": return teal
        case "ag3": return purple
        default: return blue
        }
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }

    init(hexString: String) {
        let cleaned = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        self.init(hex: UInt32(value))
    }
}

struct CardBackground: ViewModifier {
    var border: Color = HH.border
    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(HH.surface)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

extension View {
    func hhCard(border: Color = HH.border) -> some View {
        modifier(CardBackground(border: border))
    }
}
