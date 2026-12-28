//
//  SkillGoal.swift
//  Tibia More
//

import Foundation

enum Skill: String, CaseIterable, Codable {
    case magic
    case melee // Sword, axe and club
    case fist
    case distance
    case shielding
    
    /// Where every character starts.
    var lowestLevel: Int {
        return self == .magic ? 0 : 10
    }
}

/// A skill that a character wants to raise. The formulas come from "Formulae" and "Loyalty System" on TibiaWiki.
struct SkillGoal: Codable {
    
    var vocation: Vocation
    var skill: Skill
    /// Both levels are the ones the game shows, with the loyalty bonus included.
    var from: Int
    var to: Int
    /// How much of the current level is already done, from 0 to 100.
    var percentDone: Double = 0
    /// The bonus from loyalty points, from 0 to 50.
    var loyaltyPercent: Double = 0
    
    /// The skill points still needed. For magic, this is the mana to spend.
    var points: Double {
        guard from >= skill.lowestLevel, from < to else { return 0 }
        
        let levels = (from..<to).reduce(0) { $0 + points(forLevel: $1) }
        let done = points(forLevel: from) * min(max(percentDone, 0), 100) / 100
        
        return (levels - done) / (1 + max(loyaltyPercent, 0) / 100)
    }
    
    /// The skill points from this level to the next one.
    private func points(forLevel level: Int) -> Double {
        return firstLevelPoints * pow(growth, Double(level - skill.lowestLevel))
    }
    
    private var firstLevelPoints: Double {
        switch skill {
        case .magic:
            return 1600
        case .melee, .fist:
            return 50
        case .distance:
            return 30
        case .shielding:
            return 100
        }
    }
    
    /// How many times more points each level needs than the one before it.
    private var growth: Double {
        switch (vocation, skill) {
        case (.knight, .magic):
            return 3
        case (.knight, .distance):
            return 1.4
        case (.knight, _):
            return 1.1
            
        case (.paladin, .magic):
            return 1.4
        case (.paladin, .melee), (.paladin, .fist):
            return 1.2
        case (.paladin, _):
            return 1.1
            
        case (.sorcerer, .magic), (.druid, .magic):
            return 1.1
        case (.sorcerer, .melee), (.sorcerer, .distance):
            return 2
        case (.druid, .melee), (.druid, .distance):
            return 1.8
        case (.sorcerer, _), (.druid, _):
            return 1.5
            
        case (.monk, .magic):
            return 1.25
        case (.monk, .melee):
            return 1.4
        case (.monk, .fist):
            return 1.1
        case (.monk, .distance):
            return 1.5
        case (.monk, .shielding):
            return 1.15
        }
    }
    
}
