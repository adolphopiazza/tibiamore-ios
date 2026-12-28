//
//  TodayCharactersView.swift
//  Tibia More
//

import SwiftUI

/// The player's first saved characters, and who is online.
struct TodayCharactersView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let characters: [CharacterEntry]
    let showAll: () -> Void
    let search: () -> Void
    let retry: (String) async -> Void
    
    private var columns: [GridItem] {
        Array(repeating: GridItem(spacing: 4, alignment: .top), count: dynamicTypeSize.isAccessibilitySize ? 1 : 3)
    }
    
    var body: some View {
        VStack(spacing: 9) {
            HStack {
                SectionTitle("Today.YourCharacters")
                
                if !characters.isEmpty {
                    Button("Characters.All", systemImage: .SFImages.chevronRight, action: showAll)
                        .labelStyle(.iconOnly)
                        .fontWeight(.semibold)
                        .foregroundStyle(.themeAccent)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                        .padding(.vertical, -8)
                        .padding(.trailing, -12)
                }
            }
            .padding(.horizontal, 4)
            
            if characters.isEmpty {
                empty
            } else {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(characters) { character in
                        cell(for: character)
                    }
                }
                .themeCard(padding: 12)
            }
        }
    }
    
    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today.NoCharacters")
                .appFont(.body)
            
            Button("Character.Search", action: search)
                .buttonStyle(ThemePrimaryButtonStyle())
        }
        .themeCard()
    }
    
    @ViewBuilder
    private func cell(for character: CharacterEntry) -> some View {
        switch character.state {
        case .loaded(let model):
            NavigationLink(value: NavigationRoutes.Characters.details(of: character.name)) {
                CharacterShieldView(character: character) {
                    if let isOnline = model.isOnline {
                        OnlineStatusLabel(isOnline: isOnline)
                    }
                }
            }
            .buttonStyle(.plain)
        case .failed where !character.isMissing:
            Button {
                Task { await retry(character.name) }
            } label: {
                CharacterShieldView(character: character) {
                    Text("App.TryAgain")
                        .appFont(.secondaryBold)
                        .foregroundStyle(.themeAccent)
                }
            }
            .buttonStyle(.plain)
        case .loading, .failed:
            NavigationLink(value: NavigationRoutes.Characters.details(of: character.name)) {
                CharacterShieldView(character: character) {
                    if character.isMissing {
                        Text("Today.CharacterNotFound")
                            .appFont(.small)
                            .foregroundStyle(.themeSecondaryText)
                    } else {
                        ProgressView()
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }
    
}

private struct TodayCharactersPreview: View {
    var body: some View {
        VStack(spacing: 24) {
            TodayCharactersView(characters: [
                .init(name: "Kharsek"),
                .init(name: "Sir Balthazar Nightwhisper", state: .failed),
                .init(name: "Bubble", state: .failed, isMissing: true)
            ], showAll: {}, search: {}, retry: { _ in })
            
            TodayCharactersView(characters: [], showAll: {}, search: {}, retry: { _ in })
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    TodayCharactersPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    TodayCharactersPreview()
        .preferredColorScheme(.dark)
}
