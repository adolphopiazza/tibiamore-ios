//
//  InfoTile.swift
//  Tibia More
//

import SwiftUI

/// One fact on a card, such as a character's world.
struct InfoTile: View {
    
    let title: LocalizedStringKey
    let value: Text
    let detail: Text?
    let systemImage: String
    
    @ScaledMetric(relativeTo: .body) private var iconWidth: CGFloat = 24
    
    init(title: LocalizedStringKey, value: Text, detail: Text? = nil, systemImage: String) {
        self.title = title
        self.value = value
        self.detail = detail
        self.systemImage = systemImage
    }
    
    /// Answers yes or no.
    init(title: LocalizedStringKey, isTrue: Bool) {
        self.init(title: title,
                  value: Text(isTrue ? "App.Yes" : "App.No"),
                  systemImage: isTrue ? .SFImages.checkmarkCircle : .SFImages.xmarkCircle)
    }
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(.themeAccent)
                .frame(width: iconWidth)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .appFont(.small)
                    .foregroundStyle(.themeSecondaryText)
                
                value
                    .appFont(.bodyBold)
                    .foregroundStyle(.themeText)
                
                if let detail {
                    detail
                        .appFont(.secondary)
                        .foregroundStyle(.themeSecondaryText)
                }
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
            InfoTile(title: "World", value: Text(verbatim: "Gladera"), systemImage: .SFImages.globe)
            InfoTile(title: "Account.Status", value: Text("Premium Account"), detail: Text(verbatim: "11 Jun 2004"), systemImage: .SFImages.person3)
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
