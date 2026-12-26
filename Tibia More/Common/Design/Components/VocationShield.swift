//
//  VocationShield.swift
//  Tibia More
//

import SwiftUI

/// VoiceOver reads the vocation's name. Hide the shield from it when the name is also written beside it.
/// `isSelected` only changes the border, so a picker must also make the selected name bold.
struct VocationShield: View {
    
    /// `nil` is a character that has no vocation yet.
    let vocation: Vocation?
    var width: CGFloat = 54
    var isSelected: Bool = false
    
    var body: some View {
        ZStack {
            ShieldShape()
                .fill(vocation?.color ?? .themeBrown)
            
            ShieldShape()
                .fill(.white.opacity(0.08))
                .mask(alignment: .leading) {
                    Rectangle()
                        .frame(width: width / 2)
                }
            
            ShieldShape()
                .stroke(isSelected ? .themeGold : .themeTrim, lineWidth: width * (isSelected ? 0.07 : 0.04))
            
            icon
                .resizable()
                .scaledToFit()
                .frame(width: width * 0.54, height: width * 0.54)
                .foregroundStyle(.themeCream)
                .offset(y: -width * 0.04)
        }
        .frame(width: width, height: width * ShieldShape.ratio)
        .accessibilityElement()
        .accessibilityLabel(vocation.map { Text(verbatim: $0.name) } ?? Text("None"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    private var icon: Image {
        guard let vocation else { return Image(systemName: .SFImages.person) }
        return Image(vocation.image)
    }
    
}

struct ShieldShape: Shape {
    
    /// Height divided by width.
    static let ratio: CGFloat = 78 / 66
    
    func path(in rect: CGRect) -> Path {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x / 66 * rect.width, y: rect.minY + y / 78 * rect.height)
        }
        
        var path = Path()
        path.move(to: point(3, 4))
        path.addCurve(to: point(33, 3), control1: point(13, 7), control2: point(23, 7))
        path.addCurve(to: point(63, 4), control1: point(43, 7), control2: point(53, 7))
        path.addLine(to: point(63, 40))
        path.addCurve(to: point(33, 75), control1: point(63, 57), control2: point(51, 68))
        path.addCurve(to: point(3, 40), control1: point(15, 68), control2: point(3, 57))
        path.closeSubpath()
        
        return path
    }
    
}

private struct VocationShieldPreview: View {
    var body: some View {
        VStack(spacing: 24) {
            HStack {
                ForEach(Vocation.allCases, id: \.self) { vocation in
                    VocationShield(vocation: vocation)
                }
            }
            
            HStack(spacing: 24) {
                VocationShield(vocation: .knight, width: 118)
                VocationShield(vocation: .monk, isSelected: true)
                VocationShield(vocation: nil)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    VocationShieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    VocationShieldPreview()
        .preferredColorScheme(.dark)
}
