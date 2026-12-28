//
//  PartyHuntView.swift
//  Tibia More
//

import SwiftUI

struct PartyHuntView: View {
    
    @State private var viewModel = PartyHuntViewModel()
    
    var body: some View {
        ThemeScreen(title: "Calculators.Party") {
            if let hunt = viewModel.hunt {
                result(for: hunt)
                
                let payers = viewModel.payers(in: hunt)
                
                ForEach(payers, id: \.name) { payer in
                    PartyPaymentsView(payer: payer, copiedTransfer: $viewModel.copiedTransfer)
                }
                
                if payers.isEmpty {
                    Text("Party.NothingToPay")
                        .appFont(.body)
                        .themeCard()
                }
                
                PartyShareView(hunt: hunt)
                
                anotherHunt
            } else {
                instructions
            }
        }
        .alert("Party.Error", isPresented: $viewModel.hasError) {
            Button("App.Done") {}
        }
    }
    
    /// The system's button, because the app can then read what was copied without asking for permission.
    /// It ignores taps in the navigation bar, so it has to stay in the content.
    private var pasteButton: some View {
        PasteButton(payloadType: String.self) { texts in
            Task { @MainActor in
                viewModel.read(text: texts.joined(separator: "\n"))
            }
        }
        .buttonBorderShape(.capsule)
        .tint(.themeRed)
    }
    
    private var instructions: some View {
        VStack(spacing: 16) {
            Image(.lootChest)
                .resizable()
                .scaledToFit()
                .frame(height: 100)
                .accessibilityHidden(true)
            
            SectionTitle("Party.Instructions.Title")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Party.Instructions.Open")
                Text("Party.Instructions.Copy")
                Text("Party.Instructions.Paste")
            }
            .appFont(.body)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            pasteButton
                .controlSize(.large)
        }
        .themeCard()
    }
    
    private var anotherHunt: some View {
        HStack {
            Text("Party.Another")
                .appFont(.bodyBold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            pasteButton
        }
        .themeCard()
    }
    
    private func result(for hunt: PartyHunt) -> some View {
        let share = PartySplit(hunt: hunt).share
        
        return ResultCardView(caption: share < 0 ? "Party.EachLoses" : "Party.EachGets",
                              result: Text(verbatim: abs(share).formattedNumber),
                              detail: Text("Coins.Gold"),
                              facts: facts(for: hunt),
                              color: .themeBlue) {
            Image(.lootChest)
                .resizable()
                .scaledToFit()
                .frame(height: 76)
        }
    }
    
    private func facts(for hunt: PartyHunt) -> [ResultFact] {
        var facts: [ResultFact] = []
        
        if let time = viewModel.time(of: hunt) {
            facts.append(ResultFact(title: "Party.Session", value: time))
        }
        
        facts.append(ResultFact(title: "Party.Loot", value: hunt.total(\.loot).formattedKK))
        facts.append(ResultFact(title: "Party.Supplies", value: hunt.total(\.supplies).formattedKK))
        
        return facts
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        PartyHuntView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        PartyHuntView()
    }
    .preferredColorScheme(.dark)
}
