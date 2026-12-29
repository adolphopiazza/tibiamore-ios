//
//  ExperienceCalculatorViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class ExperienceCalculatorViewModel {
    
    static let highestLevel = 5_000
    
    var level: Int = 250 {
        didSet {
            target = max(target, level + 1)
        }
    }
    var target: Int = 300
    var experiencePerHour: Int = 5_000_000
    var hoursPerDay: Int = 3
    
    let levelRange = 1...(highestLevel - 1)
    let experiencePerHourRange = 1_000...1_000_000_000
    let hoursPerDayRange = 1...24
    
    /// To know whether the player has changed the levels.
    private var start = (level: 250, target: 300)
    
    init(level: Int? = nil) {
        start(at: level)
    }
    
    /// Starts at the level of the player's character, when there is one. It can load after the screen opens, but it doesn't replace what the player typed.
    func start(at newLevel: Int?) {
        guard let newLevel, levelRange.contains(newLevel), (level, target) == start else { return }
        
        level = newLevel
        target = newLevel + 1
        start = (level, target)
    }
    
    var targetRange: ClosedRange<Int> {
        return (level + 1)...ExperienceCalculatorViewModel.highestLevel
    }
    
    var sharingRange: ClosedRange<Int> {
        return Experience.sharingRange(forLevel: level)
    }
    
    var experienceNeeded: Int {
        return Experience.needed(from: level, to: target)
    }
    
    var hours: Double {
        return Experience.hours(for: experienceNeeded, perHour: experiencePerHour) ?? 0
    }
    
    var days: Int {
        return Int((hours / Double(hoursPerDay)).rounded(.up))
    }
    
    var huntingTime: String {
        return Duration.seconds(hours * 3600).formatted(.units(allowed: [.hours, .minutes], width: .narrow).locale(.app))
    }
    
    /// The day the level is reached when the player starts today. `nil` when it is more than 100 years away.
    func finishDate(from today: Date = .now) -> Date? {
        guard days <= 36_500 else { return nil }
        return Calendar.current.date(byAdding: .day, value: max(days - 1, 0), to: today)
    }
    
}
