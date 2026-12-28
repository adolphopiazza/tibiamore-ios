//
//  CharacterInformationView.swift
//  Tibia More
//

import SwiftUI

struct CharacterInformationView: View {
    
    let character: CharacterInfoModel
    
    var body: some View {
        CharacterSection("Character.Section.Information") {
            VStack(spacing: 8) {
                FieldRow(spacing: 8) {
                    InfoTile(title: "World", value: character.world.map { Text(verbatim: $0) } ?? Text("World.NoFound"), systemImage: .SFImages.globe)
                    InfoTile(title: "Residence", value: character.residence.map { Text(verbatim: $0) } ?? Text("Residence.NoFound"), systemImage: .SFImages.mapPin)
                }
                
                FieldRow(spacing: 8) {
                    InfoTile(title: "Sex", value: Text((character.sex ?? "Sex.NoFound").localized), systemImage: .SFImages.person)
                    InfoTile(title: "Last.Login", value: character.lastLoginText, systemImage: .SFImages.clock)
                }
                
                InfoTile(title: "Title",
                         value: Text((character.title ?? "None").localized),
                         detail: character.unlockedTitles.map { Text("Titles.Unlocked \($0)") },
                         systemImage: .SFImages.crown)
                
                guild
                houses
                others
            }
            .themeCard(padding: 12)
        }
    }
    
    @ViewBuilder private var guild: some View {
        if let name = character.guild?.name, !name.isEmpty {
            InfoTile(title: "Guild",
                     value: Text(verbatim: name),
                     detail: character.guild?.rank.map { Text(verbatim: $0) },
                     systemImage: .SFImages.shield)
        }
    }
    
    private var houses: some View {
        ForEach(character.houses ?? [], id: \.self) { house in
            if let name = house.name, !name.isEmpty {
                InfoTile(title: "House",
                         value: Text(verbatim: name),
                         detail: detail(of: house),
                         systemImage: .SFImages.house)
            }
        }
    }
    
    private func detail(of house: HouseModel) -> Text? {
        guard let town = house.town, !town.isEmpty else { return nil }
        guard let paid = house.paid, !paid.isEmpty else { return Text(verbatim: town) }
        
        return Text("House.PaidUntil \(town) \(paid.formatDate(with: .yyyyMMdd))")
    }
    
    @ViewBuilder private var others: some View {
        if let spouse = character.marriedTo, !spouse.isEmpty {
            InfoTile(title: "Married.To", value: Text(verbatim: spouse), systemImage: .SFImages.heart)
        }
        
        if let position = character.position, !position.isEmpty {
            InfoTile(title: "Position", value: Text(verbatim: position), systemImage: .SFImages.star)
        }
        
        if let names = character.formerNames, !names.isEmpty {
            InfoTile(title: "Name.Former", value: Text(verbatim: names.joined(separator: ", ")), systemImage: .SFImages.book)
        }
        
        if let worlds = character.formerWorlds, !worlds.isEmpty {
            InfoTile(title: "Worlds.Former", value: Text(verbatim: worlds.joined(separator: ", ")), systemImage: .SFImages.globe)
        }
        
        if character.traded == true {
            InfoTile(title: "Traded", value: Text("App.Yes"), systemImage: .SFImages.arrowUpArrowDown)
        }
        
        if let date = character.deletionDate, !date.isEmpty {
            InfoTile(title: "Deletion.Date", value: Text(verbatim: date.formatDate(with: .yyyyMMddTHHmmssZ)), systemImage: .SFImages.exclamationmarkTriangle)
        }
    }
    
}

extension CharacterInfoModel {
    
    var lastLoginText: Text {
        guard let lastLogin, !lastLogin.isEmpty else { return Text("Last.Login.NoFound") }
        return Text(verbatim: lastLogin.formatDate(with: .yyyyMMddTHHmmssZ))
    }
    
}

/// A title and what it is about, on the character's screen.
struct CharacterSection<Content: View>: View {
    
    let title: LocalizedStringKey
    let content: Content
    
    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(spacing: 9) {
            SectionTitle(title)
                .padding(.horizontal, 4)
            
            content
        }
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    ScrollView {
        CharacterInformationView(character: CharacterModel.preview.character)
            .padding()
    }
    .foregroundStyle(.themeText)
    .background(.themeBackground)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ScrollView {
        CharacterInformationView(character: CharacterModel.preview.character)
            .padding()
    }
    .foregroundStyle(.themeText)
    .background(.themeBackground)
    .preferredColorScheme(.dark)
}
#endif
