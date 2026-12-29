//
//  MonsterViews.swift
//  Tibia More
//

import SwiftUI

/// A creature or boss in a large arched window, at the top of its screen.
struct MonsterWindow: View {
    
    let name: String
    let imageUrl: String
    let silhouette: ImageResource
    let color: Color
    
    var body: some View {
        ArchedWindow(color: color) {
            VStack(spacing: 8) {
                RemotePicture(url: imageUrl, placeholder: silhouette)
                    .frame(width: 130, height: 130)
                
                Text(verbatim: name)
                    .appFont(.cardTitle)
                    .keepsWordsWhole(in: name)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .frame(maxWidth: 280)
    }
    
}

/// Many creatures or bosses side by side.
struct MonsterGrid<Monster, Tile: View>: View {
    
    let monsters: [Monster]
    let name: KeyPath<Monster, String>
    @ViewBuilder let tile: (Monster) -> Tile
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    private var columns: [GridItem] {
        if horizontalSizeClass == .regular { // As many as fit on iPad
            let width: CGFloat = dynamicTypeSize.isAccessibilitySize ? 300 : dynamicTypeSize >= .xLarge ? 190 : 140
            return [GridItem(.adaptive(minimum: width), spacing: 10)]
        }
        
        let count = dynamicTypeSize.isAccessibilitySize ? 1 : dynamicTypeSize >= .xLarge ? 2 : 3
        return Array(repeating: GridItem(spacing: 10), count: count)
    }
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(monsters, id: name, content: tile)
        }
    }
    
}

struct MonsterTile: View {
    
    let name: String
    let imageUrl: String
    let silhouette: ImageResource
    
    var body: some View {
        VStack(spacing: 6) {
            RemotePicture(url: imageUrl, placeholder: silhouette)
                .frame(width: 56, height: 56)
            
            Text(verbatim: name)
                .appFont(.secondaryBold)
                .multilineTextAlignment(.center)
                .keepsWordsWhole(in: name)
                .frame(maxHeight: .infinity)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 4) // Long names need the room
        .frame(maxWidth: .infinity, minHeight: 122, maxHeight: .infinity)
        .background(.themeCard, in: .rect(cornerRadius: 18))
        .contentShape(.rect(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
    
}

private struct MonsterViewsPreview: View {
    var body: some View {
        VStack(spacing: 20) {
            MonsterWindow(name: "The Fear Feaster", imageUrl: "", silhouette: .boostedBoss, color: .themeRed)
            
            MonsterGrid(monsters: ["Rotworms", "Acolytes Of The Cult", "Demons"], name: \.self) { name in
                MonsterTile(name: name, imageUrl: "", silhouette: .utilsCreature)
            }
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    MonsterViewsPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    MonsterViewsPreview()
        .preferredColorScheme(.dark)
}
