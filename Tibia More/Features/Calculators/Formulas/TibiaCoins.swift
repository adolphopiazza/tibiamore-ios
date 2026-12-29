//
//  TibiaCoins.swift
//  Tibia More
//

import Foundation

/// Converts Tibia Coins with the price of one coin on the player's world.
struct TibiaCoins {
    
    let price: Int
    
    func gold(forCoins coins: Int) -> Int {
        return coins * price
    }
    
    /// Coins can't be split, so some gold can be left.
    func coins(forGold gold: Int) -> (coins: Int, goldLeft: Int) {
        guard price > 0 else { return (0, gold) }
        return (gold / price, gold % price)
    }
    
}
