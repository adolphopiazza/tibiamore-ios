//
//  ArchedWindow.swift
//  Tibia More
//

import SwiftUI

/// A coloured window with a round top and a gold line, used for the boosted boss and creature. Text inside is cream.
struct ArchedWindow<Content: View>: View {
    
    let color: Color
    @ViewBuilder let content: Content
    
    var body: some View {
        content
            .foregroundStyle(.themeCream)
            .multilineTextAlignment(.center)
            .padding(.top, 24)
            .padding([.horizontal, .bottom], 16)
            .frame(maxWidth: .infinity, minHeight: 172)
            .background {
                ArchShape()
                    .fill(color)
                    .overlay {
                        ArchShape()
                            .inset(by: 6)
                            .strokeBorder(.themeTrim.opacity(0.75), lineWidth: 1.5)
                    }
            }
    }
    
}

struct ArchShape: InsettableShape {
    
    var insetAmount: CGFloat = 0
    
    func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let top = min(rect.width / 2, rect.height)
        let bottom = max(min(18 - insetAmount, rect.height - top), 0)
        
        return UnevenRoundedRectangle(topLeadingRadius: top,
                                      bottomLeadingRadius: bottom,
                                      bottomTrailingRadius: bottom,
                                      topTrailingRadius: top,
                                      style: .circular)
        .path(in: rect)
    }
    
    func inset(by amount: CGFloat) -> ArchShape {
        ArchShape(insetAmount: insetAmount + amount)
    }
    
}

private struct ArchedWindowPreview: View {
    var body: some View {
        HStack(spacing: 12) {
            window(title: "Boosted Boss", name: "The Fear Feaster", color: .themeRed)
            window(title: "Boosted Creature", name: "Orc Warrior", color: .themeGreen)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
    
    private func window(title: LocalizedStringKey, name: String, color: Color) -> some View {
        ArchedWindow(color: color) {
            VStack(spacing: 0) {
                Spacer(minLength: 64)
                
                Text(title)
                    .appFont(.secondary)
                
                Text(verbatim: name)
                    .appFont(.tileTitle)
            }
        }
    }
}

#Preview("Light Mode") {
    ArchedWindowPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ArchedWindowPreview()
        .preferredColorScheme(.dark)
}
