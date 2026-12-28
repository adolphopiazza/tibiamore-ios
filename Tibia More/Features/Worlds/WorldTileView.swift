//
//  WorldTileView.swift
//  Tibia More
//

import SwiftUI

struct WorldTileView: View {
    
    let world: WorldModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 6) {
                Text(verbatim: world.name)
                    .appFont(.sectionTitle)
                    .foregroundStyle(.themeText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true) // Shrinks only when it is too wide
                
                Spacer(minLength: 0)
                
                WorldShield(world: world)
            }
            
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) {
                    players
                    Spacer(minLength: 0)
                    OnlineStatusLabel(isOnline: world.isOnline)
                }
                
                VStack(alignment: .leading, spacing: 1) {
                    players
                    OnlineStatusLabel(isOnline: world.isOnline)
                }
            }
            .padding(.bottom, 1)
            
            Text(world.location.localized)
            Text(verbatim: world.pvpType)
            world.transferText
            world.battleyeText
            
            if world.premiumOnly {
                PremiumOnlyLabel()
            }
            
            Spacer(minLength: 0)
        }
        .appFont(.secondary)
        .foregroundStyle(.themeSecondaryText)
        .multilineTextAlignment(.leading)
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.themeCard, in: .rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
    private var players: some View {
        Text("World.Players \(world.playersOnline)")
            .appFont(.secondaryBold)
            .foregroundStyle(.themeText)
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    LazyVGrid(columns: [GridItem(spacing: 12), GridItem()], spacing: 12) {
        ForEach(WorldsInfoModel.preview.regularWorlds, id: \.name) { world in
            WorldTileView(world: world)
        }
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(.themeBackground)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    LazyVGrid(columns: [GridItem(spacing: 12), GridItem()], spacing: 12) {
        ForEach(WorldsInfoModel.preview.regularWorlds, id: \.name) { world in
            WorldTileView(world: world)
        }
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(.themeBackground)
    .preferredColorScheme(.dark)
}
#endif
