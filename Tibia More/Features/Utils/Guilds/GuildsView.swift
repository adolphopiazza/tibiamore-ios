//
//  GuildsView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 21/01/24.
//

import SwiftUI

struct GuildsView: View {
    
    @State private var viewModel = GuildsViewModel()
    
    var body: some View {
        ThemeScreen(title: "Guilds") {
            ChoiceField(title: "World", options: viewModel.worlds, selection: $viewModel.selectedWorld) { $0 }
            
            TodayCard(state: viewModel.guilds, retry: viewModel.load) { guilds in
                if guilds.isEmpty {
                    NoResultsView(title: "Guilds.Empty", systemImage: .SFImages.flag)
                } else {
                    ThemeSection("Active.Guilds") {
                        ThemeList(guilds, id: \.name) { guild in
                            NavigationLink(value: NavigationRoutes.Utils.Guilds.details(of: guild.name)) {
                                ThemeRow(isLink: true) {
                                    row(for: guild)
                                }
                            }
                            .buttonStyle(.plain)
                        }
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
    private func row(for guild: ActiveGuildsModel) -> some View {
        RemotePicture(url: guild.logoUrl, placeholder: .guilddefault)
            .frame(width: 50, height: 50)
        
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: guild.name)
                .appFont(.bodyBold)
            
            if !guild.description.isEmpty {
                // The whole text is in the guild's screen
                Text(verbatim: guild.description.split(whereSeparator: \.isNewline).joined(separator: " "))
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        GuildsView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        GuildsView()
    }
    .preferredColorScheme(.dark)
}
