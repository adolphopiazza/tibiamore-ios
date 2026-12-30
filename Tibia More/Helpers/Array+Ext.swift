//
//  Array+Ext.swift
//  Tibia More
//

import Foundation

extension Array {
    
    /// Ignores capitals, accents and the spaces around the search. An empty search finds everything.
    func matching(_ search: String, in name: KeyPath<Element, String>) -> [Element] {
        let search = search.trimmingCharacters(in: .whitespaces)
        guard !search.isEmpty else { return self }
        
        return filter { $0[keyPath: name].localizedStandardContains(search) }
    }
    
}
