//
//  CreaturesViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 14/01/24.
//

import Foundation

@Observable
final class CreaturesViewModel {
    
    private(set) var creatures: CardState<[CreaturesDetailsModel]> = .loading
    
    /// When a reload fails, it keeps the creatures it already has.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        if case .failed = creatures {
            creatures = .loading
        }
        
        do {
            creatures = .loaded(try await UtilsService.shared.fetchCreatures(isRefreshing: isRefreshing).creatureList)
        } catch {
            print("Some error on CreaturesViewModel: \(error)")
            if case .loaded = creatures { return }
            creatures = .failed
        }
    }
    
}
