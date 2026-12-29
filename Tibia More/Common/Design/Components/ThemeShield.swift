//
//  ThemeShield.swift
//  Tibia More
//

import SwiftUI

/// A shield with an icon. Hide it from VoiceOver or give it a label.
struct ThemeShield: View {
    
    let color: Color
    let icon: Image
    var width: CGFloat = 54
    var isSelected: Bool = false
    
    var body: some View {
        ZStack {
            ShieldShape()
                .fill(color)
            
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

private struct ThemeShieldPreview: View {
    var body: some View {
        HStack(spacing: 24) {
            ThemeShield(color: .themeRed, icon: Image(.pvpSwords))
            ThemeShield(color: .themeBlue, icon: Image(systemName: .SFImages.checkmarkShield), isSelected: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    ThemeShieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ThemeShieldPreview()
        .preferredColorScheme(.dark)
}
