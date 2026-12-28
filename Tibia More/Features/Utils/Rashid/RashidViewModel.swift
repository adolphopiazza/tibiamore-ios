//
//  RashidViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 14/01/24.
//

import SwiftUI

@Observable
final class RashidViewModel {
    
    enum RashidLocation: Int, CaseIterable {
        case sunday = 1
        case monday
        case tuesday
        case wednesday
        case thursday
        case friday
        case saturday
        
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
    
    let viewTitle: String = "Rashid"
    var isLoading: Bool = false
    var isShowingInfo: Bool = false
    var hasError: Bool = false
    var rashidCity: String = ""
    var rashidItems: [RashidModel] = []
    
    let rashidLocations: [RashidLocation] = RashidLocation.allCases
    
    init() {
        getRashidLocation()
    }
    
    var opacity: Double {
        if isLoading {
            return 0
        }
        
        if hasError && !isLoading {
            return 0
        }
        
        return 1
    }
    
    private func getRashidLocation() {
        rashidCity = RashidLocation(date: .now).city
    }
    
}
