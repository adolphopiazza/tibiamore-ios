//
//  GuildsViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 21/01/24.
//

import Foundation

@Observable
final class GuildsViewModel {
    
    var selectedWorld: String = "Belobra"
    private(set) var worlds: [String] = ["Belobra"]
    private(set) var guilds: CardState<[ActiveGuildsModel]> = .loading
    
    /// The world that `guilds` belongs to.
    private var loadedWorld: String?
    
    @MainActor
    func load(isRefreshing: Bool = false) async {
        async let guilds: Void = loadGuilds(isRefreshing: isRefreshing)
        async let worlds: Void = loadWorlds()
        
        _ = await (guilds, worlds)
    }
    
    @MainActor
    private func loadWorlds() async {
        do {
            worlds = try await WorldsService.shared.fetch().regularWorlds.map(\.name)
        } catch {
            print("Some error on GuildsViewModel, fetchWorlds: \(error)")
        }
    }
    
    /// When a reload fails, it keeps the guilds it already has.
    @MainActor
    private func loadGuilds(isRefreshing: Bool) async {
        let world = selectedWorld
        
        if loadedWorld != world {
            guilds = .loading
        } else if case .failed = guilds {
            guilds = .loading
        }
        
        loadedWorld = world
        
        do {
            let result = try await UtilsService.shared.fetchGuilds(of: world, isRefreshing: isRefreshing)
            guard world == selectedWorld else { return } // Changed while it was loading
            guilds = .loaded(result.active ?? [])
        } catch {
            print("Some error on GuildsViewModel, fetchGuilds: \(error)")
            guard world == selectedWorld else { return }
            if case .loaded = guilds { return }
            guilds = .failed
        }
    }
    
}
