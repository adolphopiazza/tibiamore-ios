//
//  WorldsDetailsViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class WorldsDetailsViewModel {
    
    private(set) var world: CardState<SpecificWorldInfoModel> = .loading
    
    private let name: String
    
    init(name: String) {
        self.name = name
    }
    
    /// When a reload fails, it keeps the world it already has.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        if case .failed = world {
            world = .loading
        }
        
        do {
            world = .loaded(try await WorldsService.shared.fetch(world: name, isRefreshing: isRefreshing))
        } catch {
            print("Some error: \(error)")
            if case .loaded = world { return }
            world = .failed
        }
    }
    
}
