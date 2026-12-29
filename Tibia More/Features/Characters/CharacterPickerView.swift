//
//  CharacterPickerView.swift
//  Tibia More
//

import SwiftUI

/// The saved characters as shields, and one more to add a character. When they don't fit in one row, it scrolls,
/// so the selected character's card stays on the screen.
struct CharacterPickerView: View {
    
    let characters: [CharacterEntry]
    let selectedName: String?
    let select: (String) -> Void
    let add: () -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        if characters.count > 3 && !dynamicTypeSize.isAccessibilitySize {
            row
        } else {
            LazyVGrid(columns: columns, spacing: 4) {
                cells
            }
        }
    }
    
    private var columns: [GridItem] {
        Array(repeating: GridItem(spacing: 4, alignment: .top), count: dynamicTypeSize.isAccessibilitySize ? 2 : 4)
    }
    
    private var row: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: 4) {
                    cells
                        .containerRelativeFrame(.horizontal, count: 9, span: 2, spacing: 4) // Half a shield shows that there are more
                }
                .padding(.horizontal, 16)
            }
            .scrollIndicators(.hidden)
            .padding(.horizontal, -16) // To the edges of the screen
            .onChange(of: selectedName, initial: true) {
                if let selectedName {
                    proxy.scrollTo(selectedName)
                }
            }
        }
    }
    
    @ViewBuilder private var cells: some View {
        ForEach(characters) { character in
            let isSelected = character.name == selectedName
            
            Button {
                select(character.name)
            } label: {
                CharacterShieldView(character: character, isSelected: isSelected) {
                    status(of: character)
                }
                .padding(.vertical, 9)
                .padding(.horizontal, 2)
                .background(isSelected ? .themeCard : .clear, in: .rect(cornerRadius: 18))
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
        
        Button(action: add) {
            addShield
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func status(of character: CharacterEntry) -> some View {
        switch character.state {
        case .loading:
            ProgressView()
        case .loaded(let model):
            if let isOnline = model.isOnline {
                OnlineStatusLabel(isOnline: isOnline)
            }
        case .failed where character.isMissing:
            Text("Today.CharacterNotFound")
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
        case .failed:
            Image(systemName: .SFImages.exclamationmarkTriangle)
                .foregroundStyle(.themeSecondaryText)
                .accessibilityLabel("Today.LoadError")
        }
    }
    
    private var addShield: some View {
        VStack(spacing: 4) {
            ShieldShape()
                .stroke(.themeSecondaryText, style: StrokeStyle(lineWidth: 1.6, dash: [4, 3.5]))
                .frame(width: 54, height: 54 * ShieldShape.ratio)
                .overlay {
                    Image(systemName: .SFImages.plus)
                        .font(.system(size: 20, weight: .medium)) // As big as the shield, which doesn't grow
                        .foregroundStyle(.themeAccent)
                }
                .accessibilityHidden(true)
            
            Text("Characters.Add")
                .appFont(.secondaryBold)
        }
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
    }
    
}

#if DEBUG
private struct CharacterPickerPreview: View {
    @State private var selectedName: String? = "Kharsek"
    
    var body: some View {
        VStack(spacing: 24) {
            CharacterPickerView(characters: [
                CharacterEntry(name: "Kharsek"),
                .preview,
                CharacterEntry(name: "Bubble", state: .failed, isMissing: true)
            ], selectedName: selectedName, select: { selectedName = $0 }, add: {})
            
            CharacterPickerView(characters: (1...12).map { CharacterEntry(name: "Knight \($0)", state: .failed) },
                                selectedName: selectedName, select: { selectedName = $0 }, add: {})
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    CharacterPickerPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CharacterPickerPreview()
        .preferredColorScheme(.dark)
}
#endif
