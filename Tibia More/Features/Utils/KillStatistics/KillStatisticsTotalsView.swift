//
//  KillStatisticsTotalsView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import SwiftUI

/// All the creatures of a world together.
struct KillStatisticsTotalsView: View {
    
    let totals: KillStatisticsDataModel
    
    var body: some View {
        ThemeSection("Totals") {
            VStack(spacing: 8) {
                FieldRow(spacing: 8) {
                    tile("Statistics.LastDayKilled", value: totals.lastDayKilled, systemImage: .SFImages.trophy)
                    tile("Statistics.LastWeekKilled", value: totals.lastWeekKilled, systemImage: .SFImages.trophy)
                }
                
                FieldRow(spacing: 8) {
                    tile("Statistics.LastDayDied", value: totals.lastDayPlayersKilled, systemImage: .SFImages.person2)
                    tile("Statistics.LastWeekDied", value: totals.lastWeekPlayersKilled, systemImage: .SFImages.person2)
                }
            }
            .themeCard(padding: 12)
        }
    }
    
    private func tile(_ title: LocalizedStringKey, value: Int, systemImage: String) -> some View {
        InfoTile(title: title, value: Text(verbatim: value.formatted()), systemImage: systemImage)
    }
    
}

private struct KillStatisticsTotalsPreview: View {
    var body: some View {
        KillStatisticsTotalsView(totals: KillStatisticsDataModel(lastDayKilled: 2_552_326,
                                                                 lastDayPlayersKilled: 182,
                                                                 lastWeekKilled: 15_110_663,
                                                                 lastWeekPlayersKilled: 1_258,
                                                                 race: nil))
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    KillStatisticsTotalsPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    KillStatisticsTotalsPreview()
        .preferredColorScheme(.dark)
}
