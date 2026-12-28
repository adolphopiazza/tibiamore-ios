//
//  CharacterAchievementsView.swift
//  Tibia More
//

import SwiftUI

/// The points, and the achievements that the player chose to show.
struct CharacterAchievementsView: View {
    
    let points: Int
    let achievements: [AchievementsModel]
    
    @ScaledMetric(relativeTo: .title) private var iconSize: CGFloat = 52
    
    init(points: Int, achievements: [AchievementsModel]) {
        self.points = points
        self.achievements = achievements
    }
    
    var body: some View {
        CharacterSection("Character.Section.Achievements") {
            VStack(spacing: 0) {
                total
                
                ForEach(Array(achievements.enumerated()), id: \.offset) { _, achievement in
                    if let name = achievement.name {
                        Divider()
                            .overlay(.themeLine)
                        
                        row(name: name, achievement: achievement)
                    }
                }
            }
            .themeCard(padding: 14)
        }
    }
    
    private var total: some View {
        HStack(spacing: 14) {
            Image(systemName: .SFImages.trophy)
                .font(.title2)
                .foregroundStyle(.themeAccent)
                .frame(width: iconSize, height: iconSize)
                .background(.themeTile, in: .circle)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: points.formattedNumber)
                    .appFont(.cardTitle)
                
                Text("Achievement.Points")
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, achievements.isEmpty ? 0 : 12)
        .accessibilityElement(children: .combine)
    }
    
    private func row(name: String, achievement: AchievementsModel) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                Text(verbatim: name)
                    .appFont(.bodyBold)
                
                Spacer(minLength: 0)
                
                details(of: achievement)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: name)
                    .appFont(.bodyBold)
                
                details(of: achievement)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }
    
    private func details(of achievement: AchievementsModel) -> some View {
        HStack(spacing: 8) {
            if achievement.secret == true {
                Label("Achievement.Secret", systemImage: .SFImages.lock)
                    .appFont(.small)
                    .foregroundStyle(.themeSecondaryText)
            }
            
            if let grade = achievement.grade, grade > 0 {
                HStack(spacing: 2) {
                    ForEach(0 ..< grade, id: \.self) { _ in
                        Image(systemName: .SFImages.starFill)
                    }
                }
                .font(.footnote)
                .foregroundStyle(.themeGoldText)
                .accessibilityElement()
                .accessibilityLabel("Achievement.Grade \(grade)")
            }
        }
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    CharacterAchievementsView(points: 1331, achievements: CharacterModel.preview.achievements ?? [])
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CharacterAchievementsView(points: 1331, achievements: CharacterModel.preview.achievements ?? [])
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.dark)
}
#endif
