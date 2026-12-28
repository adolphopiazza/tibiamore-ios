//
//  AppLanguage.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 16/06/24.
//

import Foundation

/// The language of the app. The player can change it inside the app, and everything on the screen follows at once.
///
/// SwiftUI texts follow `locale` through the environment. Dates, numbers and `String(localized:)` don't, so they need `Locale.app` or `Bundle.app`.
@Observable
final class AppLanguage {
    
    static let shared: AppLanguage = AppLanguage()
    
    /// The names of the localizations in the project.
    enum Languages: String, CaseIterable, Codable {
        case en
        case pt = "pt-BR"
        
        /// In the language itself, so that everyone finds their own.
        var name: String {
            switch self {
            case .en:
                return "English"
            case .pt:
                return "Português (Brasil)"
            }
        }
        
        var wikiSearchURL: String {
            return self == .en ? .TibiaFandom.search : .TibiaWiki.search
        }
        
        var wikiDetailURL: String {
            return self == .en ? .TibiaFandom.detail : .TibiaWiki.detail
        }
        
        /// English keeps the phone's region, which decides things such as the order of day and month.
        var locale: Locale {
            switch self {
            case .en:
                let current = Locale.current
                return current.language.languageCode == .english ? current : Locale(identifier: "en_\(current.region?.identifier ?? "US")")
            case .pt:
                return Locale(identifier: "pt_BR")
            }
        }
    }
    
    private(set) var language: Languages
    private(set) var locale: Locale
    
    init() {
        let language = Bundle.main.preferredLocalizations.first.flatMap(Languages.init) ?? .en
        self.language = language
        self.locale = language.locale
    }
    
    /// It is saved where iOS keeps the language chosen for an app in Settings, so both always show the same one.
    @MainActor
    func change(to language: Languages) {
        guard language != self.language else { return }
        
        self.language = language
        self.locale = language.locale
        DefaultStorage.shared.save(key: .languages, value: [language.rawValue])
    }
    
}

extension Locale {
    
    /// For dates and numbers in the app's language.
    static var app: Locale {
        return AppLanguage.shared.locale
    }
    
}

extension Bundle {
    
    /// For `String(localized:bundle:)` in the app's language.
    static var app: Bundle {
        let path = Bundle.main.path(forResource: AppLanguage.shared.language.rawValue, ofType: "lproj")
        return path.flatMap(Bundle.init(path:)) ?? .main
    }
    
}
