//
//  CharacterDetailsViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class CharacterDetailsViewModel {
    
    private(set) var character: CharacterEntry
    /// The name in the player's list. It can be a former one.
    private(set) var savedName: String?
    
    init(name: String) {
        character = CharacterEntry(name: name)
        savedName = Self.savedName(for: character)
    }
    
    /// Usually without a request, because the screen before has just loaded the same character.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        character.startLoading()
        let result = await CharacterEntry.fetch(name: character.name, isRefreshing: isRefreshing)
        character.update(with: result)
        savedName = Self.savedName(for: character)
    }
    
    @MainActor
    func save() {
        guard savedName == nil else { return }
        
        let names = DefaultStorage.shared.retrieveArray(key: .character) ?? []
        DefaultStorage.shared.save(key: .character, value: names + [character.currentName])
        savedName = character.currentName
    }
    
    @MainActor
    func remove() {
        guard let savedName else { return }
        
        _ = DefaultStorage.shared.removeString(value: savedName, from: .character)
        self.savedName = nil
    }
    
    static func savedName(for character: CharacterEntry) -> String? {
        let names = DefaultStorage.shared.retrieveArray(key: .character) ?? []
        // Players keep the name they saved, even after the character is renamed
        let allNames = [character.currentName, character.name] + (character.model?.character.formerNames ?? [])
        
        return names.first { saved in
            allNames.contains { $0.caseInsensitiveCompare(saved) == .orderedSame }
        }
    }
    
}
