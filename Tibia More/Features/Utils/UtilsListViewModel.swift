//
//  UtilsListViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class UtilsListViewModel {
    
    enum Utils {
        case worlds
        case rashid
        case creatures
        case fansites
        case guilds
        case spells
        case boostedBoss
        case boostedCreature
        case highscores
        case killStatistics
    }
    
    /// The three players with the highest level.
    private(set) var podium: CardState<[HighscoresPlayersModel]> = .loading
    /// `nil` until it loads. The tile works without it, so there is no error to show.
    private(set) var playersOnline: Int?
    
    /// Safe to call every time the screen appears: the services keep the answers for a while.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        async let podium: Void = loadPodium(isRefreshing: isRefreshing)
        async let players: Void = loadPlayersOnline(isRefreshing: isRefreshing)
        
        _ = await (podium, players)
    }
    
    /// When a reload fails, it keeps the players it already has.
    @MainActor
    func loadPodium(isRefreshing: Bool = false) async {
        if case .failed = podium {
            podium = .loading
        }
        
        do {
            let highscores = try await UtilsService.shared.fetchHighscores(isRefreshing: isRefreshing)
            podium = .loaded(Array((highscores.highscoreList ?? []).prefix(3)))
        } catch {
            print("Some error: \(error)")
            if case .loaded = podium { return }
            podium = .failed
        }
    }
    
    @MainActor
    private func loadPlayersOnline(isRefreshing: Bool) async {
        do {
            playersOnline = try await WorldsService.shared.fetch(isRefreshing: isRefreshing).playersOnline
        } catch {
            print("Some error: \(error)")
        }
    }
    
}
