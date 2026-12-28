//
//  WorldsTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

final class WorldsTests: XCTestCase {

    func testBusiestWorldsHaveTheFullestOneLast() {
        let info = worlds([("Antica", 822), ("Belobra", 312), ("Nebulera", 0), ("Nevia", 516), ("Secura", 744), ("Vunira", 445), ("Ustebra", 448)])
        
        XCTAssertEqual(info.busiest.map(\.name), ["Vunira", "Ustebra", "Nevia", "Secura", "Antica"])
    }

    func testBusiestWorldsLeaveEmptyOnesOut() {
        XCTAssertEqual(worlds([("Antica", 0), ("Belobra", 1)]).busiest.map(\.name), ["Belobra"])
        XCTAssertTrue(worlds([("Antica", 0)]).busiest.isEmpty) // A server save
    }

    func testSearch() {
        let info = worlds([("Antica", 822), ("Belobra", 312), ("Farsabra", 216)])
        
        XCTAssertEqual(info.worlds(matching: "").count, 3)
        XCTAssertEqual(info.worlds(matching: "  ").count, 3)
        XCTAssertEqual(info.worlds(matching: "BRA").map(\.name), ["Belobra", "Farsabra"])
        XCTAssertEqual(info.worlds(matching: "Antica ").map(\.name), ["Antica"])
        XCTAssertTrue(info.worlds(matching: "Kharsek").isEmpty)
    }

    /// The API sends `null` for lists with nothing in them.
    func testWorldWithNobodyOnline() throws {
        let json = """
        {"world": {"name": "Nebulera", "status": "offline", "players_online": 0, "record_players": 700,
        "record_date": "2026-12-23T20:50:31Z", "creation_date": "2020-01", "location": "North America",
        "pvp_type": "Optional PvP", "premium_only": false, "transfer_type": "regular", "world_quest_titles": null,
        "battleye_protected": true, "battleye_date": "release", "game_world_type": "regular",
        "tournament_world_type": "", "online_players": null}}
        """
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let world = try XCTUnwrap(try decoder.decode(SpecificWorldModel.self, from: Data(json.utf8)).world)
        
        XCTAssertNil(world.onlinePlayers)
        XCTAssertFalse(world.isOnline)
        XCTAssertTrue(world.isOptionalPvP)
    }

    private func worlds(_ players: [(name: String, online: Int)]) -> WorldsInfoModel {
        WorldsInfoModel(playersOnline: 0, recordPlayers: 0, recordDate: "", regularWorlds: players.map {
            WorldModel(name: $0.name,
                       status: "online",
                       playersOnline: $0.online,
                       location: "Europe",
                       pvpType: "Open PvP",
                       premiumOnly: false,
                       transferType: "regular",
                       battleyeProtected: true,
                       battleyeDate: "release",
                       gameWorldType: "regular",
                       tournamentWorldType: "")
        })
    }

}
