//
//  PartyShareView.swift
//  Tibia More
//

import SwiftUI

/// How much of the party's damage or healing each member did.
struct PartyShareView: View {
    
    private enum Value: CaseIterable {
        case damage
        case healing
        
        var title: LocalizedStringKey {
            return self == .damage ? "Party.Damage" : "Party.Healing"
        }
        
        var keyPath: KeyPath<PartyMember, Int> {
            return self == .damage ? \.damage : \.healing
        }
    }
    
    let hunt: PartyHunt
    
    @State private var value: Value = .damage
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private let colors: [Color] = [.themeRed, .themeGreen, .themeBlue, .themeBrown]
    
    private var columns: [GridItem] {
        let count = min(hunt.members.count, dynamicTypeSize.isAccessibilitySize ? 2 : 4)
        return Array(repeating: GridItem(spacing: 4, alignment: .top), count: count)
    }
    
    private var highestShare: Double {
        return hunt.members.map { hunt.share(of: $0, in: value.keyPath) }.max() ?? 0
    }
    
    var body: some View {
        VStack(spacing: 12) {
            SegmentedChoice(options: Value.allCases, selection: $value) { $0.title }
            
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(hunt.members.indices, id: \.self) { index in
                    banner(for: hunt.members[index], color: colors[index % colors.count])
                }
            }
        }
        .themeCard(padding: 10)
    }
    
    private func banner(for member: PartyMember, color: Color) -> some View {
        let share = hunt.share(of: member, in: value.keyPath)
        let height = highestShare > 0 ? 60 * share / highestShare : 0
        
        return VStack(spacing: 0) {
            BannerShape()
                .fill(color)
                .overlay {
                    BannerShape()
                        .stroke(.themeTrim, lineWidth: 1.5)
                }
                .frame(width: 50, height: 20 + height)
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(.themeTrimDark)
                        .frame(width: 58, height: 5)
                        .offset(y: -2)
                }
                .padding(.top, 4)
                .accessibilityHidden(true)
            
            Text(verbatim: share.formatted(.percent.precision(.fractionLength(0)).locale(.app)))
                .appFont(.bodyBold)
            
            Text(verbatim: member.name)
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
    
}

private struct BannerShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - 10))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        
        return path
    }
}

private struct PartySharePreview: View {
    private let hunt = PartyHunt(members: [
        PartyMember(name: "Kharsek", isLeader: true, loot: 0, supplies: 0, damage: 5_200_000, healing: 900_000),
        PartyMember(name: "Mira Dawnleaf", isLeader: false, loot: 0, supplies: 0, damage: 3_100_000, healing: 4_000_000),
        PartyMember(name: "Old Tobren", isLeader: false, loot: 0, supplies: 0, damage: 6_100_000, healing: 0)
    ], minutes: 90)
    
    var body: some View {
        PartyShareView(hunt: hunt)
            .padding()
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    PartySharePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    PartySharePreview()
        .preferredColorScheme(.dark)
}
