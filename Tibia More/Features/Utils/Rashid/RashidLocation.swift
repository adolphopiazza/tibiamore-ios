//
//  RashidLocation.swift
//  Tibia More
//

import SwiftUI

/// Where Rashid is on each day. The API doesn't have it, so the app calculates it.
enum RashidLocation: Int {
    case sunday = 1
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    
    /// From Monday to Sunday.
    static let week: [RashidLocation] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
    
    /// Where Rashid is on a given date.
    init(date: Date) {
        self = RashidLocation(rawValue: ServerSave.weekday(at: date)) ?? .sunday
    }
    
    var tomorrow: RashidLocation {
        return RashidLocation(rawValue: rawValue + 1) ?? .sunday
    }
    
    var city: String {
        switch self {
        case .sunday:
            "Carlin"
        case .monday:
            "Svargrond"
        case .tuesday:
            "Liberty Bay"
        case .wednesday:
            "Port Hope"
        case .thursday:
            "Ankrahmun"
        case .friday:
            "Darashia"
        case .saturday:
            "Edron"
        }
    }
    
    var day: LocalizedStringKey {
        switch self {
        case .sunday:
            "Sundays"
        case .monday:
            "Mondays"
        case .tuesday:
            "Tuesdays"
        case .wednesday:
            "Wednesdays"
        case .thursday:
            "Thursdays"
        case .friday:
            "Fridays"
        case .saturday:
            "Saturdays"
        }
    }
}
