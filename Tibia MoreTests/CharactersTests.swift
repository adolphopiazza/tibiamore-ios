//
//  CharactersTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

final class CharactersTests: XCTestCase {

    private var savedNames: [String]?

    override func setUp() {
        savedNames = DefaultStorage.shared.retrieveArray(key: .character)
        DefaultStorage.shared.clear(key: .character)
    }

    override func tearDown() {
        if let savedNames {
            DefaultStorage.shared.save(key: .character, value: savedNames)
        } else {
            DefaultStorage.shared.clear(key: .character)
        }
    }

    // MARK: - Loading

    func testLoadedCharacter() {
        var entry = CharacterEntry(name: "nightwhisper")
        XCTAssertEqual(entry.currentName, "nightwhisper")
        XCTAssertNil(entry.vocation)
        
        entry.update(with: .success(.preview))
        XCTAssertEqual(entry.currentName, "Sir Balthazar Nightwhisper")
        XCTAssertEqual(entry.vocation, .sorcerer)
        XCTAssertFalse(entry.isMissing)
    }

    func testMissingCharacterIsNotAnError() {
        var entry = CharacterEntry(name: "Nobody")
        entry.update(with: .failure(APIErrors.errorOnAPI))
        XCTAssertTrue(entry.isMissing)
        
        entry.update(with: .failure(URLError(.notConnectedToInternet)))
        XCTAssertFalse(entry.isMissing)
        XCTAssertNil(entry.model)
    }

    func testFailedRefreshKeepsTheCharacterWithoutItsStatus() {
        var entry = CharacterEntry.preview
        XCTAssertEqual(entry.model?.isOnline, true)
        
        entry.update(with: .failure(URLError(.timedOut)))
        XCTAssertEqual(entry.currentName, "Sir Balthazar Nightwhisper")
        XCTAssertNotNil(entry.model)
        XCTAssertNil(entry.model?.isOnline)
    }

    func testCharacterWithLittleInformation() throws {
        let json = """
        {"character": {"character": {"name": "Bubble", "guild": {}, "vocation": "None"}, "account_information": {}}}
        """
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let model = try XCTUnwrap(decoder.decode(CharactersModel.self, from: Data(json.utf8)).character)
        let entry = CharacterEntry(name: "Bubble", state: .loaded(model))
        
        XCTAssertEqual(entry.currentName, "Bubble")
        XCTAssertNil(entry.vocation)
        XCTAssertNil(model.character.guild?.name)
    }

    // MARK: - Saving

    @MainActor
    func testSavingAndRemoving() {
        let viewModel = CharacterDetailsViewModel(name: "Kharsek")
        XCTAssertNil(viewModel.savedName)
        
        viewModel.save()
        viewModel.save()
        XCTAssertEqual(DefaultStorage.shared.retrieveArray(key: .character), ["Kharsek"])
        XCTAssertEqual(CharacterDetailsViewModel(name: "kharsek").savedName, "Kharsek")
        
        viewModel.remove()
        XCTAssertNil(viewModel.savedName)
        XCTAssertEqual(DefaultStorage.shared.retrieveArray(key: .character), [])
    }

    @MainActor
    func testRetryingShowsThatItIsLoading() {
        var entry = CharacterEntry(name: "Kharsek", state: .failed)
        entry.startLoading()
        guard case .loading = entry.state else { return XCTFail("It should be loading") }
        
        var loaded = CharacterEntry.preview
        loaded.startLoading()
        XCTAssertNotNil(loaded.model)
    }

    func testCharacterSavedWithAFormerName() {
        DefaultStorage.shared.save(key: .character, value: ["nightwhisper"])
        XCTAssertEqual(CharacterDetailsViewModel.savedName(for: .preview), "nightwhisper")
        XCTAssertNil(CharacterDetailsViewModel.savedName(for: CharacterEntry(name: "Bubble")))
    }

    @MainActor
    func testRemovingFromTheList() {
        DefaultStorage.shared.save(key: .character, value: ["Kharsek", "Bubble"])
        let viewModel = CharactersListViewModel()
        XCTAssertEqual(viewModel.selected?.name, "Kharsek")
        
        viewModel.selectedName = "Bubble"
        XCTAssertEqual(viewModel.selected?.name, "Bubble")
        
        viewModel.remove(name: "Bubble")
        XCTAssertEqual(viewModel.selected?.name, "Kharsek")
        
        viewModel.clear()
        XCTAssertNil(viewModel.selected)
    }

    @MainActor
    func testCharacterSavedTwice() {
        DefaultStorage.shared.save(key: .character, value: ["Kharsek", "Bubble", "Kharsek"])
        let viewModel = CharactersListViewModel()
        XCTAssertEqual(viewModel.savedCharacters.list.map(\.name), ["Kharsek", "Bubble"])

        viewModel.remove(name: "Kharsek")
        XCTAssertEqual(viewModel.savedCharacters.list.map(\.name), ["Bubble"])
    }

    @MainActor
    func testLimitOfSavedCharacters() {
        DefaultStorage.shared.save(key: .character, value: ["A", "B", "C"])
        XCTAssertEqual(SavedCharacters(limit: 2).list.map(\.name), ["A", "B"])
        XCTAssertEqual(SavedCharacters().list.map(\.name), ["A", "B", "C"])
    }

}
