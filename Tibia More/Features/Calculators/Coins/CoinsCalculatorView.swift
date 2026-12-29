//
//  CoinsCalculatorView.swift
//  Tibia More
//

import SwiftUI

struct CoinsCalculatorView: View {
    
    @State private var viewModel = CoinsCalculatorViewModel()
    @FocusState private var isAmountFocused: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        ThemeScreen(title: "Tibia Coins") {
            VStack(spacing: 8) {
                amountCard
                    .overlay(alignment: .bottom) {
                        swapButton
                            .offset(y: 30) // The middle of the space between the cards
                    }
                    .zIndex(1)
                
                resultCard
            }
            
            StepperField(title: "Coins.Price",
                         value: $viewModel.price,
                         range: viewModel.priceRange,
                         step: 100,
                         note: "Coins.Price.Note")
            
            packsCard
        }
    }
    
    // MARK: - Conversion
    private var amountCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Coins.Have")
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
                    .accessibilityHidden(true)
                
                NumberField(title: "Coins.Have",
                            value: $viewModel.amount,
                            range: viewModel.amountRange,
                            alignment: .leading,
                            isFocused: $isAmountFocused)
                    .appFont(.number, size: 46)
                
                unit(isCoins: viewModel.isFromCoins)
            }
            
            picture(isCoins: viewModel.isFromCoins)
        }
        .themeCard()
    }
    
    private var resultCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Coins.Get")
                    .appFont(.secondary)
                
                Text(verbatim: viewModel.result.formattedNumber)
                    .appFont(.number, size: 46)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                
                unit(isCoins: !viewModel.isFromCoins)
                
                if viewModel.goldLeft > 0 {
                    Text("Coins.GoldLeft \(viewModel.goldLeft.formattedNumber)")
                        .appFont(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            picture(isCoins: !viewModel.isFromCoins)
        }
        .foregroundStyle(.themeCream)
        .padding(16)
        .background(.themeBrown, in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
    private var swapButton: some View {
        Button {
            isAmountFocused = false
            viewModel.swap()
        } label: {
            Label("Coins.Swap", systemImage: .SFImages.arrowUpArrowDown)
                .labelStyle(.iconOnly)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.black)
                .frame(width: 44, height: 44)
                .background(.themeGold, in: .circle)
                .padding(4)
                .background(.themeBackground, in: .circle)
        }
        .buttonStyle(.plain)
    }
    
    private func unit(isCoins: Bool) -> some View {
        Text(isCoins ? "Tibia Coins" : "Coins.Gold")
            .appFont(.bodyBold)
    }
    
    @ViewBuilder private func picture(isCoins: Bool) -> some View {
        if !dynamicTypeSize.isAccessibilitySize {
            if isCoins {
                TibiaCoinView()
            } else {
                CoinPiles()
            }
        }
    }
    
    // MARK: - Packs
    private var packsCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionTitle("Coins.AtThisPrice")
            
            if dynamicTypeSize.isAccessibilitySize {
                ForEach(viewModel.packs, id: \.coins) { pack in
                    packLabels(pack, alignment: .leading)
                }
            } else {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(viewModel.packs, id: \.coins) { pack in
                        VStack(spacing: 6) {
                            CoinPile(count: pack.pile)
                            packLabels(pack, alignment: .center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, -24) // The short piles leave room beside the title
            }
        }
        .themeCard()
    }
    
    private func packLabels(_ pack: CoinsCalculatorViewModel.Pack, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(verbatim: pack.coins.formattedNumber)
                .appFont(.bodyBold)
            
            Text(verbatim: viewModel.gold(for: pack).formattedKK)
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .accessibilityElement(children: .combine)
    }
    
}

private struct TibiaCoinView: View {
    var body: some View {
        Image(.tabToday)
            .resizable()
            .frame(width: 34, height: 34)
            .foregroundStyle(.themeTrim)
            .frame(width: 58, height: 58)
            .background(.themeRed, in: .circle)
            .overlay {
                Circle()
                    .stroke(.themeTrim, lineWidth: 3)
            }
            .padding(2)
            .accessibilityHidden(true)
    }
}

#Preview("Light Mode") {
    NavigationStack {
        CoinsCalculatorView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        CoinsCalculatorView()
    }
    .preferredColorScheme(.dark)
}
