//
//  KillStatisticsModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import Foundation

struct KillStatisticsModel: Decodable, Hashable {
    let killstatistics: KillStatisticsInfoModel
}

struct KillStatisticsInfoModel: Decodable, Hashable {
    let entries: [KillStatisticsDataModel]?
    let total: KillStatisticsDataModel
    
    /// The API sends the names that start with a capital first, and all the others after them.
    var sortedByName: KillStatisticsInfoModel {
        let entries = entries?.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        return KillStatisticsInfoModel(entries: entries, total: total)
    }
}

struct KillStatisticsDataModel: Decodable, Hashable {
    let lastDayKilled: Int
    let lastDayPlayersKilled: Int
    let lastWeekKilled: Int
    let lastWeekPlayersKilled: Int
    let race: String?
    
    /// The API sends most of them in lowercase, such as "acid blobs".
    var name: String {
        let race = race ?? ""
        return race.prefix(1).uppercased() + race.dropFirst()
    }
}
