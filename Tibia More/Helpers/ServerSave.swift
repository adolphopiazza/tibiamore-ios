//
//  ServerSave.swift
//  Tibia More
//

import Foundation

/// The game restarts every day at 10:00 in Berlin. That is when the day changes in Tibia, with new boosted monsters and Rashid in another city.
enum ServerSave {
    
    private static let hour = 10
    
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .gmt
        return calendar
    }()
    
    static func next(after date: Date) -> Date {
        return calendar.nextDate(after: date, matching: DateComponents(hour: hour, minute: 0, second: 0), matchingPolicy: .nextTime) ?? date
    }
    
    /// The day of the week in the game, from 1 for Sunday to 7 for Saturday. Before the server save it is still the day before.
    static func weekday(at date: Date) -> Int {
        let weekday = calendar.component(.weekday, from: date)
        guard calendar.component(.hour, from: date) < hour else { return weekday }
        return weekday == 1 ? 7 : weekday - 1
    }
    
}
