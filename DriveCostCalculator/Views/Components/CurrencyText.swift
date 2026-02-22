import SwiftUI

struct CurrencyText: View {
    let amount: Double
    let style: CurrencyStyle

    enum CurrencyStyle {
        case large
        case medium
        case small
        case inline
    }

    var body: some View {
        Text(formatted)
            .font(font)
            .fontWeight(fontWeight)
    }

    private var formatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(Int(amount))"
    }

    private var font: Font {
        switch style {
        case .large: return .system(size: 36, design: .rounded)
        case .medium: return .system(size: 24, design: .rounded)
        case .small: return .system(size: 16, design: .rounded)
        case .inline: return .body
        }
    }

    private var fontWeight: Font.Weight {
        switch style {
        case .large, .medium: return .bold
        case .small, .inline: return .medium
        }
    }
}
