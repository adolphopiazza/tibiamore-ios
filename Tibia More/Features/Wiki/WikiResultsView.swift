//
//  WikiResultsView.swift
//  Tibia More
//

import SwiftUI

/// The best page on an open book, and the others below.
struct WikiResultsView: View {
    
    let pages: [String]
    let open: (String) -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private let colors: [Color] = [.themeBlue, .themeGreen, .themeBrown, .themeRed]
    
    private var columns: [GridItem] {
        return Array(repeating: GridItem(spacing: 10), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }
    
    var body: some View {
        if let best = pages.first {
            VStack(spacing: 20) {
                Button {
                    open(best)
                } label: {
                    WikiOpenBookView(page: best)
                }
                .buttonStyle(.plain)
                
                if pages.count > 1 {
                    ThemeSection("Wiki.MorePages") {
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(Array(pages.dropFirst().enumerated()), id: \.element) { index, page in
                                Button {
                                    open(page)
                                } label: {
                                    tile(page, color: colors[index % colors.count])
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        } else {
            NoResultsView()
        }
    }
    
    /// The colour is only the book's spine. It doesn't mean anything.
    private func tile(_ page: String, color: Color) -> some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 5, bottomLeadingRadius: 5, bottomTrailingRadius: 16, topTrailingRadius: 16)
        
        return HStack(spacing: 6) {
            Text(verbatim: page)
                .appFont(.tileTitle, size: 20)
                .multilineTextAlignment(.leading)
                .keepsWordsWhole(in: page)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Image(systemName: .SFImages.chevronRight)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.themeAccent)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 10)
        .padding(.leading, 22)
        .padding(.trailing, 10)
        .frame(maxWidth: .infinity, minHeight: 74, maxHeight: .infinity)
        .background(alignment: .leading) {
            color
                .frame(width: 9)
        }
        .background(.themeCard)
        .clipShape(shape)
        .contentShape(shape)
    }
    
}

private struct WikiOpenBookView: View {
    
    let page: String
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        HStack(spacing: 0) {
            // With very large text, the name needs both pages
            if !dynamicTypeSize.isAccessibilitySize {
                Image(systemName: .SFImages.book)
                    .font(.system(size: 42))
                    .foregroundStyle(.themeRed)
                    .frame(width: 100, height: 100)
                    .overlay {
                        Circle()
                            .strokeBorder(.themeTrimDark.opacity(0.6), lineWidth: 2)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Wiki.BestMatch")
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
                
                Text(verbatim: page)
                    .appFont(.cardTitle)
                    .keepsWordsWhole(in: page)
                
                Text("Wiki.OpenPage")
                    .appFont(.bodyBold)
                    .foregroundStyle(.themeCream)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.themeRed, in: .capsule)
                    .padding(.top, 8)
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(.themeText)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 22)
        .frame(minHeight: 180)
        .background {
            if dynamicTypeSize.isAccessibilitySize {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.themeCream)
            } else {
                BookPagesShape()
                    .fill(.themeCream)
                    .overlay {
                        Rectangle()
                            .fill(.themeTrimDark.opacity(0.6))
                            .frame(width: 2)
                            .padding(.top, BookPagesShape.curve)
                    }
            }
        }
        .environment(\.colorScheme, .light) // Paper is light in dark mode too
        .padding(14)
        .background(.themeRed, in: .rect(cornerRadius: 22))
        .contentShape(.rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }
    
}

/// Two pages that curve down to the middle of the book.
private struct BookPagesShape: Shape {
    
    static let curve: CGFloat = 12
    
    func path(in rect: CGRect) -> Path {
        let curve = Self.curve
        let near = rect.width * 0.1
        let far = rect.width * 0.2
        
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + 4))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY + curve),
                      control1: CGPoint(x: rect.minX + far, y: rect.minY - 4),
                      control2: CGPoint(x: rect.midX - near, y: rect.minY))
        path.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + 4),
                      control1: CGPoint(x: rect.midX + near, y: rect.minY),
                      control2: CGPoint(x: rect.maxX - far, y: rect.minY - 4))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 8))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY),
                      control1: CGPoint(x: rect.maxX - far, y: rect.maxY - 16),
                      control2: CGPoint(x: rect.midX + near, y: rect.maxY - curve))
        path.addCurve(to: CGPoint(x: rect.minX, y: rect.maxY - 8),
                      control1: CGPoint(x: rect.midX - near, y: rect.maxY - curve),
                      control2: CGPoint(x: rect.minX + far, y: rect.maxY - 16))
        path.closeSubpath()
        return path
    }
    
}

private struct WikiResultsPreview: View {
    var body: some View {
        ScrollView {
            WikiResultsView(pages: ["Necromancer", "Demon", "Demon Helmet", "Demon Shield", "Demon Outcast", "No Rest for the Wicked Quest/Spoiler"]) { _ in }
                .padding()
        }
        .foregroundStyle(.themeText)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    WikiResultsPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    WikiResultsPreview()
        .preferredColorScheme(.dark)
}
