//
//  TodayTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

final class TodayTests: XCTestCase {

    // MARK: - Server save

    func testNextServerSave() throws {
        // Berlin is one hour ahead of UTC in winter and two in summer
        XCTAssertEqual(ServerSave.next(after: try date("2026-12-28T08:59:59Z")), try date("2026-12-28T09:00:00Z"))
        XCTAssertEqual(ServerSave.next(after: try date("2026-12-28T09:00:00Z")), try date("2026-12-29T09:00:00Z"))
        XCTAssertEqual(ServerSave.next(after: try date("2026-07-01T07:00:00Z")), try date("2026-07-01T08:00:00Z"))
    }

    func testNextServerSaveWhenTheClocksChange() throws {
        // Forward on 29 March 2026: only 23 hours between two server saves
        XCTAssertEqual(ServerSave.next(after: try date("2026-03-28T09:00:00Z")), try date("2026-03-29T08:00:00Z"))
        // Back on 25 October 2026: 25 hours
        XCTAssertEqual(ServerSave.next(after: try date("2026-10-24T08:00:00Z")), try date("2026-10-25T09:00:00Z"))
    }

    func testRashidMovesAtTheServerSave() throws {
        // 28 December 2026 is a Monday
        XCTAssertEqual(try rashid("2026-12-28T08:59:59Z"), .sunday)
        XCTAssertEqual(try rashid("2026-12-28T09:00:00Z"), .monday)
        XCTAssertEqual(try rashid("2026-12-28T23:30:00Z"), .monday)
        XCTAssertEqual(try rashid("2026-12-27T08:00:00Z"), .saturday)
    }

    func testRashidWhenTheClocksChange() throws {
        // Both are Sundays
        XCTAssertEqual(try rashid("2026-03-29T07:59:59Z"), .saturday)
        XCTAssertEqual(try rashid("2026-03-29T08:00:00Z"), .sunday)
        XCTAssertEqual(try rashid("2026-10-25T08:59:59Z"), .saturday)
        XCTAssertEqual(try rashid("2026-10-25T09:00:00Z"), .sunday)
    }

    func testRashidTomorrow() {
        XCTAssertEqual(RashidLocation.saturday.tomorrow, .sunday)
        XCTAssertEqual(RashidLocation.sunday.tomorrow, .monday)
    }

    // MARK: - Dates from the API

    func testTimesFromTheAPIAreUTC() throws {
        let timeZone = NSTimeZone.default
        defer { NSTimeZone.default = timeZone }
        
        NSTimeZone.default = try XCTUnwrap(TimeZone(identifier: "America/Sao_Paulo")) // Three hours behind
        XCTAssertEqual("2026-12-28T01:00:00Z".formatDate(with: .yyyyMMddTHHmmssZ), "2026-12-27".formatDate(with: .yyyyMMdd))
        
        NSTimeZone.default = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo")) // Nine hours ahead
        XCTAssertEqual("2026-12-28T20:00:00Z".formatDate(with: .yyyyMMddTHHmmssZ), "2026-12-29".formatDate(with: .yyyyMMdd))
    }

    func testDaysFromTheAPIStayTheSame() {
        XCTAssertTrue("2026-12-28".formatDate(with: .yyyyMMdd).contains("28"))
        XCTAssertEqual("someday".formatDate(with: .yyyyMMdd), "someday")
    }

    // MARK: - Cache

    func testCacheAsksOnce() async throws {
        let api = FakeAPI()
        let cache = ResponseCache()
        
        for _ in 1...3 {
            let value = try await cache.value(for: "worlds", lasting: .minutes(2)) { await api.answer() }
            XCTAssertEqual(value, 1)
        }
        
        let refreshed = try await cache.value(for: "worlds", lasting: .minutes(2), isRefreshing: true) { await api.answer() }
        XCTAssertEqual(refreshed, 2)
        
        let other = try await cache.value(for: "news", lasting: .minutes(2)) { await api.answer() }
        XCTAssertEqual(other, 3)
    }

    func testCacheSharesARequest() async throws {
        let api = FakeAPI()
        let cache = ResponseCache()
        
        async let first = cache.value(for: "worlds", lasting: .minutes(2)) { await api.answer() }
        async let second = cache.value(for: "worlds", lasting: .minutes(2)) { await api.answer() }
        let values = try await [first, second]
        
        XCTAssertEqual(values, [1, 1])
    }

    func testCacheForgetsOldAnswersAndErrors() async throws {
        let api = FakeAPI()
        let cache = ResponseCache()
        
        _ = try await cache.value(for: "worlds", lasting: .minutes(0)) { await api.answer() }
        let next = try await cache.value(for: "worlds", lasting: .minutes(0)) { await api.answer() }
        XCTAssertEqual(next, 2)
        
        do {
            _ = try await cache.value(for: "news", lasting: .minutes(2)) { () -> Int in throw APIErrors.errorOnAPI }
            XCTFail("It should have thrown the error")
        } catch {}
        
        let afterError = try await cache.value(for: "news", lasting: .minutes(2)) { await api.answer() }
        XCTAssertEqual(afterError, 3)
    }

    func testBoostedPicturesComeFromTheList() {
        let boss = { BoostableBossesSpecificModel(name: $0, imageUrl: $1, featured: true) }
        let bosses = { BoostableBossesInfoModel(boosted: boss("Ratmiral", "corner"), boostableBossList: $0) }
        XCTAssertEqual(bosses([boss("Abyssador", "other"), boss("Ratmiral", "centre")]).boostedImageUrl, "centre")
        XCTAssertEqual(bosses([boss("Abyssador", "other")]).boostedImageUrl, "corner")

        // The list has creatures in the plural, so only the race is the same
        let creature = { CreaturesDetailsModel(featured: true, imageUrl: $1, name: $0, race: "putridmummy") }
        let creatures = { CreaturesInfoModel(boosted: creature("Putrid Mummy", "corner"), creatureList: $0) }
        XCTAssertEqual(creatures([creature("Putrid Mummies", "centre")]).boostedImageUrl, "centre")
        XCTAssertEqual(creatures([]).boostedImageUrl, "corner")
    }

    func testBoostedMonstersLastUntilTheServerSave() throws {
        let lifetime = ResponseCache.Lifetime.untilServerSave
        
        XCTAssertEqual(lifetime.end(from: try date("2026-12-28T18:00:00Z")), try date("2026-12-29T09:00:00Z"))
        XCTAssertEqual(lifetime.end(from: try date("2026-12-28T08:55:00Z")), try date("2026-12-28T09:00:00Z"))
        // Right after it, the API may still have the ones from the day before
        XCTAssertEqual(lifetime.end(from: try date("2026-12-28T09:01:00Z")), try date("2026-12-28T09:06:00Z"))
    }

    // MARK: - Helpers

    private func date(_ text: String) throws -> Date {
        return try Date(text, strategy: .iso8601)
    }

    private func rashid(_ text: String) throws -> RashidLocation {
        return RashidLocation(date: try date(text))
    }
    
}

/// Counts how many times it was asked.
private actor FakeAPI {
    
    private var count = 0
    
    func answer() async -> Int {
        count += 1
        let answer = count
        try? await Task.sleep(for: .milliseconds(20))
        return answer
    }
    
}
