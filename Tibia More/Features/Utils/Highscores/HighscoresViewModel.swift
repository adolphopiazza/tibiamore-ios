//
//  HighscoresViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import Foundation

@Observable
final class HighscoresViewModel {
    
    struct Filter: Equatable {
        var world: String = HighscoresViewModel.allWorlds
        var category: HighscoresCategories = .experience
        var vocation: HighscoresVocations = .all
    }
    
    static let allWorlds: String = "All"
    
    var filter = Filter()
    private(set) var worlds: [String] = [HighscoresViewModel.allWorlds]
    private(set) var players: CardState<[HighscoresPlayersModel]> = .loading
    
    /// What `players` belongs to.
    private var loadedFilter: Filter?
    
    @MainActor
    func load(isRefreshing: Bool = false) async {
        async let players: Void = loadPlayers(isRefreshing: isRefreshing)
        async let worlds: Void = loadWorlds()
        
        _ = await (players, worlds)
    }
    
    /// Without the worlds, the highscores of all of them still work.
    @MainActor
    private func loadWorlds() async {
        do {
            worlds = [Self.allWorlds] + (try await WorldsService.shared.fetch().regularWorlds.map(\.name))
        } catch {
            print("Some error on fetching worlds on HighscoresViewModel: \(error)")
        }
    }
    
    /// When a reload fails, it keeps the players it already has.
    @MainActor
    private func loadPlayers(isRefreshing: Bool) async {
        let filter = filter
        
        if loadedFilter != filter {
            players = .loading
        } else if case .failed = players {
            players = .loading
        }
        
        loadedFilter = filter
        
        do {
            let result = try await UtilsService.shared.fetchHighscores(world: filter.world,
                                                                       category: filter.category,
                                                                       vocation: filter.vocation,
                                                                       isRefreshing: isRefreshing)
            guard filter == self.filter else { return } // Changed while it was loading
            players = .loaded(result.highscoreList ?? [])
        } catch {
            print("Some error fetching highscores on HighscoresViewModel: \(error)")
            guard filter == self.filter else { return }
            if case .loaded = players { return }
            players = .failed
        }
    }
    
}
