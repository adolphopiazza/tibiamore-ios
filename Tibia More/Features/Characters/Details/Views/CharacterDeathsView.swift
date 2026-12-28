//
//  CharacterDeathsView.swift
//  Tibia More
//

import SwiftUI

/// The last deaths, from the newest one, along a line.
struct CharacterDeathsView: View {
    
    let deaths: [DeathsModel]
    
    var body: some View {
        if !deaths.isEmpty {
            CharacterSection("Deaths") {
                VStack(spacing: 0) {
                    ForEach(Array(deaths.enumerated()), id: \.offset) { index, death in
                        row(for: death, isLast: index == deaths.count - 1)
                    }
                }
                .themeCard(padding: 14)
            }
        }
    }
    
    private func row(for death: DeathsModel, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Image(.deathSkull)
                    .resizable()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(.themeCream)
                    .frame(width: 36, height: 36)
                    .background(.themeRed, in: .circle)
                
                if !isLast {
                    Rectangle()
                        .fill(.themeLine)
                        .frame(width: 2)
                }
            }
            .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                if let time = death.time {
                    Text(verbatim: time.formatDate(with: .yyyyMMddTHHmmssZ))
                        .appFont(.secondary)
                        .foregroundStyle(.themeSecondaryText)
                }
                
                Text(verbatim: death.reason ?? "")
                    .appFont(.body)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, isLast ? 0 : 16)
        }
        .fixedSize(horizontal: false, vertical: true) // The line is as tall as the text
        .accessibilityElement(children: .combine)
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    CharacterDeathsView(deaths: CharacterModel.preview.deaths ?? [])
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CharacterDeathsView(deaths: CharacterModel.preview.deaths ?? [])
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.dark)
}
#endif
