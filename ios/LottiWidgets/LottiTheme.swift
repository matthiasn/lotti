import SwiftUI

/// Lotti's design tokens for the widget extension. The values come from
/// `assets/design_system/tokens.json`; the colours live in `Assets.xcassets`
/// under these names, each with its light and dark value.
enum LottiColor {
    /// `color.background.01`
    static let background = Color("Background01")
    /// `color.background.02`
    static let card = Color("Background02")
    /// `color.interactive.enabled`
    static let interactive = Color("Interactive")
    /// `color.text.on-interactive-alert`
    static let onInteractive = Color("OnInteractive")
    /// `color.alert.error.default`
    static let error = Color("AlertError")
    /// `color.text.high-emphasis`
    static let textHigh = Color("TextHigh")
    /// `color.text.medium-emphasis`
    static let textMedium = Color("TextMedium")
    /// `color.text.low-emphasis`
    static let textLow = Color("TextLow")
    /// `color.decorative.01`
    static let border = Color("Decorative01")
}

/// `spacing.steps` 2 to 6.
enum LottiSpace {
    static let step2: CGFloat = 4
    static let step3: CGFloat = 8
    static let step4: CGFloat = 12
    static let step5: CGFloat = 16
    static let step6: CGFloat = 24
}

/// `borderRadius.tokens.m`: a card nested inside the widget's own corner.
enum LottiRadius {
    static let m: CGFloat = 12
}

/// Sizes the widgets share, on the spacing scale: the header line is step 6
/// less step 2, the avatars twice and three times step 6.
enum LottiSize {
    static let header: CGFloat = LottiSpace.step6 - LottiSpace.step2
    static let avatarSmall: CGFloat = LottiSpace.step6 * 2
    static let avatarMedium: CGFloat = LottiSpace.step6 * 3
    /// The tallest a task's row grows: a card of one row stays a row.
    static let row: CGFloat = LottiSpace.step6 + LottiSpace.step3
    /// The glyph beside a line of `subtitle2` or `bodySmall`: their size.
    static let glyph: CGFloat = 14
    /// A glyph that stands alone, as a capture tile's: `spacing.step6`.
    static let tileGlyph: CGFloat = LottiSpace.step6
    /// How far a label may shrink before it is cut off.
    static let shrink: CGFloat = 0.85
}

/// `typography.styles`, in Inter as in the app.
struct LottiType {
    let size: CGFloat
    let weight: Font.Weight
    let tracking: CGFloat
    let relativeTo: Font.TextStyle

    static let heading1 = LottiType(size: 35, weight: .bold, tracking: -0.25, relativeTo: .largeTitle)
    static let heading2 = LottiType(size: 25, weight: .bold, tracking: 0, relativeTo: .title)
    static let subtitle2 = LottiType(size: 14, weight: .semibold, tracking: 0.25, relativeTo: .subheadline)
    static let bodySmall = LottiType(size: 14, weight: .regular, tracking: 0, relativeTo: .subheadline)
    static let caption = LottiType(size: 12, weight: .regular, tracking: 0.25, relativeTo: .caption)
}

extension View {
    func lottiType(_ type: LottiType) -> some View {
        font(.custom("Inter", size: type.size, relativeTo: type.relativeTo).weight(type.weight))
            .tracking(type.tracking)
    }
}
