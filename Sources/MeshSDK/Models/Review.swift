import Foundation

// MARK: - Review
public struct Review: Codable, Sendable {
    public let id: String
    public let transactionId: String
    public let reviewerId: String
    public let revieweeId: String
    public let rating: Int
    public let comment: String?
}

public struct ReviewsResponse: Codable, Sendable {
    public let reviews: [Review]
    public let total: Int?
}
