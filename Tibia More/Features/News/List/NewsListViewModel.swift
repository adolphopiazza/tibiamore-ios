//
//  NewsListViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class NewsListViewModel {
    
    private(set) var news: CardState<[NewsInformationModel]> = .loading
    
    /// Usually without a request, because the Today screen has just loaded the same news.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        if case .failed = news {
            news = .loading
        }
        
        do {
            news = .loaded(try await NewsService.shared.fetch(isRefreshing: isRefreshing))
        } catch {
            print("Some error: \(error)")
            if case .loaded = news { return }
            news = .failed
        }
    }
    
}
