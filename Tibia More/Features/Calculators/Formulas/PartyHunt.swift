//
//  PartyHunt.swift
//  Tibia More
//

import Foundation

struct PartyMember: Hashable {
    let name: String
    let isLeader: Bool
    let loot: Int
    let supplies: Int
    let damage: Int
    let healing: Int
    
    var balance: Int {
        return loot - supplies
    }
}

/// A hunt read from the text that "Copy to Clipboard" gives in the game's Party Hunt Analyser.
struct PartyHunt {
    
    let members: [PartyMember]
    /// How long the hunt took, if the text says it.
    let minutes: Int?
    
    func total(_ value: KeyPath<PartyMember, Int>) -> Int {
        return members.reduce(0) { $0 + $1[keyPath: value] }
    }
    
    /// Between 0 and 1, such as the part of the party's damage that one member did.
    func share(of member: PartyMember, in value: KeyPath<PartyMember, Int>) -> Double {
        let total = total(value)
        guard total > 0 else { return 0 }
        
        return Double(member[keyPath: value]) / Double(total)
    }
    
}

// MARK: - Reading the text
extension PartyHunt {
    
    /// `nil` when the text isn't a party hunt or a part of it is missing. Splitting an incomplete hunt would send gold to the wrong people.
    ///
    /// The game indents the values of each member, but chat apps can remove that, so the reader doesn't need it.
    init?(text: String) {
        var minutes: Int?
        var blocks: [(name: String, values: [String: Int])] = []
        
        for line in text.split(whereSeparator: \.isNewline) {
            let line = line.trimmingCharacters(in: .whitespaces)
            guard !line.isEmpty else { continue }
            
            // Only the lines with names have no colon.
            guard let colon = line.firstIndex(of: ":") else {
                blocks.append((line, [:]))
                continue
            }
            
            let key = String(line[..<colon])
            let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            
            if key == "Session" {
                minutes = PartyHunt.minutes(from: value)
            } else if !blocks.isEmpty, PartyHunt.memberKeys.contains(key) {
                guard let number = Int(value.replacingOccurrences(of: ",", with: "")),
                      (0..<1_000_000_000_000).contains(number) else { return nil }
                blocks[blocks.count - 1].values[key] = number
            }
        }
        
        let members = blocks.compactMap { PartyMember(name: $0.name, values: $0.values) }
        guard !members.isEmpty, members.count == blocks.count else { return nil }
        
        self.members = members
        self.minutes = minutes
    }
    
    private static let memberKeys: Set<String> = ["Loot", "Supplies", "Damage", "Healing"]
    
    /// Reads a time such as "01:28h".
    private static func minutes(from text: String) -> Int? {
        let parts = text.replacingOccurrences(of: "h", with: "").split(separator: ":").map { Int($0) }
        guard parts.count == 2, let hours = parts[0], let minutes = parts[1] else { return nil }
        
        return hours * 60 + minutes
    }
    
}

private extension PartyMember {
    init?(name: String, values: [String: Int]) {
        guard let loot = values["Loot"],
              let supplies = values["Supplies"],
              let damage = values["Damage"],
              let healing = values["Healing"] else { return nil }
        
        let leaderMark = " (Leader)"
        let isLeader = name.hasSuffix(leaderMark)
        
        self.init(name: isLeader ? String(name.dropLast(leaderMark.count)) : name,
                  isLeader: isLeader,
                  loot: loot,
                  supplies: supplies,
                  damage: damage,
                  healing: healing)
    }
}
