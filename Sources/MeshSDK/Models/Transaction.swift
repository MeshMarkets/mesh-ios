import Foundation

// MARK: - Transaction
public struct Transaction: Codable, Sendable {
    public let id: String
    public let listingId: String
    public let buyerId: String
    public let sellerId: String
    public let agreedPrice: Decimal
    public let currency: String
    public let status: String
    public let listing: TransactionListing?
    public let buyer: UserSummary?
    public let seller: UserSummary?
    public let escrow: EscrowPayment?
    public let exchange: Exchange?
    public let createdAt: String?
    public let updatedAt: String?
}

public struct TransactionsResponse: Codable, Sendable {
    public let transactions: [Transaction]
    public let total: Int
}

public struct TransactionListing: Codable, Sendable {
    public let id: String
    public let title: String?
    public let currency: String?
    public let photos: [ListingPhoto]?
}
