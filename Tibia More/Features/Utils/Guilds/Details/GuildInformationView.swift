//
//  GuildInformationView.swift
//  Tibia More
//

import SwiftUI

struct GuildInformationView: View {
    
    let guild: SpecificGuildInfoModel
    
    var body: some View {
        ThemeSection("Character.Section.Information") {
            VStack(spacing: 8) {
                FieldRow(spacing: 8) {
                    number("Players.Online", value: guild.playersOnline)
                    number("Players.Offline", value: guild.playersOffline)
                }
                
                FieldRow(spacing: 8) {
                    number("Guild.TotalMembers", value: guild.membersTotal)
                    number("Guild.Invited", value: guild.membersInvited)
                }
                
                FieldRow(spacing: 8) {
                    InfoTile(title: "Guild.Founded", value: Text(verbatim: guild.founded.formatDate(with: .yyyyMMdd)), systemImage: .SFImages.calendar)
                    InfoTile(title: "Guild.Active", isTrue: guild.active)
                }
                
                FieldRow(spacing: 8) {
                    InfoTile(title: "Guild.Applications", isTrue: guild.openApplications)
                    InfoTile(title: "Guild.War", isTrue: guild.inWar)
                }
            }
            .themeCard(padding: 12)
        }
    }
    
    private func number(_ title: LocalizedStringKey, value: Int) -> some View {
        InfoTile(title: title, value: Text(verbatim: value.formatted()), systemImage: .SFImages.person2)
    }
    
}

private struct GuildInformationPreview: View {
    var body: some View {
        GuildInformationView(guild: SpecificGuildInfoModel(active: true,
                                                           description: "",
                                                           disbandCondition: "",
                                                           disbandDate: "",
                                                           founded: "2026-09-29",
                                                           guildhalls: nil,
                                                           homepage: "",
                                                           inWar: false,
                                                           invites: nil,
                                                           logoUrl: "",
                                                           members: [],
                                                           membersInvited: 3,
                                                           membersTotal: 60,
                                                           name: "Aetherna",
                                                           openApplications: true,
                                                           playersOffline: 58,
                                                           playersOnline: 2,
                                                           world: "Belobra"))
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    GuildInformationPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    GuildInformationPreview()
        .preferredColorScheme(.dark)
}
