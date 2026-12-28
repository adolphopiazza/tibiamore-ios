//
//  CreaturesDetailViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 15/01/24.
//

import Foundation

@Observable
final class CreaturesDetailViewModel {
    
    private(set) var creature: CardState<SpecificCreatureInfoModel> = .loading
    
    /// `nil` is today's boosted creature.
    private let race: String?
    
    init(race: String?) {
        self.race = race
    }
    
    /// When a reload fails, it keeps the creature it already has, except the boosted one, which may be yesterday's.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        if case .failed = creature {
            creature = .loading
        }
        
        do {
            let service = UtilsService.shared
            let race = if let race { race } else { try await service.fetchCreatures(isRefreshing: isRefreshing).boosted.race }
            
            creature = .loaded(try await service.fetchCreature(race: race, isRefreshing: isRefreshing))
        } catch {
            print("Some error occured on CreaturesDetailViewModel: \(error)")
            if race != nil, case .loaded = creature { return }
            creature = .failed
        }
    }
    
}
