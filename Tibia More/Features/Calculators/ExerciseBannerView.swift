//
//  ExerciseBannerView.swift
//  Tibia More
//

import SwiftUI

/// The first calculator on the landing screen, with a training room behind its name.
struct ExerciseBannerView: View {
    
    private let calculator: Calculator = .exercise
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(calculator.title.localized)
                    .appFont(.cardTitle)
                
                Text(calculator.description.localized)
                    .appFont(.secondary)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            if !dynamicTypeSize.isAccessibilitySize {
                Image(.trainingDummy)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 128)
                    .accessibilityHidden(true)
            }
        }
        .foregroundStyle(.themeCream)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(alignment: .trailing) {
            if !dynamicTypeSize.isAccessibilitySize {
                LightShape()
                    .fill(.white.opacity(0.07))
                    .frame(width: 196)
            }
        }
        .background(alignment: .bottom) {
            Ellipse()
                .fill(.black.opacity(0.22))
                .frame(height: 64)
                .padding(.horizontal, -80)
                .offset(y: 34)
        }
        .background(calculator.color)
        .clipShape(.rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
}

/// Light that falls on the dummy from above.
private struct LightShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.2, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.76, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - 8, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        
        return path
    }
}

private struct ExerciseBannerPreview: View {
    var body: some View {
        ExerciseBannerView()
            .padding()
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    ExerciseBannerPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ExerciseBannerPreview()
        .preferredColorScheme(.dark)
}
