//
//  Vocation.swift
//  Tibia More
//

import SwiftUI

enum Vocation: String, CaseIterable, Codable {
    case knight = "Knight"
    case paladin = "Paladin"
    case sorcerer = "Sorcerer"
    case druid = "Druid"
    case monk = "Monk"
    
    /// Reads the vocation the API returns, promoted or not: both "Knight" and "Elite Knight" are knights. "None" is `nil`.
    init?(name: String) {
        guard let vocation = Vocation.allCases.first(where: { name.contains($0.rawValue) }) else { return nil }
        self = vocation
    }
    
    /// A name from the game, so it isn't translated.
    var name: String {
        return rawValue
    }
    
    var image: ImageResource {
        switch self {
        case .knight:
            return .vocationKnight
        case .paladin:
            return .vocationPaladin
        case .sorcerer:
            return .vocationSorcerer
        case .druid:
            return .vocationDruid
        case .monk:
            return .vocationMonk
        }
    }
    
    var color: Color {
        switch self {
        case .knight:
            return .themeRed
        case .paladin, .druid:
            return .themeGreen
        case .sorcerer:
            return .themeBlue
        case .monk:
            return .themeBrown
        }
    }
}
