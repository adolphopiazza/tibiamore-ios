//
//  CharacterSearchSheetViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class CharacterSearchSheetViewModel {
    
    var characterName: String = "" {
        didSet { error = nil }
    }
    private(set) var isLoading: Bool = false
    private(set) var error: LocalizedStringResource?
    
    var trimmedName: String {
        return characterName.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// The character's name as it is in the game, or `nil` when it wasn't found.
    @MainActor
    func search() async -> String? {
        guard !trimmedName.isEmpty, !isLoading else { return nil }
        
        defer {
            isLoading = false
        }
        
        isLoading = true
        error = nil
        
        do {
            let model = try await CharactersService.shared.fetchWithStatus(name: trimmedName)
            return model.character.name
        } catch APIErrors.errorOnAPI {
            error = LocalizedStringResource("Character.Search.NotFound", locale: .app)
        } catch {
            print("Some error: \(error)")
            self.error = LocalizedStringResource("Today.LoadError", locale: .app)
        }
        
        return nil
    }
    
}
