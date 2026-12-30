//
//  Int+Ext.swift
//  Tibia More
//

import Foundation

extension Int {
    
    /// With separators, in the app's language.
    var grouped: String {
        return formatted(.number.locale(.app))
    }
    
    /// Short numbers such as levels have no separators, as in the game.
    var formattedNumber: String {
        return formatted(.number.grouping(self < 10_000 ? .never : .automatic).locale(.app))
    }
    
    /// Gold and experience as players write them: 250 k is 250,000 and 5 kk is 5,000,000.
    var formattedKK: String {
        let style = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0...2)).locale(.app)
        
        if self >= 1_000_000 {
            return (Double(self) / 1_000_000).formatted(style) + "\u{00A0}kk"
        }
        
        if self >= 1_000 {
            return (Double(self) / 1_000).formatted(style) + "\u{00A0}k"
        }
        
        return formattedNumber
    }
    
}
