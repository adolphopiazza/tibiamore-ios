//
//  WorldCardView.swift
//  Tibia More
//

import SwiftUI

/// How many players are online, over a landscape in the colour of the PvP type.
struct WorldCardView: View {
    
    let world: SpecificWorldInfoModel
    
    var body: some View {
        BannerCard(color: world.isOptionalPvP ? .themeBlue : .themeRed,
                   title: "Players.Online",
                   number: world.playersOnline.formatted()) {
            WorldShield(world: world, width: 118)
        } content: {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: world.name)
                    .appFont(.cardTitle)
                    .accessibilityAddTraits(.isHeader)
                
                ViewThatFits(in: .horizontal) {
                    HStack {
                        pvpType
                        Spacer()
                        OnlineStatusLabel(isOnline: world.isOnline)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        pvpType
                        OnlineStatusLabel(isOnline: world.isOnline)
                    }
                }
                
                if world.premiumOnly {
                    PremiumOnlyLabel()
                }
            }
        }
    }
    
    private var pvpType: some View {
        Text(verbatim: world.pvpType)
            .appFont(.body)
            .foregroundStyle(.themeSecondaryText)
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    WorldCardView(world: .preview)
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    WorldCardView(world: .preview)
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.dark)
}
#endif
