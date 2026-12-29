//
//  WorldsListViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class WorldsListViewModel {
    
    private(set) var worlds: CardState<WorldsInfoModel> = .loading
    var searchText: String = ""
    
    var isSearching: Bool {
        return !searchText.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    /// Usually without a request, because the Today and Utils screens have just loaded the same worlds.
    /// When a reload fails, it keeps the worlds it already has.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        if case .failed = worlds {
            worlds = .loading
        }
        
        do {
            worlds = .loaded(try await WorldsService.shared.fetch(isRefreshing: isRefreshing))
        } catch {
            print("Some error: \(error)")
            if case .loaded = worlds { return }
            worlds = .failed
        }
    }
    
}
