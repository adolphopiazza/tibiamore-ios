//
//  WikiModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/02/24.
//

import Foundation

struct WikiModel: Decodable {
    let query: WikiSearchModel
}

struct WikiSearchModel: Decodable {
    /// Pages that have the words anywhere.
    let search: [WikiSearchDetailModel]?
    /// Pages with a name that starts with the text.
    let prefixsearch: [WikiSearchDetailModel]?
    
    /// Each page once. The one with exactly this name comes first, and then the ones that start with it, because the wikis don't always do that.
    func pages(for text: String) -> [String] {
        var known = Set<String>()
        let pages = ((prefixsearch ?? []) + (search ?? [])).map(\.title).filter { known.insert($0).inserted }
        
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        let exact = pages.filter { $0.compare(text, options: options) == .orderedSame }
        let others = pages.filter { !exact.contains($0) }
        let starting = others.filter { $0.range(of: text, options: options.union(.anchored)) != nil }
        
        return exact + starting + others.filter { !starting.contains($0) }
    }
}

struct WikiSearchDetailModel: Decodable {
    let title: String
}
