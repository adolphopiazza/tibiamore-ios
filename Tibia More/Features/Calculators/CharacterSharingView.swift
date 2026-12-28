//
//  CharacterSharingView.swift
//  Tibia More
//

import SwiftUI

/// The levels that can share experience with the player's own character.
struct CharacterSharingView: View {
    
    let character: CalculatorsViewModel.Character
    
    private var range: ClosedRange<Int> {
        return Experience.sharingRange(forLevel: character.level)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            VocationShield(vocation: character.vocation, width: 42)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                Text("Calculators.CanShare \(character.name)")
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
                
                Text("Experience.Levels \(range.lowerBound.formattedNumber) \(range.upperBound.formattedNumber)")
                    .appFont(.sectionTitle)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Image(systemName: .SFImages.chevronRight)
                .fontWeight(.semibold)
                .foregroundStyle(.themeAccent)
                .accessibilityHidden(true)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
    
}

/// Changes the character whose level and vocation the calculators use.
struct CharacterMenu: View {
    
    let names: [String]
    let selectedName: String?
    let select: (String) -> Void
    
    var body: some View {
        Menu {
            Picker("Calculators.ChangeCharacter", selection: Binding(get: { selectedName ?? "" }, set: select)) {
                ForEach(names, id: \.self) { name in
                    Text(verbatim: name)
                }
            }
        } label: {
            HStack {
                Text("Calculators.ChangeCharacter")
                    .appFont(.bodyBold)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Image(systemName: .SFImages.chevronDown)
                    .fontWeight(.semibold)
            }
            .foregroundStyle(.themeAccent)
            .frame(minHeight: 32)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Calculators.ChangeCharacter")
        .accessibilityValue(Text(verbatim: selectedName ?? ""))
    }
    
}

private struct CharacterSharingPreview: View {
    var body: some View {
        VStack(spacing: 12) {
            CharacterSharingView(character: CalculatorsViewModel.Character(name: "Kharsek", level: 1_808, vocation: .knight))
            Divider()
            CharacterMenu(names: ["Kharsek", "Mira Dawnleaf"], selectedName: "Kharsek") { _ in }
        }
        .themeCard(padding: 14)
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    CharacterSharingPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CharacterSharingPreview()
        .preferredColorScheme(.dark)
}
