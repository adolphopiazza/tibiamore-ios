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
    
    /// The first one that the player saved. Its level and vocation are where the calculators start.
    private(set) var character: Character?
    
    private var loadedName: String?
    
    /// Makes one request, and only when the first saved character has changed.
    @MainActor
    func loadCharacter() async {
        guard let name = DefaultStorage.shared.retrieveArray(key: .character)?.first else {
            character = nil
            loadedName = nil
            return
        }
        
        guard name != loadedName else { return }
        character = nil
        
        do {
            let info = try await CharactersService.shared.fetch(name: name).character
            loadedName = name
            
            if let level = info.level {
                character = Character(name: info.name ?? name, level: level, vocation: info.vocation.flatMap { Vocation(name: $0) })
            }
        } catch APIErrors.errorOnAPI {
            loadedName = name // The character no longer exists, so don't ask again
        } catch {
            // The calculators also work without a character, so there is nothing to show.
            print("Some error: \(error)")
        }
    }
    
}
