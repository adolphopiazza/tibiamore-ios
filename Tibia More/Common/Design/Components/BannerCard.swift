//
//  BannerCard.swift
//  Tibia More
//

import SwiftUI

/// A shield and a big number over a landscape, with the rest of the card below.
struct BannerCard<Shield: View, Content: View>: View {
    
    let color: Color
    let title: LocalizedStringKey
    let number: String
    @ViewBuilder let shield: Shield
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(spacing: 0) {
            banner
            
            VStack(alignment: .leading, spacing: 12) {
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
        .background(.themeCard)
        .clipShape(.rect(cornerRadius: 24))
    }
    
    private var banner: some View {
        HStack(spacing: 24) {
            shield
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .appFont(.body)
                
                Text(verbatim: number)
                    .appFont(.number, size: 66)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1) // The number is already very big
            .foregroundStyle(.themeCream)
            .padding(.bottom, 24)
            .accessibilityElement(children: .combine)
            
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(alignment: .bottom) {
            Image(.characterBanner)
                .resizable()
                .scaledToFill()
                .accessibilityHidden(true)
        }
        .background(color)
        .clipped()
    }
    
}

private struct BannerCardPreview: View {
    var body: some View {
        BannerCard(color: .themeRed, title: "Level", number: "684") {
            VocationShield(vocation: .knight, width: 118)
        } content: {
            Text(verbatim: "Sir Balthazar Nightwhisper")
                .appFont(.cardTitle)
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    BannerCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    BannerCardPreview()
        .preferredColorScheme(.dark)
}
