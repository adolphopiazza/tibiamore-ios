//
//  RemotePicture.swift
//  Tibia More
//

import SwiftUI

/// A picture from the internet. The placeholder shows until it loads, or instead of it.
/// VoiceOver skips it, so always write the name beside it.
struct RemotePicture: View {
    
    let url: String?
    let placeholder: ImageResource
    
    var body: some View {
        AsyncImage(url: URL(string: url ?? "")) { image in
            image
                .resizable()
        } placeholder: {
            Image(placeholder)
                .resizable()
        }
        .scaledToFit()
        .foregroundStyle(.themeSecondaryText)
        .accessibilityHidden(true)
    }
    
}

private struct RemotePicturePreview: View {
    var body: some View {
        HStack(spacing: 24) {
            RemotePicture(url: nil, placeholder: .utilsBoss)
            RemotePicture(url: nil, placeholder: .guilddefault)
        }
        .frame(height: 64)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeCard)
    }
}

#Preview("Light Mode") {
    RemotePicturePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    RemotePicturePreview()
        .preferredColorScheme(.dark)
}
