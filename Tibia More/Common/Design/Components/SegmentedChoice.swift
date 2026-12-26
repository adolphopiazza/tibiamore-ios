//
//  SegmentedChoice.swift
//  Tibia More
//

import SwiftUI

/// Picks one of a few options. They stack when their names don't fit side by side.
struct SegmentedChoice<Option: Hashable>: View {
    
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> LocalizedStringKey
    
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                buttons
            }
            
            VStack(spacing: 0) {
                buttons
            }
        }
        .padding(3)
        .background(.themeField, in: .rect(cornerRadius: 23))
        .accessibilityElement(children: .contain)
    }
    
    private var buttons: some View {
        ForEach(options, id: \.self) { option in
            let isSelected = option == selection
            
            Button {
                selection = option
            } label: {
                Text(title(option))
                    .appFont(isSelected ? .secondaryBold : .secondary)
                    .foregroundStyle(isSelected ? .themeText : .themeSecondaryText)
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.themeSelected)
                                .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                        }
                    }
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }
    
}

private struct SegmentedChoicePreview: View {
    @State private var vocation: Vocation = .knight
    
    var body: some View {
        SegmentedChoice(options: [.knight, .paladin, .druid], selection: $vocation) { $0.name.localized }
            .padding()
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    SegmentedChoicePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    SegmentedChoicePreview()
        .preferredColorScheme(.dark)
}
