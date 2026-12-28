//
//  PartyHuntTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

final class PartyHuntTests: XCTestCase {

    private let text = """
    Session data: From 2026-12-20, 20:15:09 to 2026-12-20, 22:00:21
    Session: 01:45h
    Loot Type: Leader
    Loot: 2,400,000
    Supplies: 800,000
    Balance: 1,600,000
    Kharsek (Leader)
    \tLoot: 2,000,000
    \tSupplies: 300,000
    \tBalance: 1,700,000
    \tDamage: 6,000,000
    \tHealing: 500,000
    Dawn O'Reilly
    \tLoot: 150,000
    \tSupplies: 250,000
    \tBalance: -100,000
    \tDamage: 2,000,000
    \tHealing: 1,500,000
    Sir Balthazar
    \tLoot: 250,000
    \tSupplies: 150,000
    \tBalance: 100,000
    \tDamage: 2,000,000
    \tHealing: 0
    Bubble
    \tLoot: 0
    \tSupplies: 100,000
    \tBalance: -100,000
    \tDamage: 0
    \tHealing: 2,000,000
    """

    // MARK: - Reading

    func testReadsTheHunt() throws {
        let hunt = try XCTUnwrap(PartyHunt(text: text))

        XCTAssertEqual(hunt.minutes, 105)
        XCTAssertEqual(hunt.members.map(\.name), ["Kharsek", "Dawn O'Reilly", "Sir Balthazar", "Bubble"])
        XCTAssertEqual(hunt.members.map(\.isLeader), [true, false, false, false])
        XCTAssertEqual(hunt.members.map(\.balance), [1_700_000, -100_000, 100_000, -100_000])
        XCTAssertEqual(hunt.share(of: hunt.members[0], in: \.damage), 0.6)
        XCTAssertEqual(hunt.share(of: hunt.members[3], in: \.healing), 0.5)
    }

    /// Windows line breaks, no indentation and extra empty lines, as after a trip through a chat app.
    func testReadsTheHuntAfterAChatApp() throws {
        let original = try XCTUnwrap(PartyHunt(text: text))
        let windows = text.replacingOccurrences(of: "\n", with: "\r\n")
        let flat = text.replacingOccurrences(of: "\t", with: "").replacingOccurrences(of: "\n", with: " \n\n")

        XCTAssertEqual(PartyHunt(text: windows)?.members, original.members)
        XCTAssertEqual(PartyHunt(text: flat)?.members, original.members)
    }

    func testRefusesOtherText() {
        XCTAssertNil(PartyHunt(text: ""))
        XCTAssertNil(PartyHunt(text: "\n \n"))
        XCTAssertNil(PartyHunt(text: "https://www.tibia.com"))
        XCTAssertNil(PartyHunt(text: "Kharsek"))
    }

    /// The analyser for hunting alone gives a similar text, without members.
    func testRefusesAHuntAlone() {
        XCTAssertNil(PartyHunt(text: """
        Session data: From 2026-12-20, 20:15:09 to 2026-12-20, 22:00:21
        Session: 01:45h
        XP Gain: 573,043
        Loot: 165,384
        Supplies: 25,520
        Balance: 139,864
        Damage: 465,202
        Healing: 72,451
        Killed Monsters:
        \t106x fury
        Looted Items:
        \t14x a great health potion
        """))
    }

    func testRefusesAnIncompleteHunt() {
        let lines = text.components(separatedBy: "\n")

        // The last member loses its last value, then one more each time, until only the name is left.
        for missing in 1...5 {
            XCTAssertNil(PartyHunt(text: lines.dropLast(missing).joined(separator: "\n")), "\(missing) missing")
        }

        XCTAssertNil(PartyHunt(text: text.replacingOccurrences(of: "2,000,000", with: "a lot")))
    }

    /// Adding up numbers this big would crash the app.
    func testRefusesImpossibleNumbers() {
        XCTAssertNil(PartyHunt(text: text.replacingOccurrences(of: "2,000,000", with: "9,223,372,036,854,775,807")))
    }

