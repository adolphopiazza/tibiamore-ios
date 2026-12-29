//
//  AppFont.swift
//  Tibia More
//

import CoreText
import SwiftUI

/// The app's text styles. Grenze is for titles, names and big numbers, Alegreya Sans for everything else.
enum AppFont: CaseIterable {
    case number
    case screenTitle
    case cardTitle
    case sectionTitle
    case tileTitle
    case button
    case body
    case bodyBold
    case secondary
    case secondaryBold
    case small
    case smallBold
    
    /// The size at the default Dynamic Type setting.
    var size: CGFloat {
        switch self {
        case .number, .screenTitle:
            return 40
        case .cardTitle:
            return 32
        case .sectionTitle:
            return 24
        case .tileTitle:
            return 22
        case .button:
            return 18
        case .body, .bodyBold:
            return 17
        case .secondary, .secondaryBold:
            return 15
        case .small, .smallBold:
            return 14
        }
    }
    
    /// The system style that this one grows with.
    var textStyle: Font.TextStyle {
        switch self {
        case .number, .screenTitle:
            return .largeTitle
        case .cardTitle:
            return .title
        case .sectionTitle:
            return .title2
        case .tileTitle:
            return .title3
        case .button, .body, .bodyBold:
            return .body
        case .secondary, .secondaryBold:
            return .subheadline
        case .small, .smallBold:
            return .footnote
        }
    }
    
    /// Whether it uses Grenze.
    var isTitle: Bool {
        switch self {
        case .number, .screenTitle, .cardTitle, .sectionTitle, .tileTitle:
            return true
        default:
            return false
        }
    }
    
    /// The font's PostScript name. `isBoldText` is the Bold Text setting, which custom fonts have to follow themselves.
    func name(isBoldText: Bool = false) -> String {
        if isTitle {
            return isBoldText ? "Grenze-Bold" : "Grenze-SemiBold"
        }
        
        switch self {
        case .body, .secondary, .small:
            return isBoldText ? "AlegreyaSans-Bold" : "AlegreyaSans-Medium"
        default:
            return isBoldText ? "AlegreyaSans-ExtraBold" : "AlegreyaSans-Bold"
        }
    }
    
    /// Both fonts use old-style numbers by default, which look uneven in levels and prices, so this asks for lining ones.
    func font(size: CGFloat, isBoldText: Bool = false) -> Font {
        let attributes: [CFString: Any] = [
            kCTFontNameAttribute: name(isBoldText: isBoldText),
            kCTFontFeatureSettingsAttribute: [[
                kCTFontFeatureTypeIdentifierKey: kNumberCaseType,
                kCTFontFeatureSelectorIdentifierKey: kUpperCaseNumbersSelector
            ]]
        ]
        let descriptor = CTFontDescriptorCreateWithAttributes(attributes as CFDictionary)
        
        return Font(CTFontCreateWithFontDescriptor(descriptor, size, nil))
    }
}

private struct AppFontModifier: ViewModifier {
    
    @Environment(\.legibilityWeight) private var legibilityWeight
    @ScaledMetric private var size: CGFloat
    
    private let font: AppFont
    
    init(font: AppFont, size: CGFloat?) {
        self.font = font
        self._size = ScaledMetric(wrappedValue: size ?? font.size, relativeTo: font.textStyle)
    }
    
    @ViewBuilder func body(content: Content) -> some View {
        let content = content.font(font.font(size: size, isBoldText: legibilityWeight == .bold))
        
        // Grenze leaves a lot of space between lines. Before iOS 26 there is no way to reduce it.
        if #available(iOS 26.0, *) {
            content.lineHeight(font.isTitle ? .multiple(factor: 1.1) : nil)
        } else {
            content
        }
    }
    
}

extension View {
    
    /// Sets one of the app's text styles, which grows with Dynamic Type. Pass a `size` only for a special case, such as a very big number.
    func appFont(_ font: AppFont, size: CGFloat? = nil) -> some View {
        modifier(AppFontModifier(font: font, size: size))
    }
    
    /// Makes a name smaller when one of its words doesn't fit, instead of breaking the word in the middle.
    func keepsWordsWhole(in name: String) -> some View {
        self
            .lineLimit(max(name.split(separator: " ").count, 1))
            .minimumScaleFactor(0.6)
    }
    
}

private struct AppFontPreview: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(AppFont.allCases, id: \.self) { font in
                    Text(verbatim: "Kharsek 1,808 ąęłńśż äöüß ãç")
                        .appFont(font)
                }
            }
            .padding()
        }
        .foregroundStyle(.themeText)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    AppFontPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppFontPreview()
        .preferredColorScheme(.dark)
}
