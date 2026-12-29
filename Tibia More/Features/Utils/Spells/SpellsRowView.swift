//
//  SpellsRowView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/02/24.
//

import SwiftUI

struct SpellsRowView: View {
    
    let spell: SpellsModel
    
    private var information: SpellInformationModel {
        return spell.spellInformation
    }
    
    var body: some View {
        ThemeRow {
            picture
                .frame(width: 40, height: 40)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: spell.name)
                    .appFont(.bodyBold)
                
                Text(verbatim: information.formula)
                    .appFont(.secondaryBold)
                    .foregroundStyle(.themeAccent)
                
                details
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
                
                Text(verbatim: information.vocation.joined(separator: ", "))
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
    }
    
    private var picture: some View {
        AsyncImage(url: URL(string: spell.imageUrl)) { image in
            image
                .resizable()
                .scaledToFit()
        } placeholder: {
            Image(systemName: .SFImages.wand)
                .font(.title2)
                .foregroundStyle(.themeAccent)
        }
    }
    
    private var details: Text {
        let text = Text("Utils.Level \(String(information.level))")
        return information.premiumOnly ? text + Text(verbatim: " · ") + Text("Premium") : text
    }
    
}

private struct SpellsRowPreview: View {
    var body: some View {
        SpellsRowView(spell: SpellsModel(name: "Strong Haste",
                                         imageUrl: "",
                                         spellInformation: SpellInformationModel(vocation: ["Druid", "Sorcerer"],
                                                                                 level: 20,
                                                                                 premiumOnly: true,
                                                                                 formula: "utani gran hur"),
                                         spellId: "stronghaste"))
            .themeCard()
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    SpellsRowPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    SpellsRowPreview()
        .preferredColorScheme(.dark)
}
