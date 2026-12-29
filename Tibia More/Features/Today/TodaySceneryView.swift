//
//  TodaySceneryView.swift
//  Tibia More
//

import SwiftUI

/// The castle behind the title, by day in light mode and by night in dark mode.
/// The mountains and hills stretch on iPad. The castle doesn't, and stays over the content's right side.
struct TodaySceneryView: View {
    
    var showsCastle: Bool = true
    /// As wide as the cards below, so that the castle stands above their end.
    var maxWidth: CGFloat = .content
    
    private let size = CGSize(width: 390, height: 216)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.themeSky
                .padding(.top, -1000) // Seen when the player pulls to refresh
            
            wide(.todayMountains)
            
            if showsCastle {
                fixed(.todayCastle)
            }
            
            wide(.todayHills)
            
            if showsCastle {
                fixed(.todayPath)
            }
        }
        .accessibilityHidden(true)
    }
    
    private func wide(_ image: ImageResource) -> some View {
        Image(image)
            .resizable()
            .frame(height: size.height)
    }
    
    private func fixed(_ image: ImageResource) -> some View {
        Image(image)
            .resizable()
            .frame(width: size.width, height: size.height)
            .frame(maxWidth: maxWidth, alignment: .trailing)
    }
    
}

private struct TodaySceneryPreview: View {
    var body: some View {
        TodaySceneryView()
            .frame(height: 216)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    TodaySceneryPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    TodaySceneryPreview()
        .preferredColorScheme(.dark)
}
