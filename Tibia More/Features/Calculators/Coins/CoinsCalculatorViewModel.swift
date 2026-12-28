//
//  CoinsCalculatorViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class CoinsCalculatorViewModel {
    
    struct Pack {
        let coins: Int
        /// How many coins the pile beside it shows.
        let pile: Int
    }
    
    static let priceRange = 1_000...1_000_000
    
    /// The price that the player typed last, or a usual one.
    static var savedPrice: Int {
        let price = DefaultStorage.shared.retrieveInt(key: .coinPrice) ?? 40_000
        return min(max(price, priceRange.lowerBound), priceRange.upperBound)
    }
    
    let packs: [Pack] = [
        Pack(coins: 25, pile: 2),
        Pack(coins: 250, pile: 5),
        Pack(coins: 750, pile: 9),
        Pack(coins: 1_500, pile: 14),
        Pack(coins: 3_000, pile: 20)
    ]
    
    var isFromCoins: Bool = true
    /// What the player has, in Tibia Coins or gold.
    var amount: Int = 250
    var price: Int = savedPrice {
        didSet {
            DefaultStorage.shared.save(key: .coinPrice, value: price)
        }
    }
    
    var priceRange: ClosedRange<Int> {
        return CoinsCalculatorViewModel.priceRange
    }
    
    var amountRange: ClosedRange<Int> {
        return 0...(isFromCoins ? 1_000_000 : 100_000_000_000)
    }
    
    var result: Int {
        return isFromCoins ? calculator.gold(forCoins: amount) : calculator.coins(forGold: amount).coins
    }
    
    /// Gold that isn't enough for one more coin.
    var goldLeft: Int {
        return isFromCoins ? 0 : calculator.coins(forGold: amount).goldLeft
    }
    
    func gold(for pack: Pack) -> Int {
        return calculator.gold(forCoins: pack.coins)
    }
    
    func swap() {
        let newAmount = result
        isFromCoins.toggle()
        amount = min(newAmount, amountRange.upperBound)
    }
    
    private var calculator: TibiaCoins {
        return TibiaCoins(price: price)
    }
    
}
