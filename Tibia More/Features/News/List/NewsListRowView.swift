//
//  NewsListRowView.swift
//  Tibia More
//

import SwiftUI

struct NewsListRowView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let news: NewsInformationModel
    
    private var category: NewsCategory {
        return NewsCategory(name: news.category)
    }
    
    var body: some View {
        HStack(spacing: 14) {
            if !dynamicTypeSize.isAccessibilitySize {
                NewsBanner(category: category, height: 72)
                    .frame(width: 72)
                    .clipShape(.rect(cornerRadius: 12))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                NewsCategoryLabel(category: category, date: news.date)
                
                Text(verbatim: news.news)
                    .appFont(.tileTitle)
            }
            .multilineTextAlignment(.leading)
        }
        .themeCard(padding: 12)
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
}

private struct NewsListRowPreview: View {
    var body: some View {
        VStack {
            row(category: "development", title: "Balancing, Fixes and Changes")
            row(category: "community", title: "Happy Holidays")
            row(category: "cipsoft", title: "Price Adjustments for Webshop Products")
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
    
    private func row(category: String, title: String) -> some View {
        NewsListRowView(news: NewsInformationModel(category: category, date: "2026-12-28", id: 1, news: title, type: "news", url: "", urlApi: ""))
    }
}

#Preview("Light Mode") {
    NewsListRowPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NewsListRowPreview()
        .preferredColorScheme(.dark)
}
