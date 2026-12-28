//
//  Experience.swift
//  Tibia More
//

import Foundation

/// Experience and levels. The formulas come from "Formulae" and "Party" on TibiaWiki.
enum Experience {
    
    /// The experience a character has when it reaches the level.
    static func total(atLevel level: Int) -> Int {
        return (50 * level * level * level - 300 * level * level + 850 * level - 600) / 3
    }
    
    static func needed(from level: Int, to target: Int) -> Int {
        return max(total(atLevel: target) - total(atLevel: level), 0)
    }
    
    /// `nil` without a speed to calculate with.
    static func hours(for experience: Int, perHour: Int) -> Double? {
        guard perHour > 0 else { return nil }
        return Double(experience) / Double(perHour)
    }
    
    /// The levels that can share experience with this one. In a party, the lowest level must be at least two thirds of the highest.
    static func sharingRange(forLevel level: Int) -> ClosedRange<Int> {
        let lowest = (level * 2 + 2) / 3 // Rounded up
        let highest = level * 3 / 2 // Rounded down
        
        return lowest...highest
    }
    
}
