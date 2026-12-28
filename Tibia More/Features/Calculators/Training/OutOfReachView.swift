//
//  OutOfReachView.swift
//  Tibia More
//

import SwiftUI

/// Takes the place of the result when the goal would take longer than anyone plays.
struct OutOfReachView: View {
    
    let color: Color
    
    var body: some View {
        Text("Training.OutOfReach")
            .appFont(.bodyBold)
            .foregroundStyle(.themeCream)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(color, in: .rect(cornerRadius: 22))
    }
    
}

private struct OutOfReachPreview: View {
    var body: some View {
        OutOfReachView(color: .themeRed)
            .padding()
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    OutOfReachPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    OutOfReachPreview()
        .preferredColorScheme(.dark)
}
