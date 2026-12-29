//
//  CreaturesDetailView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 15/01/24.
//

import SwiftUI

/// A creature, or today's boosted one.
struct CreaturesDetailView: View {
    
    @Binding var navigationPath: NavigationPath
    private let isBoosted: Bool
    @State private var viewModel: CreaturesDetailViewModel
    
    /// Without a race, it shows today's boosted creature.
    init(race: String? = nil, navigationPath: Binding<NavigationPath>) {
        self._navigationPath = navigationPath
        self.isBoosted = race == nil
        self._viewModel = State(initialValue: CreaturesDetailViewModel(race: race))
    }
    
    var body: some View {
        ThemeScreen(title: isBoosted ? "Today.BoostedCreature" : "Creature") {
            TodayCard(state: viewModel.creature, retry: viewModel.load) { creature in
                VStack(spacing: 20) {
                    MonsterWindow(name: creature.name,
                                  imageUrl: creature.imageUrl,
                                  silhouette: .boostedCreature,
                                  color: .themeGreen)
                    
                    CreaturesDetailAboutView(creature: creature)
                }
            }
        }
        .environment(\.openURL, OpenURLAction { url in
            navigationPath.append(NavigationRoutes.Utils.Creatures(url: url))
            return .handled
        })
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
        CreaturesDetailView(race: "rotworm", navigationPath: .constant(NavigationPath()))
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        CreaturesDetailView(race: "rotworm", navigationPath: .constant(NavigationPath()))
    }
    .preferredColorScheme(.dark)
}
