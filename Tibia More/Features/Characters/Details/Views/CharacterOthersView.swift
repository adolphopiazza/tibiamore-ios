//
//  CharacterOthersView.swift
//  Tibia More
//

import SwiftUI

/// The characters on the same account. All but the one on the screen open their own.
struct CharacterOthersView: View {
    
    let characters: [OtherCharactersModel]
    let currentName: String?
    
    var body: some View {
        if !characters.isEmpty {
            CharacterSection("Character.Section.Others") {
                VStack(spacing: 0) {
                    ForEach(Array(characters.enumerated()), id: \.offset) { index, character in
                        if index > 0 {
                            Divider()
                                .overlay(.themeLine)
                        }
                        
                        if let name = character.name, name != currentName {
                            NavigationLink(value: NavigationRoutes.Characters.details(of: name)) {
                                row(for: character, opens: true)
                            }
                            .buttonStyle(.plain)
                        } else {
                            row(for: character, opens: false)
                        }
                    }
                }
                .themeCard(padding: 14)
            }
        }
    }
    
    private func row(for character: OtherCharactersModel, opens: Bool) -> some View {
        HStack(spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    name(of: character)
                    Spacer()
                    status(of: character)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    name(of: character)
                    status(of: character)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Image(systemName: .SFImages.chevronRight)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.themeAccent)
                .opacity(opens ? 1 : 0)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 56)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
    
    private func name(of character: OtherCharactersModel) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: character.name ?? "")
                .appFont(.bodyBold)
            
            Group {
                if character.main == true {
                    Text("Character.Main \(character.world ?? "")")
                } else {
                    Text(verbatim: character.world ?? "")
                }
            }
            .appFont(.secondary)
            .foregroundStyle(.themeSecondaryText)
        }
    }
    
    @ViewBuilder
    private func status(of character: OtherCharactersModel) -> some View {
        if let status = character.status, !status.isEmpty {
            OnlineStatusLabel(isOnline: status == "online")
        }
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    NavigationStack {
        CharacterOthersView(characters: CharacterModel.preview.otherCharacters ?? [], currentName: "Sir Balthazar Nightwhisper")
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        CharacterOthersView(characters: CharacterModel.preview.otherCharacters ?? [], currentName: "Sir Balthazar Nightwhisper")
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
    .preferredColorScheme(.dark)
}
#endif
