//
//  HighscoresView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import SwiftUI

struct HighscoresView: View {
    
    @State private var viewModel = HighscoresViewModel()
    
    var body: some View {
        ThemeScreen(title: "Highscores") {
            filters
            
            TodayCard(state: viewModel.players, retry: viewModel.load) { players in
                if players.isEmpty {
                    NoResultsView()
                } else {
                    ThemeList(players, id: \.name) { player in
                        NavigationLink(value: NavigationRoutes.Characters.details(of: player.name)) {
                            ThemeRow(isLink: true) {
                                row(for: player)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .task(id: viewModel.filter) {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load(isRefreshing: true)
        }
    }
    
    private var filters: some View {
        FieldRow(spacing: 8) {
            ChoiceField(title: "World", options: viewModel.worlds, selection: $viewModel.filter.world) { world in
                world == HighscoresViewModel.allWorlds ? String(localized: "All", bundle: .app) : world
            }
            
            ChoiceField(title: "Category", options: HighscoresCategories.allCases, selection: $viewModel.filter.category) { $0.title }
            
            // Vocation filter is now restricted by TibiaData on the Production API,
            // on the DevAPI is works, but this environtment has restrictions
            // (1 request per second, 100 per hour)
            /*
            ChoiceField(title: "Vocation", options: HighscoresVocations.allCases, selection: $viewModel.filter.vocation) { $0.title }
             */
        }
    }
    
    @ViewBuilder
    private func row(for player: HighscoresPlayersModel) -> some View {
        VStack(spacing: 2) {
            Text(verbatim: String(player.rank))
                .appFont(.tileTitle)
                .foregroundStyle(.themeGoldText)
            
            VocationShield(vocation: Vocation(name: player.vocation), width: 32)
                .accessibilityHidden(true)
        }
        .frame(minWidth: 40)
        
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: player.name)
                .appFont(.bodyBold)
            
            (Text("Utils.Level \(String(player.level))") + Text(verbatim: " · ") + Text(player.vocation.localized) + Text(verbatim: " · \(player.world)"))
                .appFont(.secondary)
                .foregroundStyle(.themeSecondaryText)
            
            let score = "\(viewModel.filter.category.title): \(player.value.grouped)"
            Text(verbatim: score)
                .appFont(.secondaryBold)
                .keepsWordsWhole(in: score) // Some scores have 12 digits
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        HighscoresView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        HighscoresView()
    }
    .preferredColorScheme(.dark)
}
