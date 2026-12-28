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
        VStack(spacing: 0) {
            banner
            
            VStack(alignment: .leading, spacing: 12) {
                header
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
            VocationShield(vocation: vocation, width: 118)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                Text("Level")
                    .appFont(.body)
                
                Text(verbatim: String(character.character.level ?? 0))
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
        .background(vocation?.color ?? .themeBrown)
        .clipped()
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
