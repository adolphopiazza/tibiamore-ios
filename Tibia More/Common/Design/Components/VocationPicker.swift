//
//  VocationPicker.swift
//  Tibia More
//

import SwiftUI

struct VocationPicker: View {
    
    @Binding var selection: Vocation
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private var columns: [GridItem] {
        Array(repeating: GridItem(spacing: 2), count: dynamicTypeSize.isAccessibilitySize ? 2 : Vocation.allCases.count)
    }
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(Vocation.allCases, id: \.self) { vocation in
                let isSelected = vocation == selection
                
                Button {
                    selection = vocation
                } label: {
                    VStack(spacing: 3) {
                        VocationShield(vocation: vocation, width: 42, isSelected: isSelected)
                            .accessibilityHidden(true)
                        
                        Text(verbatim: vocation.name)
                            .appFont(isSelected ? .smallBold : .small)
                            .foregroundStyle(isSelected ? .themeText : .themeSecondaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.vertical, 7)
                    .frame(maxWidth: .infinity)
                    .background(isSelected ? .themeCard : .clear, in: .rect(cornerRadius: 16))
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Vocation")
    }
    
}

private struct VocationPickerPreview: View {
    @State private var vocation: Vocation = .knight
    
    var body: some View {
        VocationPicker(selection: $vocation)
            .padding()
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    VocationPickerPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    VocationPickerPreview()
        .preferredColorScheme(.dark)
}
