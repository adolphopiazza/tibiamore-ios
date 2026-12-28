//
//  WorldsListViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 06/01/24.
//

import SwiftUI

@Observable
final class WorldsListViewModel {
    
    let viewTitle: String = "TabBar.Worlds"
    
    var isLoading: Bool = true // The view starts loading as soon as it appears
    var hasError: Bool = false
    var model: WorldsInfoModel?
    
    @MainActor func fetch(isRefreshing: Bool = false) async {
        defer {
            self.isLoading = false
        }
        
        self.isLoading = true
        
        do {
            let result = try await WorldsService.shared.fetch(isRefreshing: isRefreshing)
            self.model = result
            self.hasError = false
        } catch {
            print("some error on worlds list view model: \(error)")
            self.hasError = true
        }
    }
    
}
