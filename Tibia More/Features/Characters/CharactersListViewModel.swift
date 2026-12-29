//
//  CharactersListViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class CharactersListViewModel {
    
    let savedCharacters = SavedCharacters()
    var selectedName: String?
    
    /// The first one until the player selects another.
    var selected: CharacterEntry? {
        return savedCharacters.list.first(where: { $0.name == selectedName }) ?? savedCharacters.list.first
    }
    
    @MainActor
    func load(isRefreshing: Bool = false) async {
        let oldNames = savedCharacters.list.map(\.name)
        savedCharacters.readNames()
        
        // One that was just saved is the one the player wants to see
        if let new = savedCharacters.list.last(where: { !oldNames.contains($0.name) }) {
            selectedName = new.name
        }
        
        await savedCharacters.load(isRefreshing: isRefreshing)
    }
    
    @MainActor
    func remove(name: String) {
        _ = DefaultStorage.shared.removeString(value: name, from: .character)
        savedCharacters.readNames()
    }
    
    @MainActor
    func clear() {
        DefaultStorage.shared.clear(key: .character)
        savedCharacters.readNames()
    }
    
}
