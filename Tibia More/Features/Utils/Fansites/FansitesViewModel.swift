//
//  FansitesViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import Foundation

@Observable
final class FansitesViewModel {
    
    private(set) var fansites: CardState<FansitesInfoModel> = .loading
    
    /// When a reload fails, it keeps the fansites it already has.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        if case .failed = fansites {
            fansites = .loading
        }
        
        do {
            fansites = .loaded(try await UtilsService.shared.fetchFansites(isRefreshing: isRefreshing))
        } catch {
            print("Some error occured on FansitesViewModel: \(error)")
            if case .loaded = fansites { return }
            fansites = .failed
        }
    }
    
}
