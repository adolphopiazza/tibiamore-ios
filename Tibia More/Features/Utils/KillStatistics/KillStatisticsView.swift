//
//  KillStatisticsView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import SwiftUI

struct KillStatisticsView: View {
    
    @State private var viewModel = KillStatisticsViewModel()
    @State private var searchText: String = ""
    
    var body: some View {
        ThemeScreen(title: "Kill Statistics") {
            ChoiceField(title: "World", options: viewModel.worlds, selection: $viewModel.selectedWorld) { $0 }
            
            TodayCard(state: viewModel.statistics, retry: viewModel.load) { statistics in
                VStack(spacing: 20) {
                    // Hidden while searching, so the keyboard doesn't cover the results
                    if searchText.isEmpty {
                        KillStatisticsTotalsView(totals: statistics.total)
                    }
                    
                    ThemeSection("Creatures") {
                        SearchField(title: "Creatures.Search", text: $searchText)
                        list(of: (statistics.entries ?? []).matching(searchText, in: \.name))
                    }
                }
            }
        }
        .task(id: viewModel.selectedWorld) {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load(isRefreshing: true)
        }
    }
    
    @ViewBuilder
    private func list(of entries: [KillStatisticsDataModel]) -> some View {
        if entries.isEmpty {
            NoResultsView()
        } else {
            ThemeList(entries, id: \.name) { entry in
                ThemeRow {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: entry.name)
                            .appFont(.bodyBold)
                        
                        Group {
                            Text("Statistics.Day \(entry.lastDayKilled.formatted()) \(entry.lastDayPlayersKilled.formatted())")
                            Text("Statistics.Week \(entry.lastWeekKilled.formatted()) \(entry.lastWeekPlayersKilled.formatted())")
                        }
                        .appFont(.secondary)
                        .foregroundStyle(.themeSecondaryText)
                    }
                }
            }
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        KillStatisticsView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        KillStatisticsView()
    }
    .preferredColorScheme(.dark)
}
