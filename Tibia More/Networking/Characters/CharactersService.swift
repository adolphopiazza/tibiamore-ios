//
//  CharactersService.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 16/12/23.
//

import Foundation

final class CharactersService {
    
    static let shared = CharactersService()
    
    init() {}
    
    func fetch(name: String, isRefreshing: Bool = false) async throws -> CharacterModel {
        // Players type names in the search: a "/" or "?" would ask for something else, and other capitals would ask again
        let path = name.lowercased().addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? name
        let endpoint = String.Endpoints.Characters.details + path
        
        do {
            // Also remembers that a character doesn't exist
            let answer = try await ResponseCache.shared.value(for: endpoint, lasting: .minutes(10), isRefreshing: isRefreshing) {
                try await NetworkService<CharactersModel>().fetch(url: endpoint)
            }
            
            guard let character = answer.character else {
                throw APIErrors.errorOnAPI
            }
            
            return character
        } catch {
            print("Some error occured on the characters service: \(error)")
            throw error
        }
    }
    
    /// `isOnline` is `nil` when the world can't be loaded, because then nobody knows.
    func fetchWithStatus(name: String, isRefreshing: Bool = false) async throws -> CharacterModel {
        do {
            var characterInfo = try await fetch(name: name, isRefreshing: isRefreshing)
            
            if let charWorld = characterInfo.character.world {
                let onlinePlayers = await playersOnlineFrom(world: charWorld, isRefreshing: isRefreshing)
                // The API also answers to former names and any capitals, but the world has only the current name
                let currentName = characterInfo.character.name ?? name
                characterInfo.isOnline = onlinePlayers?.contains(where: { $0.name == currentName })
            }
            
            return characterInfo
        } catch {
            print("Some error occured on the characters service: \(error)")
            throw error
        }
    }
    
    private func playersOnlineFrom(world name: String, isRefreshing: Bool) async -> [OnlinePlayersModel]? {
        do {
            let model = try await WorldsService.shared.fetch(world: name, isRefreshing: isRefreshing)
            return model.onlinePlayers ?? []
        } catch {
            print("Some world error: \(error)")
            return nil
        }
    }
    
}
