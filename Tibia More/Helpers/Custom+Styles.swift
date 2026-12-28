//
//  Custom+Styles.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 17/12/23.
//

import SwiftUI

// MARK: - Button styles
struct ThemePrimaryButtonStyle: ButtonStyle {
    
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .appFont(.button)
            .foregroundStyle(.themeCream)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(.themeRed, in: .rect(cornerRadius: 23))
            .opacity(!isEnabled ? 0.5 : configuration.isPressed ? 0.8 : 1)
    }
    
}

/// For the button beside a primary one.
struct ThemeSecondaryButtonStyle: ButtonStyle {
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .appFont(.button)
            .foregroundStyle(.themeText)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(.themeTile, in: .rect(cornerRadius: 23))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
    
}

#Preview {
    VStack {
        Button("App.Done", action: {})
            .buttonStyle(ThemePrimaryButtonStyle())
        
        Button("App.Cancel", action: {})
            .buttonStyle(ThemeSecondaryButtonStyle())
    }
    .padding()
}
