//
//  PartyHuntViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class PartyHuntViewModel {
    
    /// Everyone that one member has to pay.
    struct Payer {
        let name: String
        let isLeader: Bool
        let transfers: [PartySplit.Transfer]
    }
    
    private(set) var hunt: PartyHunt?
    var hasError: Bool = false
    /// The payment whose bank text is on the clipboard.
    var copiedTransfer: PartySplit.Transfer?
    
    /// Keeps the last hunt when the new text can't be read.
    @MainActor
    func read(text: String) {
        guard let hunt = PartyHunt(text: text) else {
            hasError = true
            return
        }
        
        self.hunt = hunt
        self.copiedTransfer = nil
        self.hasError = false
    }
    
    func payers(in hunt: PartyHunt) -> [Payer] {
        let transfers = PartySplit(hunt: hunt).transfers
        
        return hunt.members.compactMap { member in
            let transfers = transfers.filter { $0.from == member.name }
            guard !transfers.isEmpty else { return nil }
            
            return Payer(name: member.name, isLeader: member.isLeader, transfers: transfers)
        }
    }
    
    func time(of hunt: PartyHunt) -> String? {
        guard let minutes = hunt.minutes else { return nil }
        return Duration.seconds(minutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .narrow).locale(.app))
    }
    
}
