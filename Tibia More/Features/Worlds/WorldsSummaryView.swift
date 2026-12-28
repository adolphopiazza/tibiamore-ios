//
//  WorldsSummaryView.swift
//  Tibia More
//

import SwiftUI

/// All the players online, and the busiest worlds as towers.
struct WorldsSummaryView: View {
    
    let worlds: WorldsInfoModel
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            FieldRow {
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: worlds.playersOnline.formattedNumber)
                        .appFont(.number, size: 34)
                    
                    Text("Today.PlayersOnline")
                        .appFont(.bodyBold)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                
                Text("Today.Record \(worlds.recordPlayers.formattedNumber) \(worlds.recordDate.formatDate(with: .yyyyMMddTHHmmssZ))")
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
                    .multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
                    .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : 140,
                           alignment: dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
            }
            
            if !worlds.busiest.isEmpty {
                Text("Worlds.Busiest")
                    .appFont(.secondaryBold)
                    .foregroundStyle(.themeGoldText)
                    .accessibilityAddTraits(.isHeader)
                
                if dynamicTypeSize.isAccessibilitySize {
                    list
                } else {
                    towers
                }
            }
        }
        .themeCard()
    }
    
    private var towers: some View {
        let highest = worlds.busiest.map(\.playersOnline).max() ?? 1
        
        return HStack(spacing: 0) {
            ForEach(worlds.busiest, id: \.name) { world in
                link(to: world) {
                    VStack(spacing: 0) {
                        VStack(spacing: 0) {
                            Text(verbatim: world.playersOnline.formatted())
                                .appFont(.bodyBold, size: 16)
                            
                            TowerView(height: max(80 * CGFloat(world.playersOnline) / CGFloat(highest), 22))
                        }
                        .frame(maxHeight: .infinity, alignment: .bottom) // Keeps the ground at the same height
                        
                        Rectangle()
                            .fill(.themeGoldText)
                            .frame(height: 2)
                        
                        Text(verbatim: world.name)
                            .appFont(.secondaryBold)
                            .padding(.top, 4)
                            .padding(.horizontal, 2)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, -14) // The lower towers leave space beside the title
    }
    
    /// For very large text, which doesn't fit below a tower. The fullest world comes first.
    private var list: some View {
        ForEach(worlds.busiest.reversed(), id: \.name) { world in
            link(to: world) {
                HStack {
                    Text(verbatim: world.name)
                        .appFont(.bodyBold)
                    
                    Spacer()
                    
                    Text(verbatim: world.playersOnline.formatted())
                        .appFont(.body)
                }
                .frame(minHeight: 44)
            }
        }
    }
    
    private func link(to world: WorldModel, @ViewBuilder label: () -> some View) -> some View {
        NavigationLink(value: NavigationRoutes.Worlds.details(of: world.name)) {
            label()
                .contentShape(.rect)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: world.name))
                .accessibilityValue(Text("World.Players \(world.playersOnline)"))
        }
        .buttonStyle(.plain)
    }
    
}

/// A castle tower with a door, and a window when it is high enough.
private struct TowerView: View {
    
    let height: CGFloat
    
    var body: some View {
        TowerShape()
            .fill(.themeTrimDark)
            .overlay(alignment: .trailing) {
                TowerShape()
                    .fill(.black.opacity(0.15))
                    .mask(alignment: .trailing) {
                        Rectangle()
                            .frame(width: 20)
                    }
            }
            .overlay(alignment: .bottom) {
                opening
                    .frame(width: 7, height: 14)
            }
            .overlay(alignment: .top) {
                if height > 60 {
                    opening
                        .frame(width: 6, height: 11)
                        .padding(.top, 17)
                }
            }
            .frame(width: 40, height: height)
            .accessibilityHidden(true)
    }
    
    private var opening: some View {
        UnevenRoundedRectangle(topLeadingRadius: 3.5, topTrailingRadius: 3.5)
            .fill(.themeCard)
    }
    
}

private struct TowerShape: Shape {
    func path(in rect: CGRect) -> Path {
        let width = rect.width / 5
        
        var path = Path()
        path.addRect(CGRect(x: rect.minX, y: rect.minY + 6, width: rect.width, height: rect.height - 6))
        
        for index in [0, 2, 4] {
            path.addRect(CGRect(x: rect.minX + CGFloat(index) * width, y: rect.minY, width: width, height: 6))
        }
        
        return path
    }
}

#if DEBUG
#Preview("Light Mode") {
    WorldsSummaryView(worlds: .preview)
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    WorldsSummaryView(worlds: .preview)
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.dark)
}
#endif
