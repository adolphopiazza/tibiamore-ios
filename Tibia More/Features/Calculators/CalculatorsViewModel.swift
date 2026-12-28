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
    private var missingNames: Set<String> = []
    
    /// The calculators start at its level and vocation.
    var character: Character? {
        return selectedName.flatMap { characters[$0] }
    }
    
    /// Makes one request, and only when the selected character isn't loaded yet.
    @MainActor
    func loadCharacter() async {
        names = DefaultStorage.shared.retrieveArray(key: .character) ?? []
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
        guard let name = selectedName, characters[name] == nil else { return }
        
        guard !missingNames.contains(name) else {
            hasError = true
            return
        }
        
        do {
            let info = try await CharactersService.shared.fetch(name: name).character
            
            if let level = info.level {
                characters[name] = Character(name: info.name ?? name, level: level, vocation: info.vocation.flatMap { Vocation(name: $0) })
            } else {
                missingNames.insert(name)
            }
        } catch APIErrors.errorOnAPI {
            missingNames.insert(name) // The character no longer exists, so don't ask again
        } catch {
            print("Some error: \(error)")
        }
        
        // The player may have picked another one in the meantime
        if name == selectedName {
            hasError = characters[name] == nil
        }
    }
    
}
