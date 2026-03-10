import Foundation

// MARK: - Offer
public struct Offer: Codable, Sendable {
    public let id: String
    public let listingId: String
    public let buyerId: String
    public let offerPrice: Decimal
    public let message: String?
    public let status: String
    public let listing: TransactionListing?
    public let buyer: UserSummary?
}

public struct OffersResponse: Codable, Sendable {
    public let offers: [Offer]
    public let total: Int?
}
