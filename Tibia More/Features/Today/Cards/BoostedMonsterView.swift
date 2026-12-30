//
//  BoostedMonsterView.swift
//  Tibia More
//

import SwiftUI

/// Today's boosted boss or creature in an arched window.
struct BoostedMonsterView: View {
    
    struct Monster {
        let name: String
        let imageUrl: String
    }
    
    let title: LocalizedStringKey
    let monster: CardState<Monster>
    /// Shows until the picture from the API loads, or instead of it.
    let silhouette: ImageResource
    let color: Color
    let route: NavigationRoutes.Utils
    let retry: () async -> Void
    
    var body: some View {
        switch monster {
        case .loading:
            window {
                ProgressView()
                    .tint(.themeCream)
            }
        case .loaded(let monster):
            NavigationLink(value: route) {
                window(imageUrl: monster.imageUrl) {
                    Text(verbatim: monster.name)
                        .appFont(.tileTitle)
                        .keepsWordsWhole(in: monster.name)
                }
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
        case .failed:
            window {
                Button {
                    Task { await retry() }
                } label: {
                    Text("App.TryAgain")
                        .appFont(.bodyBold)
                        .underline()
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .padding(.vertical, -6) // Keeps the window as tall as the other one
            }
        }
    }
    
    private func window(imageUrl: String = "", @ViewBuilder content: () -> some View) -> some View {
        ArchedWindow(color: color) {
            VStack(spacing: 0) {
                Spacer(minLength: 0) // On iPad, the window can be much taller
                
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image
                        .resizable()
                } placeholder: {
                    Image(silhouette)
                        .resizable()
                }
                .scaledToFit()
                .frame(width: 84, height: 76)
                .accessibilityHidden(true)
                
                Spacer(minLength: 8)
                
                Text(title)
                    .appFont(.secondary)
                    .opacity(0.9)
                
                content()
            }
            .frame(maxHeight: .infinity)
        }
    }
    
}

private struct BoostedMonsterPreview: View {
    var body: some View {
        VStack {
            HStack {
                view(.loaded(.init(name: "The Fear Feaster", imageUrl: "")))
                view(.loaded(.init(name: "Orc Warrior", imageUrl: "")))
            }
            
            HStack {
                view(.loading)
                view(.failed)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
    
    private func view(_ monster: CardState<BoostedMonsterView.Monster>) -> some View {
        BoostedMonsterView(title: "Today.BoostedBoss",
                           monster: monster,
                           silhouette: .boostedBoss,
                           color: .themeRed,
                           route: .go(to: .boostedBoss),
                           retry: {})
    }
}

#Preview("Light Mode") {
    BoostedMonsterPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    BoostedMonsterPreview()
        .preferredColorScheme(.dark)
}
