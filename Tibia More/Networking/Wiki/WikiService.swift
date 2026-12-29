//
//  WikiService.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/02/24.
//

import Foundation

final class WikiService {
    
    static let shared: WikiService = WikiService()
    
    init() {}
    
    /// The names of the pages found, with the best one first.
    func fetch(text: String, in language: AppLanguage.Languages) async throws -> [String] {
        let service = NetworkService<WikiModel>()
        let query = searchQuery(for: text, in: language)
        
        do {
            let result = try await service.fetch(baseURL: language.wikiSearchURL, url: query)
            return result.query.pages(for: text)
        } catch {
            print("Some error occurred in fetch on WikiService: \(error)")
            throw error
        }
    }
    
    /// The Portuguese wiki's search only finds whole words, so there it also asks for names that start with the text.
    /// The English one finds parts of words by itself.
    func searchQuery(for text: String, in language: AppLanguage.Languages) -> String {
        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "action", value: "query"),
            URLQueryItem(name: "format", value: "json"),
            URLQueryItem(name: "list", value: language == .en ? "search" : "search|prefixsearch"),
            URLQueryItem(name: "srsearch", value: text),
            URLQueryItem(name: "srlimit", value: "20")
        ]
        
        if language == .pt {
            components.queryItems?.append(URLQueryItem(name: "pssearch", value: text))
        }
        
        // URLComponents leaves the plus sign alone, and servers read it as a space
        return (components.percentEncodedQuery ?? "").replacingOccurrences(of: "+", with: "%2B")
    }
}
