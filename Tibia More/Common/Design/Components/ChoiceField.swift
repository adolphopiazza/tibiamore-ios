//
//  ChoiceField.swift
//  Tibia More
//

import SwiftUI

/// Shows the chosen option, and opens a sheet with all of them.
struct ChoiceField<Option: Hashable>: View {
    
    let title: LocalizedStringKey
    let options: [Option]
    @Binding var selection: Option
    let name: (Option) -> String
    
    @State private var isChoosing: Bool = false
    
    var body: some View {
        Button {
            isChoosing = true
        } label: {
            OptionCard(title: title, value: name(selection)) {
                Image(systemName: .SFImages.chevronDown)
                    .fontWeight(.semibold)
                    .foregroundStyle(.themeAccent)
                    .accessibilityHidden(true)
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $isChoosing) {
            ThemeSheet(title: title) {
                ThemeList(options, id: \.self) { option in
                    row(for: option)
                }
            }
        }
    }
    
    private func row(for option: Option) -> some View {
        let isSelected = option == selection
        
        return Button {
            selection = option
            isChoosing = false
        } label: {
            ThemeRow {
                Text(verbatim: name(option))
                    .appFont(isSelected ? .bodyBold : .body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                if isSelected {
                    Image(systemName: .SFImages.checkmark)
                        .fontWeight(.semibold)
                        .foregroundStyle(.themeAccent)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
}

private struct ChoiceFieldPreview: View {
    @State private var world: String = "Belobra"
    
    var body: some View {
        FieldRow {
            ChoiceField(title: "World", options: ["Antica", "Belobra", "Secura"], selection: $world) { $0 }
            ChoiceField(title: "Vocation", options: ["Knight"], selection: .constant("Knight")) { $0 }
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    ChoiceFieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ChoiceFieldPreview()
        .preferredColorScheme(.dark)
}
