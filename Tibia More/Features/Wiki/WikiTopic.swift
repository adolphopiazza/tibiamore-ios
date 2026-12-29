//
//  WikiTopic.swift
//  Tibia More
//

import SwiftUI

/// The books in the library. Each one opens a page that lists others.
enum WikiTopic: CaseIterable {
    case quests
    case items
    case huntingPlaces
    case bosses
    case npcs
    case achievements
    
    var title: LocalizedStringKey {
        switch self {
        case .quests:
            return "Wiki.Quests"
        case .items:
            return "Wiki.Items"
        case .huntingPlaces:
            return "Wiki.HuntingPlaces"
        case .bosses:
            return "Wiki.Bosses"
        case .npcs:
            return "Wiki.NPCs"
        case .achievements:
            return "Wiki.Achievements"
        }
    }
    
    var icon: Image {
        switch self {
        case .quests:
            return Image(systemName: .SFImages.scroll)
        case .items:
            return Image(.pvpSwords)
        case .huntingPlaces:
            return Image(systemName: .SFImages.mapPin)
        case .bosses:
            return Image(.utilsBoss)
        case .npcs:
            return Image(systemName: .SFImages.person2)
        case .achievements:
            return Image(systemName: .SFImages.trophy)
        }
    }
    
    var color: Color {
        switch self {
        case .quests, .npcs:
            return .themeRed
        case .items, .achievements:
            return .themeBlue
        case .huntingPlaces:
            return .themeGreen
        case .bosses:
            return .themeBrown
        }
    }
    
    /// The page's name, exactly as each wiki writes it.
    func page(in language: AppLanguage.Languages) -> String {
        switch self {
        case .quests:
            return "Quests"
        case .items:
            return language == .en ? "Items" : "Itens"
        case .huntingPlaces:
            return language == .en ? "Hunting Places" : "Locais de Caça"
        case .bosses:
            return "Bosses"
        case .npcs:
            return "NPCs"
        case .achievements:
            return "Achievements"
        }
    }
    
}
