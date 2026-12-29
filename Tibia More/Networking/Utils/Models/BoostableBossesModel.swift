//
//  BoostableBossesModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/01/24.
//

import Foundation

struct BoostableBossesModel: Decodable {
    let boostableBosses: BoostableBossesInfoModel
}

struct BoostableBossesInfoModel: Decodable {
    let boosted: BoostableBossesSpecificModel
    let boostableBossList: [BoostableBossesSpecificModel]
    
    /// The monster is in a corner of its own `imageUrl`, but in the centre of the one in the list.
    var boostedImageUrl: String {
        return boostableBossList.first(where: { $0.name == boosted.name })?.imageUrl ?? boosted.imageUrl
    }
}

struct BoostableBossesSpecificModel: Decodable {
    let name: String
    let imageUrl: String
    let featured: Bool
}
