//
//  UtilsTileViews.swift
//  Tibia More
//

import SwiftUI

/// The two large tiles, with a drawing.
struct UtilsPictureTile<Detail: View>: View {
    
    let title: LocalizedStringKey
    let color: Color
    let picture: ImageResource
    @ViewBuilder let detail: Detail
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(picture)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(height: 78)
                .accessibilityHidden(true)
            
            Spacer(minLength: 8)
            
            Text(title)
                .appFont(.sectionTitle, size: 26)
            
            detail
                .appFont(.secondary)
        }
        .foregroundStyle(.themeCream)
        .multilineTextAlignment(.leading)
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 156, maxHeight: .infinity, alignment: .leading)
        .background(color, in: .rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
}

/// A tile with an icon beside its name.
struct UtilsTile: View {
    
    let title: LocalizedStringKey
    let icon: Image
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title3) private var iconWidth: CGFloat = 28
    
    /// With large text, a long word doesn't fit beside the icon until the tiles take the whole width.
    private var layout: AnyLayout {
        if dynamicTypeSize >= .xxLarge && !dynamicTypeSize.isAccessibilitySize {
            return AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
        }
        
        return AnyLayout(HStackLayout(spacing: 10))
    }
    
    var body: some View {
        layout {
            icon
                .font(.title2)
                .foregroundStyle(.themeAccent)
                .frame(width: iconWidth)
                .accessibilityHidden(true)
            
            Text(title)
                .appFont(.tileTitle, size: 21)
                .multilineTextAlignment(.leading)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 74, maxHeight: .infinity, alignment: .leading)
        .background(.themeCard, in: .rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
    }
    
}

/// A small arch, for what changes every day.
struct UtilsArch: View {
    
    let title: Text
    let icon: ImageResource
    
    @ScaledMetric(relativeTo: .subheadline) private var iconWidth: CGFloat = 26
    
    var body: some View {
        VStack(spacing: 3) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: iconWidth, height: iconWidth)
                .foregroundStyle(.themeAccent)
                .accessibilityHidden(true)
            
            title
                .appFont(.secondaryBold)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 11)
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, minHeight: 82, maxHeight: .infinity, alignment: .top)
        .background(.themeTile, in: shape)
        .contentShape(shape)
    }
    
    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: 41,
                               bottomLeadingRadius: 14,
                               bottomTrailingRadius: 14,
                               topTrailingRadius: 41)
    }
    
}

private struct UtilsTilePreview: View {
    var body: some View {
        VStack(spacing: 12) {
            FieldRow {
                UtilsPictureTile(title: "TabBar.Worlds", color: .themeBlue, picture: .worldsSkyline) {
                    Text("Utils.PlayersOnline \(17_377.formattedNumber)")
                }
                
                UtilsPictureTile(title: "Creatures", color: .themeGreen, picture: .boostedCreature) {}
            }
            
            FieldRow {
                UtilsTile(title: "Spells", icon: Image(systemName: .SFImages.wand))
                UtilsTile(title: "Kill Statistics", icon: Image(systemName: .SFImages.chartBar))
            }
            
            FieldRow {
                UtilsArch(title: Text(verbatim: "Rashid"), icon: .moneyBag)
                UtilsArch(title: Text("Today.BoostedBoss"), icon: .utilsBoss)
                UtilsArch(title: Text("Today.BoostedCreature"), icon: .utilsCreature)
            }
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    UtilsTilePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    UtilsTilePreview()
        .preferredColorScheme(.dark)
}