    // MARK: - Splitting

    /// Compared with tibiacalculator.com: the same share and the same transfers.
    func testSplit() throws {
        let split = PartySplit(hunt: try XCTUnwrap(PartyHunt(text: text)))

        XCTAssertEqual(split.share, 400_000)
        XCTAssertEqual(split.transfers, [
            .init(from: "Kharsek", to: "Dawn O'Reilly", amount: 500_000),
            .init(from: "Kharsek", to: "Bubble", amount: 500_000),
            .init(from: "Kharsek", to: "Sir Balthazar", amount: 300_000)
        ])
        XCTAssertEqual(split.transfers.first?.bankMessage, "transfer 500000 to Dawn O'Reilly")
    }

    func testSplitWithSeveralPayers() {
        assertFair(balances: [900, 500, -200, -400, 100])
    }

    func testSplitOfALoss() {
        XCTAssertEqual(PartySplit(hunt: hunt(balances: [-100, -500, 0])).share, -200)
        assertFair(balances: [-100, -500, 0])
        assertFair(balances: [-100, -501, 0]) // Doesn't divide equally
    }

    func testSplitThatDoesNotDivideEqually() {
        XCTAssertEqual(PartySplit(hunt: hunt(balances: [10, 0, 0])).share, 3)
        assertFair(balances: [10, 0, 0])
        assertFair(balances: [1, 0, 0, 0])
    }

    func testSplitWithNothingToPay() {
        XCTAssertTrue(PartySplit(hunt: hunt(balances: [500])).transfers.isEmpty)
        XCTAssertTrue(PartySplit(hunt: hunt(balances: [200, 200, 200])).transfers.isEmpty)
    }

    // MARK: - Helpers

    private func hunt(balances: [Int]) -> PartyHunt {
        let members = balances.enumerated().map { index, balance in
            PartyMember(name: "Member \(index)",
                        isLeader: index == 0,
                        loot: max(balance, 0),
                        supplies: max(-balance, 0),
                        damage: 0,
                        healing: 0)
        }

        return PartyHunt(members: members, minutes: nil)
    }

    /// After all the transfers, everyone has the share, and only the gold that can't be split is left.
    private func assertFair(balances: [Int], file: StaticString = #filePath, line: UInt = #line) {
        let hunt = hunt(balances: balances)
        let split = PartySplit(hunt: hunt)
        var result = Dictionary(uniqueKeysWithValues: hunt.members.map { ($0.name, $0.balance) })

        for transfer in split.transfers {
            XCTAssertGreaterThan(transfer.amount, 0, file: file, line: line)
            result[transfer.from, default: 0] -= transfer.amount
            result[transfer.to, default: 0] += transfer.amount
        }

        let left = result.values.map { $0 - split.share }
        XCTAssertTrue(left.allSatisfy { $0 >= 0 }, file: file, line: line)
        XCTAssertLessThan(left.reduce(0, +), balances.count, file: file, line: line)
    }

    // MARK: - Screen

    @MainActor
    func testScreenKeepsTheHuntWhenTheNextTextIsWrong() throws {
        let viewModel = PartyHuntViewModel()
        viewModel.read(text: "Hello")
        XCTAssertNil(viewModel.hunt)
        XCTAssertTrue(viewModel.hasError)

        viewModel.read(text: text)
        XCTAssertFalse(viewModel.hasError)

        viewModel.read(text: "Hello")
        XCTAssertTrue(viewModel.hasError)

        let hunt = try XCTUnwrap(viewModel.hunt)
        let payers = viewModel.payers(in: hunt)
        XCTAssertEqual(payers.map(\.name), ["Kharsek"])
        XCTAssertEqual(payers.first?.isLeader, true)
        XCTAssertEqual(payers.first?.transfers.map(\.amount), [500_000, 500_000, 300_000])
        XCTAssertEqual(hunt.total(\.loot), 2_400_000)
    }

}
