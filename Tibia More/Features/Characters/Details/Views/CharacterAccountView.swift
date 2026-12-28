//
//  CharacterAccountView.swift
//  Tibia More
//

import SwiftUI

struct CharacterAccountView: View {
    
    let status: String?
    let account: AccountInformationModel?
    
    var body: some View {
        CharacterSection("Account") {
            VStack(spacing: 8) {
                FieldRow(spacing: 8) {
                    InfoTile(title: "Account.Status", value: Text((status ?? "Account.Status.NoFound").localized), systemImage: .SFImages.crown)
                    
                    if let created = account?.created, !created.isEmpty {
                        InfoTile(title: "Created", value: Text(verbatim: created.formatDate(with: .yyyyMMddTHHmmssZ)), systemImage: .SFImages.calendar)
                    }
                }
                
                if let loyaltyTitle = account?.loyaltyTitle, !loyaltyTitle.isEmpty {
                    InfoTile(title: "Loyalty.Title", value: Text(verbatim: loyaltyTitle), systemImage: .SFImages.trophy)
                }
                
                if let position = account?.position, !position.isEmpty {
                    InfoTile(title: "Position", value: Text(verbatim: position), systemImage: .SFImages.star)
                }
            }
            .themeCard(padding: 12)
        }
    }
    
}

#if DEBUG
#Preview("Light Mode") {
    CharacterAccountView(status: "Premium Account", account: CharacterModel.preview.accountInformation)
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CharacterAccountView(status: "Premium Account", account: CharacterModel.preview.accountInformation)
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
        .preferredColorScheme(.dark)
}
#endif
