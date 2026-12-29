//
//  SpellsView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 18/02/24.
//

import SwiftUI

struct SpellsView: View {
    
    @State private var viewModel = SpellsViewModel()
    
    var body: some View {
        ThemeScreen(title: "Spells") {
            FieldRow(spacing: 8) {
                ChoiceField(title: "Vocation", options: [nil] + Vocation.allCases, selection: $viewModel.vocation) { vocation in
                    vocation?.name ?? String(localized: "All", bundle: .app)
                }
                
                ChoiceField(title: "Spells.SortBy", options: SpellsViewModel.Order.allCases, selection: $viewModel.order) { order in
                    switch order {
                    case .name:
                        String(localized: "Name", bundle: .app)
                    case .level:
                        String(localized: "Level", bundle: .app)
                    }
                }
            }
            
            ThemeList(viewModel.filteredSpells, id: \.spellId) { spell in
                SpellsRowView(spell: spell)
            }
        }
        .task {
            await viewModel.load()
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        SpellsView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        SpellsView()
    }
    .preferredColorScheme(.dark)
}
