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
                LazyVStack(spacing: 0) {
                    ForEach(players, id: \.name) { player in
                        VStack(spacing: 0) {
                            if player.name != players.first?.name {
                                Divider()
                                    .overlay(.themeLine)
                            }
                            
                            NavigationLink(value: NavigationRoutes.Characters.details(of: player.name)) {
                                row(for: player)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .themeCard(padding: 14)
            }
        }
    }
    
    private func row(for player: OnlinePlayersModel) -> some View {
        HStack(spacing: 12) {
            VocationShield(vocation: Vocation(name: player.vocation), width: 32)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: player.name)
                    .appFont(.bodyBold)
                
                (Text("Utils.Level \(String(player.level))") + Text(verbatim: " · ") + Text(player.vocation.localized))
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Image(systemName: .SFImages.chevronRight)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.themeAccent)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 56)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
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
