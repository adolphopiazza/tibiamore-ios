//
//  WorldModel+Preview.swift
//  Tibia More
//

#if DEBUG
import Foundation

extension WorldsInfoModel {
    
    static let preview = WorldsInfoModel(playersOnline: 17_377,
                                         recordPlayers: 64_028,
                                         recordDate: "2007-11-28T18:26:00Z",
                                         regularWorlds: [.preview("Antica", players: 822),
                                                         .preview("Belobra", players: 312, pvpType: "Optional PvP"),
                                                         .preview("Farsabra", players: 216, premiumOnly: true, transferType: "blocked", battleyeDate: "release"),
                                                         .preview("Nebulera", players: 0, status: "offline"),
                                                         .preview("Nevia", players: 516),
                                                         .preview("Secura", players: 744, pvpType: "Optional PvP"),
                                                         .preview("Tempestera", players: 448)])
    
}

extension WorldModel {
    
    static func preview(_ name: String,
                        players: Int,
                        status: String = "online",
                        pvpType: String = "Open PvP",
                        premiumOnly: Bool = false,
                        transferType: String = "regular",
                        battleyeDate: String = "2017-08-29") -> WorldModel {
        WorldModel(name: name,
                   status: status,
                   playersOnline: players,
                   location: "South America",
                   pvpType: pvpType,
                   premiumOnly: premiumOnly,
                   transferType: transferType,
                   battleyeProtected: true,
                   battleyeDate: battleyeDate,
                   gameWorldType: "regular",
                   tournamentWorldType: "")
    }
    
}

extension SpecificWorldInfoModel {
    
    static let preview = SpecificWorldInfoModel(name: "Antica",
                                                status: "online",
                                                playersOnline: 943,
                                                recordPlayers: 1202,
                                                recordDate: "2026-12-23T20:50:31Z",
                                                creationDate: "1997-01",
                                                location: "Europe",
                                                pvpType: "Open PvP",
                                                premiumOnly: true,
                                                transferType: "regular",
                                                worldQuestTitles: ["Rise of Devovorga", "Bewitched", "The Colours of Magic"],
                                                battleyeProtected: true,
                                                battleyeDate: "2017-08-29",
                                                gameWorldType: "regular",
                                                tournamentWorldType: "",
                                                onlinePlayers: [OnlinePlayersModel(name: "Lady Amberleaf", level: 1031, vocation: "Elder Druid"),
                                                                OnlinePlayersModel(name: "Orin", level: 8, vocation: "None")])
    
}
#endif
