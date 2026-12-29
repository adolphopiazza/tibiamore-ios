//
//  CalculatorsViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class CalculatorsViewModel {
    
    struct Character {
        let name: String
        let level: Int
        let vocation: Vocation?
    }
    
    /// The characters that the player saved.
    private(set) var names: [String] = []
    private(set) var selectedName: String?
    private(set) var hasError = false
    
    private var characters: [String: Character] = [:]
    
    /// The calculators start at its level and vocation.
    var character: Character? {
        return selectedName.flatMap { characters[$0] }
    }
    
    /// Safe to call every time the screen appears: the service keeps the answers for a while. Until a new one arrives, the old one stays.
    @MainActor
    func loadCharacter() async {
        names = SavedCharacters.names()
        selectedName = Self.selection(saved: DefaultStorage.shared.retrieveString(key: .calculatorsCharacter), in: names)
        await fetchSelected()
    }
    
    @MainActor
    func select(name: String) async {
        selectedName = name
        DefaultStorage.shared.save(key: .calculatorsCharacter, value: name)
        await fetchSelected()
    }
    
    /// The first character, until the player picks another one or when that one is no longer saved.
    static func selection(saved: String?, in names: [String]) -> String? {
        guard let saved, names.contains(saved) else { return names.first }
        return saved
    }
    
    @MainActor
    private func fetchSelected() async {
        hasError = false
        guard let name = selectedName else { return }
        
        do {
            let info = try await CharactersService.shared.fetch(name: name).character
            characters[name] = info.level.map { level in
                Character(name: info.name ?? name, level: level, vocation: info.vocation.flatMap { Vocation(name: $0) })
            }
        } catch APIErrors.errorOnAPI {
            characters[name] = nil // The character no longer exists
        } catch {
            print("Some error: \(error)")
        }
        
        // The player may have picked another one in the meantime
        if name == selectedName {
            hasError = characters[name] == nil
        }
    }
    
}
