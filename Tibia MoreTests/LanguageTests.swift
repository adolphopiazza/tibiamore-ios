//
//  LanguageTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

@MainActor
final class LanguageTests: XCTestCase {

    private let language = AppLanguage.shared.language
    private var savedLanguages: Any?
    private var savedPages: Any?

    /// Only what the app itself saved, without the phone's languages.
    private var savedByApp: [String: Any] {
        return Bundle.main.bundleIdentifier.flatMap(UserDefaults.standard.persistentDomain) ?? [:]
    }

    override func setUp() async throws {
        savedLanguages = savedByApp[DefaultStorage.Keys.languages.rawValue]
        savedPages = savedByApp[DefaultStorage.Keys.recentWikiPages.rawValue]
    }

    override func tearDown() async throws {
        AppLanguage.shared.change(to: language)
        restore(savedLanguages, for: .languages)
        restore(savedPages, for: .recentWikiPages)
    }

    func testTextsDatesAndNumbersChangeAtOnce() {
        AppLanguage.shared.change(to: .pt)
        XCTAssertEqual(String(localized: "Level", bundle: .app), "Nível")
        XCTAssertEqual(20_000.grouped, "20.000")
        XCTAssertEqual(1_500_000.formattedKK, "1,5\u{00A0}kk")
        XCTAssertTrue("2026-12-28".formatDate(with: .yyyyMMdd).contains("dez"))

        AppLanguage.shared.change(to: .en)
        XCTAssertEqual(String(localized: "Level", bundle: .app), "Level")
        XCTAssertTrue("2026-12-28".formatDate(with: .yyyyMMdd).contains("Dec"))
    }

    func testChoiceIsSavedForTheNextStart() {
        for language in [AppLanguage.Languages.pt, .en, .pt] {
            AppLanguage.shared.change(to: language)
            XCTAssertEqual(AppLanguage.shared.locale.language.languageCode?.identifier, String(language.rawValue.prefix(2)))
        }

        XCTAssertEqual(savedByApp[DefaultStorage.Keys.languages.rawValue] as? [String], ["pt-BR"])
    }

    /// Each one needs its texts in the app. Without them, the switch would show the keys.
    func testEveryLanguageIsInTheApp() {
        for language in AppLanguage.Languages.allCases {
            XCTAssertTrue(Bundle.main.localizations.contains(language.rawValue), language.rawValue)
            XCTAssertNotNil(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"), language.rawValue)
        }
    }

    func testEachWikiHasItsOwnRecentPages() {
        AppLanguage.shared.change(to: .en)
        let viewModel = WikiViewModel()
        viewModel.clearRecentPages()
        viewModel.saveRecentPage("Items")

        AppLanguage.shared.change(to: .pt)
        viewModel.clearRecentPages()
        viewModel.saveRecentPage("Itens")
        XCTAssertEqual(viewModel.recentPages, ["Itens"])

        AppLanguage.shared.change(to: .en)
        XCTAssertEqual(viewModel.recentPages, ["Items"])
    }

    private func restore(_ value: Any?, for key: DefaultStorage.Keys) {
        if let value {
            DefaultStorage.shared.save(key: key, value: value)
        } else {
            DefaultStorage.shared.clear(key: key)
        }
    }

}
