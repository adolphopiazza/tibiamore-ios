//
//  WorldInformationView.swift
//  Tibia More
//

import SwiftUI

struct WorldInformationView: View {
    
    let world: SpecificWorldInfoModel
    
    var body: some View {
        ThemeSection("Character.Section.Information") {
            VStack(spacing: 8) {
                FieldRow(spacing: 8) {
                    InfoTile(title: "Location", value: Text(world.location.localized), systemImage: .SFImages.mapPin)
                    InfoTile(title: "Date.Creation", value: Text(verbatim: world.creationDate.formatDate(with: .yyyyMM)), systemImage: .SFImages.calendar)
                }
                
                FieldRow(spacing: 8) {
                    InfoTile(title: "Online.Record",
                             value: Text(verbatim: world.recordPlayers.formatted()),
                             detail: Text(verbatim: world.recordDate.formatDate(with: .yyyyMMddTHHmmssZ)),
                             systemImage: .SFImages.trophy)
                    InfoTile(title: "Game.W.Type", value: Text(world.gameWorldType.localized), systemImage: .SFImages.globe)
                }
                
                InfoTile(title: "Transfer.Type", value: world.transferText, systemImage: .SFImages.arrowUpArrowDown)
                InfoTile(title: "World.Protection", value: world.battleyeText, systemImage: .SFImages.shield)
                
                if let titles = world.worldQuestTitles, !titles.isEmpty {
                    InfoTile(title: "World.Q.Titles", value: Text(verbatim: titles.joined(separator: ", ")), systemImage: .SFImages.star)
                }
            }
            .themeCard(padding: 12)
        }
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    WorldInformationView(world: .preview)
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    WorldInformationView(world: .preview)
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.dark)
}
#endif
