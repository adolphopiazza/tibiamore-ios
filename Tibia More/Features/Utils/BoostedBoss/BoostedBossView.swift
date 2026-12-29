//
//  BoostedBossView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/01/24.
//

import SwiftUI

struct BoostedBossView: View {
    
    @State private var viewModel = BoostedBossViewModel()
    
    var body: some View {
        ThemeScreen(title: "Today.BoostedBoss", isWide: true) {
            TodayCard(state: viewModel.bosses, retry: viewModel.load) { bosses in
                VStack(spacing: 20) {
                    MonsterWindow(name: bosses.boosted.name,
                                  imageUrl: bosses.boosted.imageUrl,
                                  silhouette: .boostedBoss,
                                  color: .themeRed)
                    
                    ThemeSection("Boostable Bosses") {
                        MonsterGrid(monsters: bosses.boostableBossList, name: \.name) { boss in
                            MonsterTile(name: boss.name, imageUrl: boss.imageUrl, silhouette: .utilsBoss)
                        }
                    }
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
        BoostedBossView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        BoostedBossView()
    }
    .preferredColorScheme(.dark)
}
