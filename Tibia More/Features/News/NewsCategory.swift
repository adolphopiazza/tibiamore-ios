//
//  NewsCategory.swift
//  Tibia More
//

import SwiftUI

/// The categories that the API returns.
enum NewsCategory: String {
    case development
    case community
    case support
    case technical
    case cipsoft
    
    /// A category that the app doesn't know becomes the general one.
    init(name: String) {
        self = NewsCategory(rawValue: name) ?? .cipsoft
    }
    
    var title: LocalizedStringKey {
        switch self {
        case .development:
            return "News.Category.Development"
        case .community:
            return "News.Category.Community"
        case .support:
            return "News.Category.Support"
        case .technical:
            return "News.Category.Technical"
        case .cipsoft:
            return "News.Category.CipSoft"
        }
    }
    
    var image: ImageResource {
        switch self {
        case .development:
            return .newsDevelopment
        case .community:
            return .newsCommunity
        case .support, .technical, .cipsoft:
            return .newsGeneral
        }
    }
    
    var systemImage: String {
        switch self {
        case .development:
            return .SFImages.hammer
        case .community:
            return .SFImages.person2
        case .support, .technical, .cipsoft:
            return .SFImages.scroll
        }
    }
}

/// The category's artwork, as wide as its container.
struct NewsBanner: View {
    
    let category: NewsCategory
    var height: CGFloat = 132
    
    var body: some View {
        Image(category.image)
            .resizable()
            .scaledToFill()
            .frame(minWidth: 0, maxWidth: .infinity)
            .frame(height: height)
            .clipped()
            .accessibilityHidden(true)
    }
    
}

/// The category and the date in one line, or in two when the text is large.
struct NewsCategoryLabel: View {
    
    let category: NewsCategory
    let date: String
    
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                categoryLabel
                    .fixedSize()
                Spacer(minLength: 12)
                dateLabel
                    .fixedSize()
            }
            
            VStack(alignment: .leading, spacing: 0) {
                categoryLabel
                dateLabel
            }
        }
    }
    
    private var categoryLabel: some View {
        HStack(spacing: 6) {
            Image(systemName: category.systemImage)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 14) // The symbols have different sizes, which would change the card's height
                .accessibilityHidden(true)
            
            Text(category.title)
        }
        .appFont(.secondaryBold)
        .foregroundStyle(.themeGoldText)
    }
    
    private var dateLabel: some View {
        Text(verbatim: date.formatDate(with: .yyyyMMdd))
            .appFont(.secondary)
            .foregroundStyle(.themeSecondaryText)
    }
    
}

private struct NewsCategoryPreview: View {
    var body: some View {
        VStack {
            NewsBanner(category: .development)
            NewsCategoryLabel(category: .development, date: "2026-12-28")
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    NewsCategoryPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NewsCategoryPreview()
        .preferredColorScheme(.dark)
}
