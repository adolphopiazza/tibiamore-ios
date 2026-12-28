//
//  Calculator.swift
//  Tibia More
//

import SwiftUI

enum Calculator: CaseIterable {
    case exercise
    case coins
    case party
    case experience
    case offline
    
    var title: String {
        switch self {
        case .coins:
            return "Tibia Coins"
        case .exercise:
            return "Calculators.Exercise"
        case .party:
            return "Calculators.Party"
        case .experience:
            return "Calculators.Experience"
        case .offline:
            return "Calculators.Offline"
        }
    }
    
    var description: String {
        switch self {
        case .coins:
            return "Calculators.Coins.Description"
        case .exercise:
            return "Calculators.Exercise.Description"
        case .party:
            return "Calculators.Party.Description"
        case .experience:
            return "Calculators.Experience.Description"
        case .offline:
            return "Calculators.Offline.Description"
        }
    }
    
    var color: Color {
        switch self {
        case .coins:
            return .themeBrown
        case .exercise:
            return .themeRed
        case .party:
            return .themeBlue
        case .experience:
            return .themeGreen
        case .offline:
            return .themeNight
        }
    }
}
