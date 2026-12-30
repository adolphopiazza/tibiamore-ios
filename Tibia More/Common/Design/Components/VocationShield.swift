//
//  VocationShield.swift
//  Tibia More
//

import SwiftUI

/// VoiceOver reads the vocation's name. Hide the shield from it when the name is also written beside it.
/// `isSelected` only changes the border, so a picker must also make the selected name bold.
struct VocationShield: View {
    
    /// `nil` is a character that has no vocation yet.
    let vocation: Vocation?
    var width: CGFloat = 54
    var isSelected: Bool = false
    
    var body: some View {
        ThemeShield(color: vocation?.color ?? .themeBrown, icon: icon, width: width, isSelected: isSelected)
            .accessibilityElement()
            .accessibilityLabel(vocation.map { Text(verbatim: $0.name) } ?? Text("None"))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    private var icon: Image {
        guard let vocation else { return Image(systemName: .SFImages.person) }
        return Image(vocation.image)
    }
    
}

private struct VocationShieldPreview: View {
    var body: some View {
        VStack(spacing: 24) {
            HStack {
                ForEach(Vocation.allCases, id: \.self) { vocation in
                    VocationShield(vocation: vocation)
                }
            }
            
            HStack(spacing: 24) {
                VocationShield(vocation: .knight, width: 118)
                VocationShield(vocation: .monk, isSelected: true)
                VocationShield(vocation: nil)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    VocationShieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    VocationShieldPreview()
        .preferredColorScheme(.dark)
}
