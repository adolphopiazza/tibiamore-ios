//
//  CharacterCardView.swift
//  Tibia More
//

import SwiftUI

/// A character's shield and level over a landscape in the colour of its vocation, with its name below.
struct CharacterCardView<Content: View>: View {
    
    let character: CharacterModel
    @ViewBuilder let content: Content
    
    private var vocation: Vocation? {
        return character.character.vocation.flatMap { Vocation(name: $0) }
    }
    
    var body: some View {
        BannerCard(color: vocation?.color ?? .themeBrown,
                   title: "Level",
                   number: String(character.character.level ?? 0)) {
            VocationShield(vocation: vocation, width: 118)
        } content: {
            header
            content
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: character.character.name ?? "")
                .appFont(.cardTitle)
                .accessibilityAddTraits(.isHeader)
            
            ViewThatFits(in: .horizontal) {
                HStack {
                    vocationName
                    Spacer()
                    status
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    vocationName
                    status
                }
            }
        }
    }
    
    private var vocationName: some View {
        Text((character.character.vocation ?? "Vocation.NoFound").localized)
            .appFont(.body)
            .foregroundStyle(.themeSecondaryText)
    }
    
    @ViewBuilder private var status: some View {
        if let isOnline = character.isOnline {
            OnlineStatusLabel(isOnline: isOnline)
        }
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    CharacterCardView(character: .preview) {}
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CharacterCardView(character: .preview) {}
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.dark)
}
#endif
