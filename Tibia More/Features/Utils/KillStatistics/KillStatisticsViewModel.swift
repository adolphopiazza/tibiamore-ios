//
//  KillStatisticsViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import Foundation

@Observable
final class KillStatisticsViewModel {
    
    var selectedWorld: String = "Belobra"
    private(set) var worlds: [String] = ["Belobra"]
    private(set) var statistics: CardState<KillStatisticsInfoModel> = .loading
    
    /// The world that `statistics` belongs to.
    private var loadedWorld: String?
    
    @MainActor
    func load(isRefreshing: Bool = false) async {
        async let statistics: Void = loadStatistics(isRefreshing: isRefreshing)
        async let worlds: Void = loadWorlds()
        
        _ = await (statistics, worlds)
    }
    
    @MainActor
    private func loadWorlds() async {
        do {
            worlds = try await WorldsService.shared.fetch().regularWorlds.map(\.name)
        } catch {
            print("Some error occured on fetching worlds on KillStatisticsViewModel: \(error)")
        }
    }
    
    /// When a reload fails, it keeps the statistics it already has.
    @MainActor
    private func loadStatistics(isRefreshing: Bool) async {
        let world = selectedWorld
        
        if loadedWorld != world {
            statistics = .loading
        } else if case .failed = statistics {
            statistics = .loading
        }
        
        loadedWorld = world
        
        do {
            let result = try await UtilsService.shared.fetchKillStatistics(world: world, isRefreshing: isRefreshing)
            guard world == selectedWorld else { return } // Changed while it was loading
            statistics = .loaded(result)
        } catch {
            print("Some error occured on fetching kill statistics on KillStatisticsViewModel: \(error)")
            guard world == selectedWorld else { return }
            if case .loaded = statistics { return }
            statistics = .failed
        }
    }
    
}
