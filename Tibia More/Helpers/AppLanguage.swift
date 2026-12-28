//
//  AppLanguage.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 16/06/24.
//

import Foundation

final class AppLanguage {
    
    static let shared: AppLanguage = AppLanguage()
    
    enum Languages {
        case pt
        case en
    }
    
    var wikiSearchURL: String {
        return getLanguage() == .en ? .TibiaFandom.search : .TibiaWiki.search
    }
    
    var wikiDetailURL: String {
        return getLanguage() == .en ? .TibiaFandom.detail: .TibiaWiki.detail
    }
    
    /// The language that the app is showing, so the wiki always matches its texts.
    func getLanguage() -> Languages {
        let language = Bundle.main.preferredLocalizations.first ?? "en"
        return language.hasPrefix("pt") ? .pt : .en
    }
    
}
