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
        .themeCard(padding: 14)
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
}

private struct CharacterSharingPreview: View {
    var body: some View {
        CharacterSharingView(character: CalculatorsViewModel.Character(name: "Kharsek", level: 1_808, vocation: .knight))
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
