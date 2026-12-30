//
//  NavigationRoutes.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 09/12/23.
//

import Foundation

enum NavigationRoutes {
    
    enum News: Hashable {
        case all
        case details(of: Int)
        case browser(with: String, title: String)
        
        /// Links to other news open in the app too.
        init(url: URL) {
            if let id = url.tibiaValue("id", subtopic: "newsarchive").flatMap(Int.init) {
                self = .details(of: id)
            } else {
                self = .browser(with: url.absoluteString, title: url.host() ?? "")
            }
        }
    }
    
    enum Characters: Hashable {
        /// After saving a character found in the search, its screen closes.
        case details(of: String, isFromSearch: Bool = false)
    }
    
    enum Calculators: Hashable {
        case go(to: Calculator)
    }
    
    enum Worlds: Hashable {
        case details(of: String)
    }
    
    enum Utils: Hashable {
        case go(to: UtilsListViewModel.Utils)
        case about
        
        enum Rashid: Hashable {
            case items
        }
        
        enum Creatures: Hashable {
            case details(of: String)
            case browser(with: String, title: String)
            
            /// Links to other creatures open in the app too.
            init(url: URL) {
                if let race = url.tibiaValue("race", subtopic: "creatures"), !race.isEmpty {
                    self = .details(of: race)
                } else {
                    self = .browser(with: url.absoluteString, title: url.host() ?? "")
                }
            }
        }
        
        enum Fansites: Hashable {
            case details(of: FansiteModel)
            case browser(with: String, name: String)
        }
        
        enum Guilds: Hashable {
            case details(of: String)
        }
        
        enum About: Hashable {
            case browser(with: String, title: String)
        }
    }
    
    enum Wiki: Hashable {
        case browser(with: String, title: String)
        
        /// A page of the wiki in the app's language.
        static func page(_ title: String) -> Wiki {
            let path = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? title
            return .browser(with: AppLanguage.shared.language.wikiDetailURL + path, title: title)
        }
    }
    
}

private extension URL {
    
    /// A value in the address of a Tibia.com page, such as the `id` of a news. `nil` for other pages and websites.
    func tibiaValue(_ name: String, subtopic: String) -> String? {
        let query = URLComponents(url: self, resolvingAgainstBaseURL: true)?.queryItems ?? []
        let value = { (name: String) in query.first(where: { $0.name == name })?.value }
        
        guard ["tibia.com", "www.tibia.com"].contains(host()), value("subtopic") == subtopic else { return nil }
        return value(name)
    }
    
}
