//
//  OnlineStatusLabel.swift
//  Tibia More
//

import SwiftUI

/// A lit torch for online and an unlit one for offline, always with the word beside it.
struct OnlineStatusLabel: View {
    
    let isOnline: Bool
    
    @ScaledMetric(relativeTo: .subheadline) private var torchHeight: CGFloat = 18
    
    var body: some View {
        HStack(spacing: 4) {
            torch
                .frame(width: torchHeight * 16 / 22, height: torchHeight)
                .accessibilityHidden(true)
            
            Text(isOnline ? "Status.Online" : "Status.Offline")
                .appFont(.secondaryBold)
        }
        .foregroundStyle(isOnline ? .themeOnline : .themeSecondaryText)
    }
    
    @ViewBuilder private var torch: some View {
        if isOnline {
            ZStack {
                Image(.torchHandle)
                    .resizable()
                
                Image(.torchFlame)
                    .resizable()
                    .foregroundStyle(.themeFlame)
            }
        } else {
            Image(.torchUnlit)
                .resizable()
        }
    }
    
}

private struct OnlineStatusLabelPreview: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            OnlineStatusLabel(isOnline: true)
            OnlineStatusLabel(isOnline: false)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeCard)
    }
}

#Preview("Light Mode") {
    OnlineStatusLabelPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    OnlineStatusLabelPreview()
        .preferredColorScheme(.dark)
}
