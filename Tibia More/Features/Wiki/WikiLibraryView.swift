//
//  WikiLibraryView.swift
//  Tibia More
//

import SwiftUI

/// Books on wooden shelves. Each book opens a page of the wiki.
struct WikiLibraryView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private var shelves: [[WikiTopic]] {
        let count = dynamicTypeSize.isAccessibilitySize ? 1 : dynamicTypeSize >= .xLarge ? 2 : 3
        let topics = WikiTopic.allCases
        
        return stride(from: 0, to: topics.count, by: count).map { start in
            Array(topics[start..<min(start + count, topics.count)])
        }
    }
    
    var body: some View {
        VStack(spacing: 14) {
            ForEach(shelves, id: \.self) { topics in
                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        ForEach(topics, id: \.self) { topic in
                            NavigationLink(value: NavigationRoutes.Wiki.page(topic.page(in: AppLanguage.shared.getLanguage()))) {
                                WikiBookView(topic: topic)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 10)
                    
                    shelf
                }
            }
        }
    }
    
    private var shelf: some View {
        VStack(spacing: 0) {
            Color.themeTrimDark
                .frame(height: 11)
            
            Color.themeBrown
                .frame(height: 4)
        }
        .clipShape(.rect(cornerRadius: 3))
        .accessibilityHidden(true)
    }
    
}

private struct WikiBookView: View {
    
    let topic: WikiTopic
    
    private let spineWidth: CGFloat = 12
    
    private var cover: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: 5, bottomLeadingRadius: 5, bottomTrailingRadius: 12, topTrailingRadius: 12)
    }
    
    var body: some View {
        VStack(spacing: 6) {
            topic.icon
                .resizable()
                .scaledToFit()
                .frame(width: 36, height: 36)
                .foregroundStyle(.themeTrim)
                .accessibilityHidden(true)
            
            Text(topic.title)
                .appFont(.tileTitle, size: 18)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
                .frame(maxHeight: .infinity)
        }
        .foregroundStyle(.themeCream)
        .padding(.top, 20)
        .padding(.bottom, 12)
        .padding(.leading, spineWidth + 5)
        .padding(.trailing, 5)
        .frame(maxWidth: .infinity, minHeight: 126, maxHeight: .infinity)
        .background {
            topic.color
                .overlay(alignment: .leading) {
                    Color.black.opacity(0.24)
                        .frame(width: spineWidth)
                }
                .overlay {
                    UnevenRoundedRectangle(topLeadingRadius: 3, bottomLeadingRadius: 3, bottomTrailingRadius: 8, topTrailingRadius: 8)
                        .strokeBorder(.themeTrim.opacity(0.7), lineWidth: 1.5)
                        .padding(.vertical, 5)
                        .padding(.leading, spineWidth + 4)
                        .padding(.trailing, 4)
                }
                .clipShape(cover)
        }
        .contentShape(cover)
    }
    
}

private struct WikiLibraryPreview: View {
    var body: some View {
        WikiLibraryView()
            .padding()
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    WikiLibraryPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    WikiLibraryPreview()
        .preferredColorScheme(.dark)
}
