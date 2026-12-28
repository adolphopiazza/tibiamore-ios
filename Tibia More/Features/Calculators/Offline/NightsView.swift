//
//  NightsView.swift
//  Tibia More
//

import SwiftUI

/// A moon for each night. Every seventh one is gold, to make the weeks easy to count.
struct NightsView: View {
    
    /// More than this would be too many to count.
    static let mostNights = 78
    
    let count: Int
    
    private let columns = Array(repeating: GridItem(.flexible(minimum: 0), spacing: 1), count: 26)
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(0..<count, id: \.self) { night in
                MoonShape()
                    .fill(night % 7 == 6 ? .themeGold : .themeCream)
                    .aspectRatio(MoonShape.ratio, contentMode: .fit)
                    .frame(maxWidth: 14)
            }
        }
        .padding(.vertical, 4)
        .accessibilityHidden(true)
    }
    
}

private struct MoonShape: Shape {
    
    /// Width divided by height.
    static let ratio: CGFloat = 0.82
    
    func path(in rect: CGRect) -> Path {
        let disc = CGRect(x: rect.minX, y: rect.minY, width: rect.height, height: rect.height)
        return Path(ellipseIn: disc)
            .subtracting(Path(ellipseIn: disc.offsetBy(dx: rect.height * 0.38, dy: -rect.height * 0.06)))
    }
    
}

private struct NightsPreview: View {
    var body: some View {
        NightsView(count: 52)
            .padding()
            .background(.themeNight)
            .padding()
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    NightsPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NightsPreview()
        .preferredColorScheme(.dark)
}
