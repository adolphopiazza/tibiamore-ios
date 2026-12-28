//
//  HighscoresPodiumView.swift
//  Tibia More
//

import SwiftUI

/// The three best players on a podium. The highscores also open while it loads or when it fails.
struct HighscoresPodiumView: View {
    
    let state: CardState<[HighscoresPlayersModel]>
    let retry: (Bool) async -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title2) private var step: CGFloat = 1
    
    var body: some View {
        VStack(spacing: 0) {
            switch state {
            case .loading:
                link { header }
                
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 120)
            case .loaded(let players):
                link {
                    if dynamicTypeSize.isAccessibilitySize {
                        header
                        list(of: players)
                    } else {
                        header
                        podium(of: players)
                    }
                }
            case .failed:
                link { header }
                
                LoadErrorView {
                    await retry(false)
                }
                .padding(.bottom, 12)
            }
        }
        .padding(.horizontal, 16)
        .background(.themeCard, in: .rect(cornerRadius: 20))
        .clipShape(.rect(cornerRadius: 20))
    }
    
    private func link(@ViewBuilder label: () -> some View) -> some View {
        NavigationLink(value: NavigationRoutes.Utils.go(to: .highscores)) {
            VStack(spacing: 0, content: label)
                .contentShape(.rect)
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
    }
    
    private var header: some View {
        HStack {
            Text("Highscores")
                .appFont(.sectionTitle)
            
            Spacer()
            
            Image(systemName: .SFImages.chevronRight)
                .font(.body.weight(.semibold))
                .foregroundStyle(.themeAccent)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .accessibilitySortPriority(4)
    }
    
    private func podium(of players: [HighscoresPlayersModel]) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            // The winner in the middle
            ForEach([1, 0, 2].filter { $0 < players.count }, id: \.self) { index in
                column(for: players[index], place: index + 1)
            }
        }
        .padding(.top, -10) // The first shield goes up beside the title
    }
    
    private func column(for player: HighscoresPlayersModel, place: Int) -> some View {
        VStack(spacing: 0) {
            VocationShield(vocation: Vocation(name: player.vocation), width: 40)
                .accessibilitySortPriority(-1) // After the name and level
                .padding(.bottom, 2)
            
            Text(verbatim: player.name)
                .appFont(.bodyBold, size: 16)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            
            Text("Utils.Level \(String(player.level))")
                .appFont(.secondary)
                .foregroundStyle(.themeSecondaryText)
            
            Text(verbatim: String(place))
                .appFont(.sectionTitle)
                .foregroundStyle(place == 1 ? AnyShapeStyle(.black.opacity(0.85)) : AnyShapeStyle(.themeText)) // On gold, in both modes
                .frame(maxWidth: .infinity)
                .frame(height: height(of: place) * step, alignment: place == 1 ? .top : .center)
                .background(place == 1 ? .themeGold : .themeTile,
                            in: UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8))
                .padding(.top, 4)
                .accessibilitySortPriority(1)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilitySortPriority(Double(4 - place))
    }
    
    private func height(of place: Int) -> CGFloat {
        switch place {
        case 1:
            return 54
        case 2:
            return 38
        default:
            return 30
        }
    }
    
    /// For very large text, which doesn't fit side by side.
    private func list(of players: [HighscoresPlayersModel]) -> some View {
        ForEach(Array(players.enumerated()), id: \.offset) { index, player in
            HStack(spacing: 12) {
                Text(verbatim: String(index + 1))
                    .appFont(.sectionTitle)
                    .foregroundStyle(.themeGoldText)
                
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: player.name)
                        .appFont(.bodyBold)
                    
                    (Text("Utils.Level \(String(player.level))") + Text(verbatim: " · ") + Text(player.vocation.localized))
                        .appFont(.secondary)
                        .foregroundStyle(.themeSecondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.bottom, 12)
        }
    }
    
}

private struct HighscoresPodiumPreview: View {
    var body: some View {
        VStack(spacing: 12) {
            HighscoresPodiumView(state: .loaded(players)) { _ in }
            HighscoresPodiumView(state: .loading) { _ in }
            HighscoresPodiumView(state: .failed) { _ in }
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
    
    private var players: [HighscoresPlayersModel] {
        [player(1, "Lady Amberleaf", "Elder Druid", level: 3253),
         player(2, "Balthazar Goldhand", "Master Sorcerer", level: 3197),
         player(3, "Orin", "Elite Knight", level: 3193)]
    }
    
    private func player(_ rank: Int, _ name: String, _ vocation: String, level: Int) -> HighscoresPlayersModel {
        HighscoresPlayersModel(rank: rank, name: name, vocation: vocation, world: "Antica", level: level, value: 0)
    }
}

#Preview("Light Mode") {
    HighscoresPodiumPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    HighscoresPodiumPreview()
        .preferredColorScheme(.dark)
}
