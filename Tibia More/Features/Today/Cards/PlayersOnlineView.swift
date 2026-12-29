//
//  PlayersOnlineView.swift
//  Tibia More
//

import SwiftUI

/// How many players are online, compared with the record.
struct PlayersOnlineView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let worlds: WorldsInfoModel
    
    private var shareOfRecord: Double {
        guard worlds.recordPlayers > 0 else { return 0 }
        return Double(worlds.playersOnline) / Double(worlds.recordPlayers)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            if !dynamicTypeSize.isAccessibilitySize {
                ArcMeter(value: shareOfRecord)
                    .frame(width: 124)
            }
            
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: worlds.playersOnline.formattedNumber)
                    .appFont(.number, size: 36)
                
                Text("Today.PlayersOnline")
                    .appFont(.bodyBold)
                
                Text("Today.Record \(worlds.recordPlayers.formattedNumber) \(worlds.recordDate.formatDate(with: .yyyyMMddTHHmmssZ))")
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
            }
            .multilineTextAlignment(.leading)
        }
        .themeCard()
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
}

private struct PlayersOnlinePreview: View {
    var body: some View {
        PlayersOnlineView(worlds: WorldsInfoModel(playersOnline: 17_377,
                                                  recordPlayers: 64_028,
                                                  recordDate: "2007-11-28T18:26:00Z",
                                                  regularWorlds: []))
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    PlayersOnlinePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    PlayersOnlinePreview()
        .preferredColorScheme(.dark)
}
