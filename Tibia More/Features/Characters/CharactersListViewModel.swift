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
    
    var characters: [CharacterModel] = []
    var isLoading = false
    
    func checkUserDefaults(isRefreshing: Bool = false) async {
        guard let savedCharacters = DefaultStorage.shared.retrieveArray(key: .character) else {
            return
        }
        
        if self.characters.isEmpty {
            await fetch(characters: savedCharacters)
            return
        }
        
        if self.characters.count != savedCharacters.count {
            self.characters.removeAll()
            await fetch(characters: savedCharacters)
        }
        
        if isRefreshing {
            self.characters.removeAll()
            await fetch(characters: savedCharacters, isRefreshing: true)
        }
    }
    
    private func fetch(characters: [String], isRefreshing: Bool = false) async {
        self.isLoading = true
        
        for character in characters {
            await fetch(name: character, isRefreshing: isRefreshing)
            let players = await playersOnlineFrom(world: self.characters.last?.character.world ?? "", isRefreshing: isRefreshing)
            
            if !players.isEmpty {
                self.characters[self.characters.count - 1].isOnline = players.contains(where: { $0.name == character })
            }
        }
        
        self.isLoading = false
    }
    
    private func fetch(name: String, isRefreshing: Bool) async {
        do {
            let model = try await CharactersService.shared.fetch(name: name, isRefreshing: isRefreshing)
            characters.append(model)
        } catch {
            print("Some error: \(error)")
        }
    }
    
    private func playersOnlineFrom(world name: String, isRefreshing: Bool) async -> [OnlinePlayersModel] {
        do {
            let model = try await WorldsService.shared.fetch(world: name, isRefreshing: isRefreshing)
            return model.onlinePlayers
        } catch {
            print("Some world error: \(error)")
            return []
        }
    }
    
}
