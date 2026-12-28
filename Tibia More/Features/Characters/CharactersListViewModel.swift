//
//  CharactersListViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 17/12/23.
//

import SwiftUI

@Observable
final class CharactersListViewModel {
    
    let viewTitle = "Characters.ViewTitle"
    
    private(set) var characters: [CharacterModel] = []
    private(set) var isLoading = false
    
    /// The saved names that `characters` was loaded from.
    private var loadedNames: [String] = []
    /// Tells a load that a newer one has started, or that the list was cleared.
    private var currentLoad = 0
    
    @MainActor
    func checkUserDefaults(isRefreshing: Bool = false) async {
        let names = DefaultStorage.shared.retrieveArray(key: .character) ?? []
        guard isRefreshing || names != loadedNames else { return }
        
        currentLoad += 1
        let load = currentLoad
        isLoading = true
        
        var loaded: [CharacterModel] = []
        var hasFailed = false
        
        for name in names {
            do {
                loaded.append(try await CharactersService.shared.fetchWithStatus(name: name, isRefreshing: isRefreshing))
            } catch APIErrors.errorOnAPI {
                print("No character with the name \(name)")
            } catch {
                hasFailed = true
                loaded += characters.filter { $0.character.name == name }
            }
            
            guard load == currentLoad else { return }
        }
        
        characters = loaded
        loadedNames = hasFailed ? [] : names // So that the next visit tries again
        isLoading = false
    }
    
    @MainActor
    func clear() {
        DefaultStorage.shared.clear(key: .character)
        currentLoad += 1
        characters = []
        loadedNames = []
        isLoading = false
    }
    
}
