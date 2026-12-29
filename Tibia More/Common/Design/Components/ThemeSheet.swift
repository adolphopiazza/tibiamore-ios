//
//  ThemeSheet.swift
//  Tibia More
//

import SwiftUI

/// A bottom sheet as tall as its content, with a title and a close button. When the content is too long, it scrolls.
struct ThemeSheet<Content: View>: View {
    
    let title: LocalizedStringKey
    var subtitle: Text?
    @ViewBuilder let content: Content
    
    @Environment(\.dismiss) private var dismiss
    @State private var contentHeight: CGFloat = 240
    
    init(title: LocalizedStringKey, subtitle: Text? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header
                content
            }
            .padding(16)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { contentHeight = $0 })
        }
        .scrollBounceBehavior(.basedOnSize)
        .foregroundStyle(.themeText)
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.visible)
        .presentationBackground(.themeBackground)
    }
    
    private var header: some View {
        HStack(alignment: subtitle == nil ? .center : .top) {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(title)
                
                if let subtitle {
                    subtitle
                        .appFont(.secondary)
                        .foregroundStyle(.themeSecondaryText)
                }
            }
            
            Button {
                dismiss()
            } label: {
                Label("App.Close", systemImage: .SFImages.xmark)
                    .labelStyle(.iconOnly)
                    .fontWeight(.semibold)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .foregroundStyle(.themeAccent)
                    .frame(width: 44, height: 44)
                    .background(.themeTile, in: .circle)
            }
        }
        .padding(.top, 8)
        .padding(.leading, 4)
    }
    
}

private struct ThemeSheetPreview: View {
    var body: some View {
        Color.themeBackground
            .sheet(isPresented: .constant(true)) {
                ThemeSheet(title: "Character.Search.Find") {
                    Text(verbatim: "Kharsek")
                        .themeCard()
                }
            }
    }
}

#Preview("Light Mode") {
    ThemeSheetPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ThemeSheetPreview()
        .preferredColorScheme(.dark)
}
