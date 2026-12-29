//
//  WorldFacts.swift
//  Tibia More
//

import SwiftUI

/// What the list and the details of a world have in common.
protocol WorldFacts {
    var name: String { get }
    var status: String { get }
    var playersOnline: Int { get }
    var location: String { get }
    var pvpType: String { get }
    var premiumOnly: Bool { get }
    var transferType: String { get }
    var battleyeProtected: Bool { get }
    var battleyeDate: String { get }
}

extension WorldModel: WorldFacts {}
extension SpecificWorldInfoModel: WorldFacts {}

extension WorldFacts {
    
    var isOnline: Bool {
        return status == "online"
    }
    
    /// Only in "Optional PvP" worlds players can't attack each other.
    var isOptionalPvP: Bool {
        return pvpType.hasPrefix("Optional")
    }
    
    var transferText: Text {
        switch transferType {
        case "regular":
            return Text("World.Transfer.Regular")
        case "blocked":
            return Text("World.Transfer.Blocked")
        case "locked":
            return Text("World.Transfer.Locked")
        default:
            return Text(verbatim: transferType)
        }
    }
    
    var battleyeText: Text {
        guard battleyeProtected else { return Text("World.BattlEye.None") }
        guard battleyeDate != "release" else { return Text("World.BattlEye.Release") }
        
        return Text("World.BattlEye \(battleyeDate.formatDate(with: .yyyyMMdd))")
    }
    
}

extension WorldsInfoModel {
    
    /// The five worlds with the most players, the fullest one last.
    var busiest: [WorldModel] {
        return regularWorlds
            .filter { $0.playersOnline > 0 }
            .sorted { $0.playersOnline > $1.playersOnline }
            .prefix(5)
            .reversed()
    }
    
    /// All of them when the search is empty.
    func worlds(matching search: String) -> [WorldModel] {
        let search = search.trimmingCharacters(in: .whitespaces)
        guard !search.isEmpty else { return regularWorlds }
        
        return regularWorlds.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }
    
}

/// A blue shield for optional PvP and a red one with swords for the other types. Write the type beside it.
struct WorldShield: View {
    
    let world: any WorldFacts
    var width: CGFloat = 28
    
    var body: some View {
        ThemeShield(color: world.isOptionalPvP ? .themeBlue : .themeRed,
                    icon: world.isOptionalPvP ? Image(systemName: .SFImages.checkmarkShield) : Image(.pvpSwords),
                    width: width)
            .accessibilityHidden(true)
    }
    
}

struct PremiumOnlyLabel: View {
    var body: some View {
        Label("Premium.Only", systemImage: .SFImages.crown)
            .appFont(.secondaryBold)
            .foregroundStyle(.themeGoldText)
    }
}
