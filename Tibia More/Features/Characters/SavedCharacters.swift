//
//  SavedCharacters.swift
//  Tibia More
//

import Foundation

/// A character by name, which may still be loading, or not exist anymore.
struct CharacterEntry: Identifiable {
    
    let name: String
    private(set) var state: CardState<CharacterModel> = .loading
    /// The API answered that there is no such character, for example because it was deleted.
    private(set) var isMissing: Bool = false
    
    var id: String { name }
    
    var model: CharacterModel? {
        guard case .loaded(let model) = state else { return nil }
        return model
    }
    
    var vocation: Vocation? {
        return model?.character.vocation.flatMap { Vocation(name: $0) }
    }
    
    /// The API also finds characters by a former name.
    var currentName: String {
        return model?.character.name ?? name
    }
    
    init(name: String, state: CardState<CharacterModel> = .loading, isMissing: Bool = false) {
        self.name = name
        self.state = state
        self.isMissing = isMissing
    }
    
    static func fetch(name: String, isRefreshing: Bool) async -> Result<CharacterModel, Error> {
        do {
            return .success(try await CharactersService.shared.fetchWithStatus(name: name, isRefreshing: isRefreshing))
        } catch {
            print("Some error: \(error)")
            return .failure(error)
        }
    }
    
    /// Trying again shows that it's loading. A character that is already on the screen stays there.
    mutating func startLoading() {
        guard model == nil, !isMissing else { return }
        state = .loading
    }
    
    /// When a reload fails, it keeps what it already has, but not the status, because it may have changed.
    mutating func update(with result: Result<CharacterModel, Error>) {
        isMissing = false
        
        switch result {
        case .success(let character):
            state = .loaded(character)
        case .failure(APIErrors.errorOnAPI):
            state = .failed
            isMissing = true
        case .failure:
            if var character = model {
                character.isOnline = nil
                state = .loaded(character)
            } else {
                state = .failed
            }
        }
    }
    
}

/// Loads the saved characters, each on its own, so one that fails doesn't hide the others.
@Observable
final class SavedCharacters {
    
    private(set) var list: [CharacterEntry]
    
    private let limit: Int
    
    init(limit: Int = .max) {
        self.limit = limit
        // Only the names, so that the screen for players without characters doesn't show for a moment
        self.list = Self.names(limit: limit).map { CharacterEntry(name: $0) }
    }
    
    /// Each name once, because version 1.1.5 could save the same character twice.
    static func names(limit: Int = .max) -> [String] {
        var known = Set<String>()
        let names = DefaultStorage.shared.retrieveArray(key: .character) ?? []
        return Array(names.filter { known.insert($0).inserted }.prefix(limit))
    }
    
    /// Reads the saved names again, without any request.
    @MainActor
    func readNames() {
        list = Self.names(limit: limit).map { name in
            list.first(where: { $0.name == name }) ?? CharacterEntry(name: name)
        }
    }
    
    /// Safe to call every time a screen appears: the services keep the answers for a while.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        readNames()
        
        await withTaskGroup(of: Void.self) { group in
            for (index, character) in list.enumerated() {
                if index >= 4 { // Not all at once, because some players save many
                    await group.next()
                }
                
                group.addTask { await self.loadCharacter(name: character.name, isRefreshing: isRefreshing) }
            }
        }
    }
    
    @MainActor
    func loadCharacter(name: String, isRefreshing: Bool = false) async {
        // It may have been removed while the ones before it were loading
        guard let current = list.firstIndex(where: { $0.name == name }) else { return }
        list[current].startLoading()
        
        let result = await CharacterEntry.fetch(name: name, isRefreshing: isRefreshing)
        
        // The list may have changed in the meantime
        guard let index = list.firstIndex(where: { $0.name == name }) else { return }
        list[index].update(with: result)
    }
    
}
