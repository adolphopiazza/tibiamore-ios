//
//  WorldsDetailsView.swift
//  Tibia More
//

import SwiftUI

struct WorldsDetailsView: View {
    
    @State private var viewModel: WorldsDetailsViewModel
    
    init(world: String) {
        self._viewModel = State(initialValue: WorldsDetailsViewModel(name: world))
    }
    
    var body: some View {
        ThemeScreen(title: "World") {
            TodayCard(state: viewModel.world, retry: viewModel.load) { world in
                VStack(spacing: 20) {
                    WorldCardView(world: world)
                    WorldInformationView(world: world)
                    WorldPlayersView(players: world.onlinePlayers ?? [])
                }
            }
        }
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load(isRefreshing: true)
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        WorldsDetailsView(world: "Antica")
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        WorldsDetailsView(world: "Antica")
    }
    .preferredColorScheme(.dark)
}
