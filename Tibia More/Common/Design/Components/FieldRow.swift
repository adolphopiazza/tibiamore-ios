//
//  FieldRow.swift
//  Tibia More
//

import SwiftUI

/// Puts fields side by side, or one under the other when the text is very large.
struct FieldRow<Content: View>: View {
    
    var spacing: CGFloat = 12
    @ViewBuilder let content: Content
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        layout {
            content
        }
        .fixedSize(horizontal: false, vertical: true) // Fields in a row are as tall as the tallest one
    }
    
    private var layout: AnyLayout {
        if dynamicTypeSize.isAccessibilitySize {
            return AnyLayout(VStackLayout(spacing: spacing))
        }
        
        return AnyLayout(HStackLayout(spacing: spacing))
    }
    
}

private struct FieldRowPreview: View {
    var body: some View {
        FieldRow {
            StepperField(title: "Experience.YourLevel", value: .constant(250), range: 1...500)
            StepperField(title: "Experience.TargetLevel", value: .constant(300), range: 1...500)
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    FieldRowPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    FieldRowPreview()
        .preferredColorScheme(.dark)
}
