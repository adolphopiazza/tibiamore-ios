//
//  CoinPile.swift
//  Tibia More
//

import SwiftUI

/// A pile of gold coins. It is only decoration, so VoiceOver skips it.
struct CoinPile: View {
    
    let count: Int
    var width: CGFloat = 40
    
    private let coinHeight: CGFloat = 6
    
    var body: some View {
        Canvas { context, size in
            let top = CGSize(width: width, height: width * 0.36)
            
            for index in 0..<count {
                let y = size.height - top.height - CGFloat(index + 1) * coinHeight
                let face = CGRect(origin: CGPoint(x: 0, y: y), size: top)
                
                var side = Path(CGRect(x: 0, y: face.midY, width: width, height: coinHeight - 1))
                side.addEllipse(in: face.offsetBy(dx: 0, dy: coinHeight - 1))
                
                context.fill(side, with: .color(.themeTrimDark))
                context.fill(Path(ellipseIn: face), with: .color(.themeTrim))
                context.stroke(Path(ellipseIn: face.insetBy(dx: width * 0.19, dy: top.height * 0.22)),
                               with: .color(.themeTrimDark),
                               lineWidth: 1.2)
            }
        }
        .frame(width: width, height: CGFloat(count) * coinHeight + width * 0.36)
        .accessibilityHidden(true)
    }
    
}

/// Three piles together, for the Tibia Coins calculator.
struct CoinPiles: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            CoinPile(count: 2, width: 26)
            CoinPile(count: 7, width: 26)
            CoinPile(count: 5, width: 26)
        }
    }
}

private struct CoinPilePreview: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 24) {
            CoinPile(count: 2)
            CoinPile(count: 14)
            CoinPiles()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeCard)
    }
}

#Preview("Light Mode") {
    CoinPilePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CoinPilePreview()
        .preferredColorScheme(.dark)
}
