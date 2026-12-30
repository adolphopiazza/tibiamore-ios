//
//  SharingRangeView.swift
//  Tibia More
//

import SwiftUI

/// The levels that can share experience with the player's level.
struct SharingRangeView: View {
    
    let level: Int
    let range: ClosedRange<Int>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Experience.ShareWith \(level.formattedNumber)")
                .appFont(.secondary)
                .foregroundStyle(.themeSecondaryText)
            
            Text("Experience.Levels \(range.lowerBound.formattedNumber) \(range.upperBound.formattedNumber)")
                .appFont(.cardTitle)
            
            line
                .padding(.top, 12)
                .accessibilityHidden(true) // The text above says the same
        }
        .themeCard()
        .accessibilityElement(children: .combine)
    }
    
    /// The level is always at the same place, because the range grows with it.
    private var line: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                Capsule()
                    .fill(.themeLine)
                    .frame(width: 48)
                
                Rectangle()
                    .fill(.themeGold)
                
                Capsule()
                    .fill(.themeLine)
                    .frame(width: 48)
            }
            .frame(height: 6)
            .padding(.bottom, 26)
            
            HStack(alignment: .bottom, spacing: 0) {
                mark(range.lowerBound) {
                    TowerShape()
                        .fill(.themeGoldText)
                        .frame(width: 12, height: 20)
                }
                
                Spacer()
                
                mark(level) {
                    ShieldShape()
                        .fill(.themeGreen)
                        .overlay {
                            ShieldShape()
                                .stroke(.themeTrim, lineWidth: 1.5)
                        }
                        .overlay {
                            Image(.tabCharacters)
                                .resizable()
                                .frame(width: 22, height: 22)
                                .foregroundStyle(.themeCream)
                                .offset(y: -2)
                        }
                        .frame(width: 40, height: 40 * ShieldShape.ratio)
                }
                
                Spacer()
                Spacer()
                
                mark(range.upperBound) {
                    TowerShape()
                        .fill(.themeGoldText)
                        .frame(width: 12, height: 28)
                }
            }
            .padding(.horizontal, 16)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
    
    private func mark(_ level: Int, @ViewBuilder picture: () -> some View) -> some View {
        VStack(spacing: 4) {
            picture()
            
            Text(verbatim: level.formattedNumber)
                .appFont(.bodyBold)
                .lineLimit(1)
                .frame(height: 22)
        }
        .frame(width: 64)
    }
    
}

private struct TowerShape: Shape {
    func path(in rect: CGRect) -> Path {
        let notch = CGRect(x: rect.minX + rect.width / 3, y: rect.minY, width: rect.width / 3, height: rect.width / 3)
        return Path(rect).subtracting(Path(notch))
    }
}

private struct SharingRangePreview: View {
    var body: some View {
        VStack {
            SharingRangeView(level: 8, range: 6...12)
            SharingRangeView(level: 1_808, range: 1_206...2_712)
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    SharingRangePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    SharingRangePreview()
        .preferredColorScheme(.dark)
}
