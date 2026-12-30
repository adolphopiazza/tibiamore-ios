//
//  CharacterModel+Preview.swift
//  Tibia More
//

#if DEBUG
/// An invented character with everything a character can have.
extension CharacterModel {
    
    static let preview = CharacterModel(
        character: CharacterInfoModel(accountStatus: "Premium Account",
                                      achievementPoints: 1331,
                                      comment: "Looking for a team for the Ferumbras Mortal Shell.\nWrite me a letter in Edron!",
                                      deletionDate: nil,
                                      formerNames: ["Balthazar The Small", "Nightwhisper"],
                                      formerWorlds: ["Antica"],
                                      guild: GuildModel(name: "Silent Academy", rank: "Academy Warriors"),
                                      houses: [HouseModel(houseid: 1, name: "Darashia 6b", paid: "2026-12-31", town: "Darashia")],
                                      lastLogin: "2026-12-28T16:32:08Z",
                                      level: 684,
                                      marriedTo: "Lady Amberleaf",
                                      name: "Sir Balthazar Nightwhisper",
                                      position: nil,
                                      residence: "Edron",
                                      sex: "male",
                                      title: "Legend of the Magic",
                                      traded: nil,
                                      unlockedTitles: 65,
                                      vocation: "Master Sorcerer",
                                      world: "Gladera"),
        accountInformation: AccountInformationModel(created: "2004-06-11T19:48:14Z", loyaltyTitle: "Sage of Tibia", position: nil),
        achievements: [AchievementsModel(grade: 3, name: "Dread Lord", secret: true),
                       AchievementsModel(grade: 2, name: "Alumni", secret: false)],
        deaths: [DeathsModel(level: 684, reason: "Slain at Level 684 by a gazer spectre and a burster spectre.", time: "2026-12-27T21:39:46Z", assists: nil, killers: nil),
                 DeathsModel(level: 681, reason: "Died at Level 681 by a ripper spectre.", time: "2026-12-19T21:39:46Z", assists: nil, killers: nil)],
        otherCharacters: [OtherCharactersModel(deleted: false, main: false, name: "Sir Balthazar Nightwhisper", position: nil, status: "online", traded: false, world: "Gladera"),
                          OtherCharactersModel(deleted: false, main: true, name: "Balthazar Goldhand", position: nil, status: "offline", traded: false, world: "Gladera")],
        isOnline: true)
    
}

extension CharacterEntry {
    
    static let preview = CharacterEntry(name: "Sir Balthazar Nightwhisper", state: .loaded(.preview))
    
}
#endif
