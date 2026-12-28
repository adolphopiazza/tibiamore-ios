//
//  NetworkService.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 15/12/23.
//

import Foundation

final class NetworkService<T: Decodable> {
    
    func fetch(baseURL: String = .tibiaDataURL, url: String) async throws -> T {
        #if DEBUG
        print("We are fetching with debug mode, dev API, endpoint -> \(url)")
        #else
        print("We are fetching with release mode, prod API, endpoint -> \(url)")
        #endif
        
        guard let url = URL(string: baseURL + url) else {
            throw APIErrors.malformedURL
        }
        
        #if DEBUG
        if baseURL == .tibiaDataURL {
            await DevServerQueue.shared.waitForTurn()
        }
        #endif
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpCode = response as? HTTPURLResponse, 500...599 ~= httpCode.statusCode || httpCode.statusCode == 429 { // 429 is too many requests
                throw APIErrors.serverError(httpCode: httpCode.statusCode)
            }
            
            let decoder = JSONDecoder()
            
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let decoded = try decoder.decode(T.self, from: data)
            
            return decoded
        } catch let error as DecodingError {
            print("Some decoding error occured on the network service layer: \(error)")
            throw APIErrors.failedToDecode(error: error)
        } catch {
            print("Some error occured on the network service layer: \(error)")
            throw error
        }
    }
    
}

#if DEBUG
/// The dev server refuses more than one request per second, so they wait for their turn. Production has no such limit.
private actor DevServerQueue {
    
    static let shared = DevServerQueue()
    
    private var nextTurn: Date = .distantPast
    
    func waitForTurn() async {
        let turn = max(nextTurn, .now)
        nextTurn = turn.addingTimeInterval(1.1)
        try? await Task.sleep(for: .seconds(max(turn.timeIntervalSinceNow, 0)))
    }
    
}
#endif
