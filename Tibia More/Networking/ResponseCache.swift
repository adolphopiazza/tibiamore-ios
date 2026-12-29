//
//  ResponseCache.swift
//  Tibia More
//

import Foundation

/// Keeps answers in memory for a while, so that screens that show the same thing don't ask the API again.
/// Errors aren't kept.
actor ResponseCache {
    
    enum Lifetime {
        case minutes(Double)
        case untilServerSave
        
        func end(from date: Date) -> Date {
            switch self {
            case .minutes(let minutes):
                return date.addingTimeInterval(minutes * 60)
            case .untilServerSave:
                let next = ServerSave.next(after: date)
                // The API can still have the day before for some time after a server save
                let isNewDay = next.timeIntervalSince(date) > 22 * 3600
                return isNewDay ? date.addingTimeInterval(5 * 60) : next
            }
        }
    }
    
    static let shared = ResponseCache()
    
    private var answers: [String: (value: Any, end: Date)] = [:]
    private var requests: [String: Any] = [:]
    
    /// `isRefreshing` asks the API even when there is an answer. Two calls for the same key at the same time share one request.
    func value<Value: Sendable>(for key: String,
                                lasting lifetime: Lifetime,
                                isRefreshing: Bool = false,
                                fetch: @escaping @Sendable () async throws -> Value) async throws -> Value {
        if let request = requests[key] as? Task<Value, Error> {
            return try await request.value
        }
        
        if !isRefreshing, let answer = answers[key], answer.end > .now, let value = answer.value as? Value {
            return value
        }
        
        // Its own task, because the request must go on when the screen that asked first is closed
        let request = Task { try await fetch() }
        requests[key] = request
        defer { requests[key] = nil }
        
        let value = try await request.value
        answers[key] = (value, lifetime.end(from: .now))
        return value
    }
    
}
