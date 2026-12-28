//
//  UtilsTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

final class UtilsTests: XCTestCase {

    // MARK: - Search

    func testSearchIgnoresCapitalsAccentsAndSpaces() {
        let names = ["Abyssador", "Demon", "Démon Outcast"]

        XCTAssertEqual(names.matching("abyss", in: \.self), ["Abyssador"])
        XCTAssertEqual(names.matching(" DEMON ", in: \.self), ["Demon", "Démon Outcast"])
        XCTAssertEqual(names.matching("  ", in: \.self), names)
        XCTAssertEqual(names.matching("rat", in: \.self), [])
    }

    // MARK: - Spells

    func testSpellListIsComplete() async throws {
        let spells = try await UtilsService.shared.fetchSpells()

        XCTAssertEqual(Set(spells.map(\.spellId)).count, spells.count)

        for spell in spells {
            XCTAssertFalse(spell.spellInformation.formula.isEmpty, spell.name)
            XCTAssertFalse(spell.spellInformation.vocation.isEmpty, spell.name)
            XCTAssertTrue(spell.spellInformation.vocation.allSatisfy { Vocation(rawValue: $0) != nil }, spell.name)
            XCTAssertGreaterThan(spell.spellInformation.level, 0, spell.name)
        }
    }

    @MainActor
    func testSpellsByVocationAndLevel() async {
        let viewModel = SpellsViewModel()
        await viewModel.load()
        viewModel.vocation = .monk
        viewModel.order = .level

        let spells = viewModel.filteredSpells
        let levels = spells.map(\.spellInformation.level)

        XCTAssertTrue(spells.contains { $0.name == "Thousand Fist Blows" })
        XCTAssertFalse(spells.contains { $0.name == "Sudden Death Rune" }) // Monks can use it, but not make it
        XCTAssertEqual(levels, levels.sorted())
    }

    // MARK: - Empty lists

    /// The API sends `null` instead of an empty list.
    func testNullLists() throws {
        let guilds = try decode(GuildsModel.self, #"{"guilds": {"world": "Antica", "active": null, "formation": null}}"#)
        XCTAssertNil(guilds.guilds.active)

        let fansites = try decode(FansitesModel.self, #"{"fansites": {"promoted": null, "supported": null}}"#)
        XCTAssertNil(fansites.fansites.promoted)

        let highscores = try decode(HighscoresModel.self, #"""
        {"highscores": {"world": "all", "category": "goshnarstaint", "vocation": "all", "highscore_list": null}}
        """#)
        XCTAssertNil(highscores.highscores.highscoreList)
    }

    // MARK: - Kill statistics

    func testKillStatisticsNames() throws {
        let entries = ["Zushuka", "Amenef the Burning", "acid blobs"].map { race in
            KillStatisticsDataModel(lastDayKilled: 1, lastDayPlayersKilled: 0, lastWeekKilled: 2, lastWeekPlayersKilled: 0, race: race)
        }
        let statistics = KillStatisticsInfoModel(entries: entries, total: entries[0])

        XCTAssertEqual(statistics.sortedByName.entries?.map(\.name), ["Acid blobs", "Amenef the Burning", "Zushuka"])
    }

    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(type, from: Data(json.utf8))
    }

}
