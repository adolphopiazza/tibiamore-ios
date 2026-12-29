//
//  PartySplit.swift
//  Tibia More
//

import Foundation

/// Shares the profit, or the loss, equally between the members of a hunt.
struct PartySplit {
    
    struct Transfer: Hashable {
        let from: String
        let to: String
        let amount: Int
        
        /// What to say to a bank NPC in the game, which only understands English.
        var bankMessage: String {
            return "transfer \(amount) to \(to)"
        }
    }
    
    /// What each member ends up with. Negative when the hunt made a loss.
    let share: Int
    let transfers: [Transfer]
    
    init(hunt: PartyHunt) {
        let total = hunt.members.reduce(0) { $0 + $1.balance }
        let count = max(hunt.members.count, 1)
        
        // Rounded down, also for a loss. Gold that can't be split, less than 1 for each member, stays with whoever pays.
        let share = Int((Double(total) / Double(count)).rounded(.down))
        
        var payers = hunt.members
            .filter { $0.balance > share }
            .map { (name: $0.name, amount: $0.balance - share) }
            .sorted { $0.amount > $1.amount }
        var receivers = hunt.members
            .filter { $0.balance < share }
            .map { (name: $0.name, amount: share - $0.balance) }
            .sorted { $0.amount > $1.amount }
        var transfers: [Transfer] = []
        
        // Largest with largest, so that there are few transfers to make.
        while let payer = payers.first, let receiver = receivers.first {
            let amount = min(payer.amount, receiver.amount)
            transfers.append(Transfer(from: payer.name, to: receiver.name, amount: amount))
            
            payers[0].amount -= amount
            receivers[0].amount -= amount
            payers.removeAll { $0.amount == 0 }
            receivers.removeAll { $0.amount == 0 }
        }
        
        self.share = share
        self.transfers = transfers
    }
    
}
