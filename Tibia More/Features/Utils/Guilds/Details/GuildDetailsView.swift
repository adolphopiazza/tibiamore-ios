//
//  GuildDetailsView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 21/01/24.
//

import SwiftUI

struct GuildDetailsView: View {
    
    @State private var viewModel: GuildDetailsViewModel
    
    init(name: String) {
        self._viewModel = State(initialValue: GuildDetailsViewModel(name: name))
    }
    
    var body: some View {
        ThemeScreen(title: "Guild") {
            TodayCard(state: viewModel.guild, retry: viewModel.load) { guild in
                VStack(spacing: 20) {
                    header(for: guild)
                    GuildInformationView(guild: guild)
                    guildhalls(guild.guildhalls ?? [])
                    invites(guild.invites ?? [])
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
    
    private func header(for guild: SpecificGuildInfoModel) -> some View {
        VStack(spacing: 12) {
            RemotePicture(url: guild.logoUrl, placeholder: .guilddefault)
                .frame(width: 96, height: 96)
            
            VStack(spacing: 0) {
                Text(verbatim: guild.name)
                    .appFont(.cardTitle)
                    .accessibilityAddTraits(.isHeader)
                
                Text(verbatim: guild.world)
                    .appFont(.body)
                    .foregroundStyle(.themeSecondaryText)
            }
            .multilineTextAlignment(.center)
            
            if !guild.description.isEmpty {
                Text(verbatim: guild.description)
                    .appFont(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(.themeTile, in: .rect(cornerRadius: 14))
            }
        }
        .frame(maxWidth: .infinity)
        .themeCard()
    }
    
    @ViewBuilder
    private func guildhalls(_ guildhalls: [GuildhallsModel]) -> some View {
        if !guildhalls.isEmpty {
            ThemeSection("Guildhalls") {
                ThemeList(guildhalls, id: \.name) { guildhall in
                    ThemeRow {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(verbatim: guildhall.name)
                                .appFont(.bodyBold)
                            
                            (Text("Guild.Paid") + Text(verbatim: " \(guildhall.paidUntil.formatDate(with: .yyyyMMdd))"))
                                .appFont(.secondary)
                                .foregroundStyle(.themeSecondaryText)
                        }
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func invites(_ invites: [GuildInvitesModel]) -> some View {
        if !invites.isEmpty {
            ThemeSection("Guild.InvitedMembers") {
                ThemeList(invites, id: \.name) { invite in
                    ThemeRow {
                        Text(verbatim: invite.name)
                            .appFont(.bodyBold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(verbatim: invite.date.formatDate(with: .yyyyMMdd))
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
        GuildDetailsView(name: "Aetherna")
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        GuildDetailsView(name: "Aetherna")
    }
    .preferredColorScheme(.dark)
}
