//
//  MissingCharacterView.swift
//  Tibia More
//

import SwiftUI

/// For a character that the API doesn't know. A saved one can be removed.
struct MissingCharacterView: View {
    
    let name: String
    let remove: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 12) {
            Text(verbatim: name)
                .appFont(.cardTitle)
                .accessibilityAddTraits(.isHeader)
            
            Text("Characters.Missing")
                .appFont(.body)
                .foregroundStyle(.themeSecondaryText)
            
            if let remove {
                Button("Character.Remove", role: .destructive, action: remove)
                    .buttonStyle(ThemePrimaryButtonStyle())
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .themeCard()
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    MissingCharacterView(name: "Bubble") {}
        .padding()
        .foregroundStyle(.themeText)
        .background(.themeBackground)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    MissingCharacterView(name: "Bubble") {}
        .padding()
        .foregroundStyle(.themeText)
        .background(.themeBackground)
        .preferredColorScheme(.dark)
}
#endif
