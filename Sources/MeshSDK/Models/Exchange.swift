import Foundation

// MARK: - Exchange
public struct Exchange: Codable, Sendable {
    public let id: String
    public let transactionId: String?
    public let locationName: String?
    public let address: String?
    public let scheduledAt: String?
    public let status: String?
    public let buyerConfirmed: Bool?
    public let sellerConfirmed: Bool?
}
