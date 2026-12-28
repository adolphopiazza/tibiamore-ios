//
//  WorldPlayersView.swift
//  Tibia More
//

import SwiftUI

/// Who is online. There can be more than a thousand players, so the rows are lazy.
struct WorldPlayersView: View {
    
    let players: [OnlinePlayersModel]
    
    var body: some View {
        if !players.isEmpty {
            ThemeSection("Online.Players") {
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
    
    @ViewBuilder
    private func row(for player: OnlinePlayersModel) -> some View {
        VocationShield(vocation: Vocation(name: player.vocation), width: 32)
            .accessibilityHidden(true)
        
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: player.name)
                .appFont(.bodyBold)
            
            (Text("Utils.Level \(String(player.level))") + Text(verbatim: " · ") + Text(player.vocation.localized))
                .appFont(.secondary)
                .foregroundStyle(.themeSecondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    NavigationStack {
        WorldPlayersView(players: SpecificWorldInfoModel.preview.onlinePlayers ?? [])
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        WorldPlayersView(players: SpecificWorldInfoModel.preview.onlinePlayers ?? [])
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
    .preferredColorScheme(.dark)
}
#endif
