//
//  BoostedBossViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/01/24.
//

import Foundation

@Observable
final class BoostedBossViewModel {
    
    private(set) var bosses: CardState<BoostableBossesInfoModel> = .loading
    
    /// Usually without a request, because the Today screen has just loaded the same bosses.
    /// When a reload fails, it doesn't keep the old boss, which may be yesterday's.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        if case .failed = bosses {
            bosses = .loading
        }
        
        do {
            bosses = .loaded(try await UtilsService.shared.fetchBoostableBosses(isRefreshing: isRefreshing))
        } catch {
            print("Some error ocurred on BoostedBossViewModel: \(error)")
            bosses = .failed
        }
    }
    
}
