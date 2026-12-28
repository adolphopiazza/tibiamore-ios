//
//  SearchField.swift
//  Tibia More
//

import SwiftUI

/// Filters what is already on the screen while the player types.
struct SearchField: View {
    
    let title: LocalizedStringKey
    @Binding var text: String
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: .SFImages.magnifyingglass)
                .foregroundStyle(.themeSecondaryText)
                .accessibilityHidden(true)
            
            TextField(title, text: $text, prompt: Text(title).foregroundStyle(.themeSecondaryText))
                .appFont(.button)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($isFocused)
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Label("App.ClearSearch", systemImage: .SFImages.xCircleFill)
                        .labelStyle(.iconOnly)
                        .foregroundStyle(.themeSecondaryText)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .padding(.trailing, -12)
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(.themeField, in: .capsule)
        .contentShape(.capsule)
        .onTapGesture {
            isFocused = true // The text field itself is only as tall as its text
        }
    }
    
}

/// When a search or a filter leaves nothing to show.
struct NoResultsView: View {
    
    var title: LocalizedStringKey = "Wiki.NoResults"
    var systemImage: String = .SFImages.magnifyingglass
    
    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
                .appFont(.sectionTitle)
        }
    }
    
}

private struct SearchFieldPreview: View {
    var body: some View {
        VStack {
            SearchField(title: "Worlds.Search", text: .constant(""))
            SearchField(title: "Worlds.Search", text: .constant("Antica"))
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    SearchFieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    SearchFieldPreview()
        .preferredColorScheme(.dark)
}
