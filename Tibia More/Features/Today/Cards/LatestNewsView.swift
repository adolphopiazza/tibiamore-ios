//
//  LatestNewsView.swift
//  Tibia More
//

import SwiftUI

/// The longer news, which open on Tibia.com.
struct LatestNewsView: View {
    
    let news: [NewsInformationModel]
    
    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(news, id: \.id) { item in
                    NavigationLink(value: NavigationRoutes.News.browser(with: item.url, title: item.news)) {
                        LatestNewsCardView(news: item)
                    }
                    .buttonStyle(.plain)
                    .containerRelativeFrame(.horizontal) { width, _ in
                        min(width - 14, 344) // Leaves the next one in sight
                    }
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }
    
}

private struct LatestNewsCardView: View {
    
    let news: NewsInformationModel
    
    private var category: NewsCategory {
        return NewsCategory(rawValue: news.category) ?? .cipsoft
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(category.image)
                .resizable()
                .scaledToFill()
                .frame(minWidth: 0, maxWidth: .infinity)
                .frame(height: 132)
                .clipped()
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 4) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline) {
                        categoryLabel
                            .fixedSize()
                        Spacer(minLength: 12)
                        date
                            .fixedSize()
                    }
                    
                    VStack(alignment: .leading, spacing: 0) {
                        categoryLabel
                        date
                    }
                }
                
                Text(verbatim: news.news)
                    .appFont(.cardTitle, size: 28)
                    .lineLimit(2, reservesSpace: true) // So that every card has the same height
                
                HStack(spacing: 6) {
                    Text("News.Row.TibiaWebsite")
                    
                    Image(systemName: .SFImages.arrowUpRight)
                        .accessibilityHidden(true)
                }
                .appFont(.bodyBold)
                .foregroundStyle(.themeCream)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(.themeRed, in: .capsule)
                .padding(.top, 6)
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .background(.themeCard)
        .clipShape(.rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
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
    
    private var date: some View {
        Text(verbatim: news.date.formatDate(with: .yyyyMMdd))
            .appFont(.secondary)
            .foregroundStyle(.themeSecondaryText)
    }
    
}

/// The categories that the API returns.
private enum NewsCategory: String {
    case development
    case community
    case support
    case technical
    case cipsoft
    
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

private struct LatestNewsPreview: View {
    var body: some View {
        LatestNewsView(news: [
            news(id: 1, category: "development", title: "Balancing, Fixes and Changes"),
            news(id: 2, category: "community", title: "Happy Holidays"),
            news(id: 3, category: "cipsoft", title: "Price Adjustments for Webshop Products")
        ])
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
    
    private func news(id: Int, category: String, title: String) -> NewsInformationModel {
        NewsInformationModel(category: category, date: "2026-12-28", id: id, news: title, type: "news", url: "", urlApi: "")
    }
}

#Preview("Light Mode") {
    LatestNewsPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    LatestNewsPreview()
        .preferredColorScheme(.dark)
}
