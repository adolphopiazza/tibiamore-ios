//
//  CharacterShieldView.swift
//  Tibia More
//

import SwiftUI

/// A character as a shield with its name, and its status below. Used where there are several side by side.
struct CharacterShieldView<Status: View>: View {
    
    let character: CharacterEntry
    var isSelected: Bool = false
    @ViewBuilder let status: Status
    
    var body: some View {
        VStack(spacing: 4) {
            VocationShield(vocation: character.vocation, isSelected: isSelected)
                .accessibilityHidden(true)
            
            Text(verbatim: character.currentName)
                .appFont(.secondaryBold)
                .keepsWordsWhole(in: character.currentName)
                .fixedSize(horizontal: false, vertical: true) // Otherwise a row that scrolls cuts long names
            
            status
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    HStack(alignment: .top) {
        CharacterShieldView(character: .preview, isSelected: true) {
            OnlineStatusLabel(isOnline: true)
        }
        
        CharacterShieldView(character: CharacterEntry(name: "Bubble")) {
            ProgressView()
        }
    }
    .padding()
    .background(.themeBackground)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    HStack(alignment: .top) {
        CharacterShieldView(character: .preview, isSelected: true) {
            OnlineStatusLabel(isOnline: true)
        }
        
        CharacterShieldView(character: CharacterEntry(name: "Bubble")) {
            ProgressView()
        }
    }
    .padding()
    .background(.themeBackground)
    .preferredColorScheme(.dark)
}
#endif
