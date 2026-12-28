//
//  NewsDetailsViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class NewsDetailsViewModel {
    
    struct News {
        let title: String?
        let category: NewsCategory
        let date: String
        let blocks: [NewsBlock]
        
        init(model: NewsDetailInformationModel) {
            let blocks = NewsParser.blocks(from: model.contentHtml)
            
            self.title = model.title
            self.category = NewsCategory(name: model.category)
            self.date = model.date
            self.blocks = blocks.isEmpty ? [.paragraph(AttributedString(model.content))] : blocks
        }
    }
    
    private(set) var news: CardState<News> = .loading
    
    private let newsID: Int
    
    init(newsID: Int) {
        self.newsID = newsID
    }
    
    /// When a reload fails, the news that is already there stays.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        switch news {
        case .loaded where !isRefreshing:
            return // Back from a link
        case .failed:
            news = .loading
        default:
            break
        }
        
        do {
            news = .loaded(News(model: try await NewsService.shared.fetchDetails(with: newsID, isRefreshing: isRefreshing)))
        } catch {
            print("Some error: \(error)")
            if case .loaded = news { return }
            news = .failed
        }
    }
    
}
