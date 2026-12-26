//
//  ThemeCard.swift
//  Tibia More
//

import SwiftUI

extension View {
    
    /// Puts the view on a card as wide as its container.
    func themeCard(padding: CGFloat = 16) -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background(.themeCard, in: .rect(cornerRadius: 20))
    }
    
}

/// The title above a group of cards.
struct SectionTitle: View {
    
    let title: LocalizedStringKey
    
    init(_ title: LocalizedStringKey) {
        self.title = title
    }
    
    var body: some View {
        Text(title)
            .appFont(.sectionTitle)
            .foregroundStyle(.themeText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
    
}

private struct ThemeCardPreview: View {
    var body: some View {
        VStack {
            SectionTitle("News.Latest")
                .padding(.horizontal, 4)
            
            Text("News.Ticker")
                .appFont(.body)
                .foregroundStyle(.themeText)
                .themeCard()
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    ThemeCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ThemeCardPreview()
        .preferredColorScheme(.dark)
}
