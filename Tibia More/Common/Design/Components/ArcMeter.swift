//
//  ArcMeter.swift
//  Tibia More
//

import SwiftUI

/// A half circle that fills from left to right. It is hidden from VoiceOver, so always write the number beside it.
struct ArcMeter: View {
    
    /// From 0 to 1.
    let value: Double
    
    private let lineWidth: CGFloat = 13
    
    var body: some View {
        ZStack {
            HalfCircle()
                .stroke(.themeLine, style: strokeStyle)
            
            if value > 0 {
                HalfCircle()
                    .trim(from: 0, to: min(value, 1))
                    .stroke(.themeGold, style: strokeStyle)
            }
        }
        .padding(lineWidth / 2)
        .aspectRatio(117 / 65, contentMode: .fit)
        .accessibilityHidden(true)
    }
    
    private var strokeStyle: StrokeStyle {
        StrokeStyle(lineWidth: lineWidth, lineCap: .round)
    }
    
}

private struct HalfCircle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(center: CGPoint(x: rect.midX, y: rect.maxY),
                    radius: min(rect.width / 2, rect.height),
                    startAngle: .degrees(180),
                    endAngle: .degrees(0),
                    clockwise: false)
        
        return path
    }
}

private struct ArcMeterPreview: View {
    var body: some View {
        VStack(spacing: 24) {
            ArcMeter(value: 0)
            ArcMeter(value: 0.27)
            ArcMeter(value: 1)
        }
        .frame(width: 132)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeCard)
    }
}

#Preview("Light Mode") {
    ArcMeterPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ArcMeterPreview()
        .preferredColorScheme(.dark)
}
