//
//  DefaultStorage.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 25/12/23.
//

import Foundation

final class DefaultStorage {
    
    enum Keys: String {
        case character = "SavedCharactersList"
        case coinPrice = "TibiaCoinPrice"
        case trainingChoices = "TrainingChoices"
        case calculatorsCharacter = "CalculatorsCharacter"
        case recentWikiPages = "RecentWikiPages"
        case languages = "AppleLanguages" // The name is from iOS
    }
    
    static let shared = DefaultStorage()
    
    private let userDefaults = UserDefaults.standard
    
    init () {}
    
    func retrieveArray(key: DefaultStorage.Keys) -> [String]? {
        return userDefaults.array(forKey: key.rawValue) as? [String]
    }
    
    func retrieveString(key: DefaultStorage.Keys) -> String? {
        return userDefaults.string(forKey: key.rawValue)
    }
    
    func retrieveInt(key: DefaultStorage.Keys) -> Int? {
        return userDefaults.object(forKey: key.rawValue) as? Int
    }
    
    /// `nil` when there is nothing saved, or when it can't be read anymore.
    func retrieveModel<Model: Decodable>(key: DefaultStorage.Keys) -> Model? {
        guard let data = userDefaults.data(forKey: key.rawValue) else { return nil }
        return try? JSONDecoder().decode(Model.self, from: data)
    }
    
    func saveModel<Model: Encodable>(key: DefaultStorage.Keys, value: Model) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        save(key: key, value: data)
    }
    
    func save(key: DefaultStorage.Keys, value: Any) {
        userDefaults.set(value, forKey: key.rawValue)
    }
    
    func clear(key: DefaultStorage.Keys) {
        userDefaults.removeObject(forKey: key.rawValue)
    }
    
    func removeString(value: String, from key: DefaultStorage.Keys) -> Bool {
        guard var arr = retrieveArray(key: key), arr.contains(value) else { return false }
        
        arr.remove(at: arr.firstIndex(of: value)!) // Should not crash since we are checking if arr has the value 🥱
        save(key: key, value: arr)
        
        return true
    }
    
}
