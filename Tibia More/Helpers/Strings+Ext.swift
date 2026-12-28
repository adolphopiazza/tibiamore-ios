//
//  Strings+Ext.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 14/12/23.
//

import SwiftUI

extension String {
    
    enum DateFormats: String {
        case yyyyMM = "yyyy-MM"
        case yyyyMMdd = "yyyy-MM-dd"
        case yyyyMMddTHHmmssZ = "yyyy-MM-dd'T'HH:mm:ss'Z'"
    }
    
    func formatDate(with format: DateFormats) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format.rawValue
        
        if format == .yyyyMMddTHHmmssZ {
            formatter.timeZone = .gmt
        }
        
        guard let date = formatter.date(from: self) else { return self }
        
        formatter.locale = .current
        formatter.timeZone = .current
        
        if format.rawValue.contains("dd") {
            formatter.setLocalizedDateFormatFromTemplate("MMM d, yyyy")
        } else {
            formatter.setLocalizedDateFormatFromTemplate("MMM, yyyy")
        }
        
        return formatter.string(from: date)
    }
    
    var localized: LocalizedStringKey {
        return LocalizedStringKey(self)
    }
    
}

// MARK: - SystemImages
extension String {
    
    struct SFImages {
        static let person3 = "person.3"
        static let globe = "globe"
        static let xmarkIcloud = "xmark.icloud"
        static let infoCircle = "info.circle"
        static let magnifyingglass = "magnifyingglass"
        static let trash = "trash"
        static let chevronRight = "chevron.right"
        static let wand = "wand.and.rays"
        static let book = "book"
        static let xCircleFill = "x.circle.fill"
        static let person = "person"
        static let minus = "minus"
        static let plus = "plus"
        static let arrowUpArrowDown = "arrow.up.arrow.down"
        static let checkmark = "checkmark"
        static let checkmarkCircleFill = "checkmark.circle.fill"
        static let circle = "circle"
        static let chevronDown = "chevron.down"
        static let shield = "shield"
        static let crown = "crown"
        static let docOnDoc = "doc.on.doc"
        static let hourglass = "hourglass"
        static let megaphone = "megaphone"
        static let hammer = "hammer"
        static let person2 = "person.2"
        static let scroll = "scroll"
        static let xmark = "xmark"
        static let playFill = "play.fill"
        static let mapPin = "mappin.and.ellipse"
        static let clock = "clock"
        static let house = "house"
        static let heart = "heart"
        static let trophy = "trophy"
        static let calendar = "calendar"
        static let exclamationmarkTriangle = "exclamationmark.triangle"
        static let star = "star"
        static let starFill = "star.fill"
        static let lock = "lock"
        static let flag = "flag"
        static let chartBar = "chart.bar"
        static let checkmarkShield = "checkmark.shield"
        static let checkmarkCircle = "checkmark.circle"
        static let xmarkCircle = "xmark.circle"
        static let bolt = "bolt"
        static let bubbleLeft = "bubble.left"
    }
    
}
