//
//  CreaturesView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 14/01/24.
//

import SwiftUI

struct CreaturesView: View {
    
    @State private var viewModel = CreaturesViewModel()
    @State private var searchText: String = ""
    
    var body: some View {
        ThemeScreen(title: "Creatures", isWide: true) {
            TodayCard(state: viewModel.creatures, retry: viewModel.load) { creatures in
                SearchField(title: "Creatures.Search", text: $searchText)
                list(of: creatures.matching(searchText, in: \.name))
            }
        }
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load(isRefreshing: true)
        }
    }
    
    @ViewBuilder
    private func list(of creatures: [CreaturesDetailsModel]) -> some View {
        if creatures.isEmpty {
            NoResultsView()
        } else {
            MonsterGrid(monsters: creatures, name: \.name) { creature in
                NavigationLink(value: NavigationRoutes.Utils.Creatures.details(of: creature.race)) {
                    MonsterTile(name: creature.name, imageUrl: creature.imageUrl, silhouette: .utilsCreature)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        CreaturesView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        CreaturesView()
    }
    .preferredColorScheme(.dark)
}
