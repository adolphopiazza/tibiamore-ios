//
//  RashidCardView.swift
//  Tibia More
//

import SwiftUI

/// Rashid's city today and tomorrow, and the route through the week.
struct RashidCardView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let today: RashidViewModel.RashidLocation
    
    var body: some View {
        VStack(spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    todayCity
                    Spacer(minLength: 12)
                    tomorrowCity(alignment: .trailing)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    todayCity
                    tomorrowCity(alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            
            // VoiceOver already reads today and tomorrow, and Rashid's screen has every day
            Group {
                if dynamicTypeSize > .xLarge {
                    RashidDaysView(today: today)
                        .padding(.horizontal, 16)
                } else {
                    RashidRouteView(today: today)
                }
            }
            .accessibilityHidden(true)
        }
        .padding(.vertical, 12)
        .background(.themeCard, in: .rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
    private var todayCity: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "Rashid")
                .appFont(.secondaryBold)
                .foregroundStyle(.themeSecondaryText)
            
            Text(verbatim: today.city)
                .appFont(.cardTitle)
        }
    }
    
    private func tomorrowCity(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text("Today.Tomorrow")
                .appFont(.secondary)
                .foregroundStyle(.themeSecondaryText)
            
            Text(verbatim: today.tomorrow.city)
                .appFont(.bodyBold)
        }
    }
    
}

private struct RashidCardPreview: View {
    var body: some View {
        VStack {
            RashidCardView(today: .monday)
            RashidCardView(today: .thursday)
            RashidCardView(today: .sunday)
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    RashidCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    RashidCardPreview()
        .preferredColorScheme(.dark)
}
