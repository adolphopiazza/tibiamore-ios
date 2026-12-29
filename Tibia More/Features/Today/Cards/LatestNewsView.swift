//
//  LatestNewsView.swift
//  Tibia More
//

import SwiftUI

/// The most recent of the longer news.
struct LatestNewsView: View {
    
    let news: [NewsInformationModel]
    
    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(news, id: \.id) { item in
                    NavigationLink(value: NavigationRoutes.News.details(of: item.id)) {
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
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private var category: NewsCategory {
        return NewsCategory(name: news.category)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            NewsBanner(category: category)
            
            VStack(alignment: .leading, spacing: 4) {
                NewsCategoryLabel(category: category, date: news.date)
                
                Text(verbatim: news.news)
                    .appFont(.cardTitle, size: 28)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 2, reservesSpace: true) // So that every card has the same height
                
                HStack(spacing: 6) {
                    Text("News.ReadMore")
                    
                    Image(systemName: .SFImages.chevronRight)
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
