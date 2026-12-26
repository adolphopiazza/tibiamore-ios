//
//  InfoTile.swift
//  Tibia More
//

import SwiftUI

/// One fact on a card, such as a character's world.
struct InfoTile: View {
    
    let title: LocalizedStringKey
    let value: String
    let systemImage: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(.themeAccent)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .appFont(.small)
                    .foregroundStyle(.themeSecondaryText)
                
                Text(value.localized)
                    .appFont(.bodyBold)
                    .foregroundStyle(.themeText)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(.themeTile, in: .rect(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }
    
}

private struct InfoTilePreview: View {
    var body: some View {
        HStack(spacing: 8) {
            InfoTile(title: "World", value: "Gladera", systemImage: .SFImages.globe)
            InfoTile(title: "Account.Status", value: "Premium Account", systemImage: .SFImages.person3)
        }
        .fixedSize(horizontal: false, vertical: true)
        .themeCard()
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    InfoTilePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    InfoTilePreview()
        .preferredColorScheme(.dark)
}
