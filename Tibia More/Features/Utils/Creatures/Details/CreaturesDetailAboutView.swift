//
//  CreaturesDetailAboutView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/01/24.
//

import SwiftUI

struct CreaturesDetailAboutView: View {
    
    let creature: SpecificCreatureInfoModel
    
    var body: some View {
        information
        
        if let loot = creature.lootList, !loot.isEmpty {
            text(loot.joined(separator: ", "), title: "Creature.LootList")
        }
        
        if !creature.behaviour.isEmpty {
            text(creature.behaviour, title: "Creature.Behaviour")
        }
        
        if !creature.description.isEmpty {
            text(creature.description, title: "Creature.Description")
        }
    }
    
    private var information: some View {
        ThemeSection("Character.Section.Information") {
            VStack(spacing: 8) {
                FieldRow(spacing: 8) {
                    InfoTile(title: "Creature.Hitpoints", value: Text(verbatim: creature.hitpoints.grouped), systemImage: .SFImages.heart)
                    InfoTile(title: "Creature.XP", value: Text(verbatim: creature.experiencePoints.grouped), systemImage: .SFImages.star)
                }
                
                elements(creature.weakness, title: "Creature.Weak", systemImage: .SFImages.bolt)
                elements(creature.strong, title: "Creature.Strong", systemImage: .SFImages.shield)
                elements(creature.immune, title: "Creature.Immune", systemImage: .SFImages.lock)
                
                FieldRow(spacing: 8) {
                    InfoTile(title: "Creature.Invisible", isTrue: creature.seeInvisible)
                    InfoTile(title: "Creature.Paralysed", isTrue: creature.beParalysed)
                }
                
                if creature.beSummoned {
                    mana(creature.summonedMana, title: "Creature.Summon")
                }
                
                if creature.beConvinced {
                    mana(creature.convincedMana, title: "Creature.Convince")
                }
            }
            .themeCard(padding: 12)
        }
    }
    
    @ViewBuilder
    private func elements(_ elements: [String]?, title: LocalizedStringKey, systemImage: String) -> some View {
        if let elements, !elements.isEmpty {
            InfoTile(title: title, value: Text(verbatim: elements.joined(separator: ", ").capitalized), systemImage: systemImage)
        }
    }
    
    private func mana(_ mana: Int, title: LocalizedStringKey) -> some View {
        InfoTile(title: title, value: Text("\(mana.grouped) points of mana"), systemImage: .SFImages.wand)
    }
    
    /// The API sends the links as HTML, but the line breaks as plain ones.
    private func text(_ text: String, title: LocalizedStringKey) -> some View {
        ThemeSection(title) {
            NewsContentView(blocks: NewsParser.blocks(from: text.replacingOccurrences(of: "\n", with: "<br/>")))
                .themeCard()
        }
    }
    
}

#if DEBUG
private struct CreaturesDetailAboutPreview: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                CreaturesDetailAboutView(creature: .preview)
            }
            .padding()
        }
        .foregroundStyle(.themeText)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    CreaturesDetailAboutPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CreaturesDetailAboutPreview()
        .preferredColorScheme(.dark)
}

private extension SpecificCreatureInfoModel {
    static let preview = SpecificCreatureInfoModel(beConvinced: true,
                                                   beParalysed: true,
                                                   beSummoned: false,
                                                   behaviour: "They are strong against earth damage.",
                                                   convincedMana: 305,
                                                   description: "Rotworms dwell deep under the earth, like <a href=\"https://www.tibia.com/library/?subtopic=creatures&race=carrionworm\">Carrion Worms</a>.",
                                                   experiencePoints: 40,
                                                   featured: false,
                                                   healed: nil,
                                                   hitpoints: 65,
                                                   imageUrl: "",
                                                   immune: nil,
                                                   isLootable: true,
                                                   lootList: ["gold coins", "ham", "lumps of dirt", "maces", "meat"],
                                                   name: "Rotworms",
                                                   race: "rotworm",
                                                   seeInvisible: false,
                                                   strong: ["earth"],
                                                   summonedMana: 0,
                                                   weakness: ["fire", "ice"])
}
#endif
