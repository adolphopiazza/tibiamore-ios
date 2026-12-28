//
//  Calculator.swift
//  Tibia More
//

import SwiftUI

enum Calculator: CaseIterable {
    case coins
    case experience
    
    var title: String {
        switch self {
        case .coins:
            return "Tibia Coins"
        case .experience:
            return "Calculators.Experience"
        }
    }
    
    var description: String {
        switch self {
        case .coins:
            return "Calculators.Coins.Description"
        case .experience:
            return "Calculators.Experience.Description"
        }
    }
    
    var color: Color {
        switch self {
        case .coins:
            return .themeBrown
        case .experience:
            return .themeGreen
        }
    }
}
