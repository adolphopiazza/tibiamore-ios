//
//  NavigationRoutes.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 09/12/23.
//

import Foundation

enum NavigationRoutes {
    
    enum News: Hashable {
        case details(of: NewsInformationModel)
        case browser(with: String, title: String)
    }
    
    enum Characters: Hashable {
        case search
        case detailsFromSearch(with: CharacterModel)
        case details(with: CharacterModel)
    }
    
    enum Calculators: Hashable {
        case go(to: Calculator)
    }
    
    enum Worlds: Hashable {
        case details(of: String)
        case characterDetails(with: CharacterModel)
    }
    
    enum Utils: Hashable {
        case go(to: UtilsListViewModel.Utils)
        case about
        
        enum Rashid: Hashable {
            case items
        }
        
        enum Creatures: Hashable {
            case details(of: String)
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
        
        enum Highscores: Hashable {
            case characterDetails(with: CharacterModel)
        }
    }
    
    enum Wiki: Hashable {
        case browser(with: String, title: String)
    }
    
}
