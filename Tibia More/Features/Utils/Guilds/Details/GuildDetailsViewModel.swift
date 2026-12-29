//
//  GuildDetailsViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 21/01/24.
//

import Foundation

@Observable
final class GuildDetailsViewModel {
    
    private(set) var guild: CardState<SpecificGuildInfoModel> = .loading
    
    private let name: String
    
    init(name: String) {
        self.name = name
    }
    
    /// When a reload fails, it keeps the guild it already has.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        if case .failed = guild {
            guild = .loading
        }
        
        do {
            guild = .loaded(try await UtilsService.shared.fetchGuild(name: name, isRefreshing: isRefreshing))
        } catch {
            print("Some error occured on GuildDetailsViewModel: \(error)")
            if case .loaded = guild { return }
            guild = .failed
        }
    }
    
}
