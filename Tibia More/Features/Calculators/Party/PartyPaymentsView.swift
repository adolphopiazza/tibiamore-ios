//
//  PartyPaymentsView.swift
//  Tibia More
//

import SwiftUI
import UIKit

/// What one member pays to the others. Each payment can be copied, to say to a bank NPC in the game.
struct PartyPaymentsView: View {
    
    let payer: PartyHuntViewModel.Payer
    @Binding var copiedTransfer: PartySplit.Transfer?
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private var columns: [GridItem] {
        let count = dynamicTypeSize.isAccessibilitySize ? 1 : min(payer.transfers.count, 3)
        return Array(repeating: GridItem(spacing: 6, alignment: .bottom), count: count)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                shield
                SectionTitle("Party.Pays \(payer.name)")
            }
            
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(payer.transfers, id: \.self) { transfer in
                    payment(transfer)
                }
            }
        }
        .themeCard()
    }
    
    private var shield: some View {
        ShieldShape()
            .fill(.themeRed)
            .overlay {
                ShieldShape()
                    .stroke(.themeTrim, lineWidth: 1.5)
            }
            .overlay {
                Image(systemName: payer.isLeader ? .SFImages.crown : .SFImages.person)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.themeCream)
                    .offset(y: -2)
            }
            .frame(width: 34, height: 34 * ShieldShape.ratio)
            .accessibilityHidden(true)
    }
    
    private func payment(_ transfer: PartySplit.Transfer) -> some View {
        VStack(spacing: 2) {
            Image(.moneyBag)
                .resizable()
                .frame(width: 34, height: 34)
                .foregroundStyle(.themeGoldText)
                .accessibilityHidden(true)
            
            VStack(spacing: 2) {
                Text(verbatim: transfer.amount.formattedNumber)
                    .appFont(.tileTitle)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                
                Text(verbatim: transfer.to)
                    .appFont(.smallBold)
                    .multilineTextAlignment(.center)
            }
            .accessibilityElement(children: .combine)
            
            copyButton(for: transfer)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func copyButton(for transfer: PartySplit.Transfer) -> some View {
        let isCopied = transfer == copiedTransfer
        
        return Button {
            UIPasteboard.general.string = transfer.bankMessage
            copiedTransfer = transfer
        } label: {
            Label(isCopied ? "Party.Copied" : "Party.Copy", systemImage: isCopied ? .SFImages.checkmark : .SFImages.docOnDoc)
                .appFont(.secondaryBold)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(.themeAccent)
                .padding(.horizontal, 10)
                .frame(minHeight: 44)
                .background(.themeTile, in: .capsule)
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text(verbatim: transfer.bankMessage))
    }
    
}

private struct PartyPaymentsPreview: View {
    var body: some View {
        PartyPaymentsView(payer: PartyHuntViewModel.Payer(name: "Kharsek", isLeader: true, transfers: [
            PartySplit.Transfer(from: "Kharsek", to: "Mira Dawnleaf", amount: 500_000),
            PartySplit.Transfer(from: "Kharsek", to: "Sir Balthazar Nightwhisper", amount: 500_000),
            PartySplit.Transfer(from: "Kharsek", to: "Old Tobren", amount: 300_000)
        ]), copiedTransfer: .constant(nil))
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    PartyPaymentsPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    PartyPaymentsPreview()
        .preferredColorScheme(.dark)
}
