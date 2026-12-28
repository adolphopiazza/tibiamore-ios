//
//  WikiTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

final class WikiTests: XCTestCase {

    // MARK: - Results

    func testExactNameComesFirst() throws {
        let result = try decode(#"{"query": {"search": [{"title": "Demon's Lullaby"}, {"title": "Infernal Demon"}, {"title": "Demon"}]}}"#)

        XCTAssertEqual(result.query.pages(for: "demon"), ["Demon", "Demon's Lullaby", "Infernal Demon"])
    }

    func testStartOfNameAndWordsTogether() throws {
        let result = try decode(#"{"query": {"prefixsearch": [{"title": "Demon Helmet"}], "search": [{"title": "Demon Set"}, {"title": "Demon Helmet"}]}}"#)

        XCTAssertEqual(result.query.pages(for: "demon he"), ["Demon Helmet", "Demon Set"])
    }

    func testNothingFound() throws {
        let result = try decode(#"{"batchcomplete": "", "query": {"search": []}}"#)

        XCTAssertEqual(result.query.pages(for: "zzz"), [])
    }

    /// The wikis send errors with the code 200. They must not look like a search without results.
    func testErrorIsNotAnEmptyResult() {
        XCTAssertThrowsError(try decode(#"{"error": {"code": "internal_api_error", "info": "Caught exception"}}"#))
    }

    // MARK: - Addresses

    func testSpecialCharactersInSearch() throws {
        let query = WikiService.shared.searchQuery(for: "Rags & Riches + 1?", in: .en)
        XCTAssertTrue(query.contains("srsearch=Rags%20%26%20Riches%20%2B%201"), query)
        XCTAssertNotNil(URL(string: .TibiaFandom.search + query))
    }

    func testOnlyPortugueseAsksForTheStartOfNames() {
        XCTAssertFalse(WikiService.shared.searchQuery(for: "demon", in: .en).contains("pssearch"))
        XCTAssertTrue(WikiService.shared.searchQuery(for: "demon", in: .pt).contains("pssearch=demon"))
    }

    func testPageAddress() {
        guard case .browser(let address, let title) = NavigationRoutes.Wiki.page("What a foolish Quest?/Spoiler") else { return XCTFail() }

        XCTAssertEqual(title, "What a foolish Quest?/Spoiler")
        XCTAssertTrue(address.hasSuffix("/wiki/What%20a%20foolish%20Quest%3F/Spoiler"), address)
        XCTAssertEqual(URL(string: address)?.absoluteString, address)
    }

    // MARK: - Recent searches

    @MainActor
    func testRecentPages() {
        let saved: [WikiViewModel.RecentPage]? = DefaultStorage.shared.retrieveModel(key: .recentWikiPages)
        defer {
            if let saved {
                DefaultStorage.shared.saveModel(key: .recentWikiPages, value: saved)
            } else {
                DefaultStorage.shared.clear(key: .recentWikiPages)
            }
        }

        DefaultStorage.shared.clear(key: .recentWikiPages)
        let viewModel = WikiViewModel()
        XCTAssertEqual(viewModel.recentPages, [])

        for page in ["Demon", "Rashid", "Demon"] {
            viewModel.saveRecentPage(page)
        }
        XCTAssertEqual(viewModel.recentPages, ["Demon", "Rashid"])
        XCTAssertEqual(WikiViewModel().recentPages, ["Demon", "Rashid"])

        for number in 1...12 {
            viewModel.saveRecentPage("Page \(number)")
        }
        XCTAssertEqual(viewModel.recentPages.count, 10)
        XCTAssertEqual(viewModel.recentPages.first, "Page 12")

        viewModel.clearRecentPages()
        XCTAssertEqual(WikiViewModel().recentPages, [])
    }

    private func decode(_ json: String) throws -> WikiModel {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(WikiModel.self, from: Data(json.utf8))
    }

}
