import Foundation

// MARK: - Trust
public struct TrustScoreResponse: Codable, Sendable {
    public let userId: String
    public let trustScore: Double?
}

public struct TrustEventsResponse: Codable, Sendable {
    public let userId: String
    public let events: [TrustEvent]
}

public struct TrustEvent: Codable, Sendable {
    public let id: String
    public let eventType: String
    public let payload: [String: AnyCodable]?
    public let createdAt: String?
}
