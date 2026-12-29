//
//  ThemeList.swift
//  Tibia More
//

import SwiftUI

/// Rows on one card, with a line between them. They are lazy, because some lists have more than a thousand.
struct ThemeList<Item, ID: Hashable, Row: View>: View {
    
    let items: [Item]
    let id: KeyPath<Item, ID>
    @ViewBuilder let row: (Item) -> Row
    
    init(_ items: [Item], id: KeyPath<Item, ID>, @ViewBuilder row: @escaping (Item) -> Row) {
        self.items = items
        self.id = id
        self.row = row
    }
    
    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(items, id: id) { item in
                VStack(spacing: 0) {
                    if item[keyPath: id] != items.first?[keyPath: id] {
                        Divider()
                            .overlay(.themeLine)
                    }
                    
                    row(item)
                }
            }
        }
        .themeCard(padding: 14)
    }
    
}

/// What a row of a `ThemeList` shows. With `isLink` it has an arrow, for rows inside a `NavigationLink` or a `Button`.
struct ThemeRow<Content: View>: View {
    
    var isLink: Bool = false
    @ViewBuilder let content: Content
    
    var body: some View {
        HStack(spacing: 12) {
            content
            
            if isLink {
                Image(systemName: .SFImages.chevronRight)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.themeAccent)
                    .accessibilityHidden(true)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
        .frame(minHeight: 48)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
    
}

private struct ThemeListPreview: View {
    var body: some View {
        ThemeList(["Antica", "Belobra", "Secura"], id: \.self) { world in
            ThemeRow(isLink: true) {
                Text(verbatim: world)
                    .appFont(.bodyBold)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    ThemeListPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ThemeListPreview()
        .preferredColorScheme(.dark)
}
