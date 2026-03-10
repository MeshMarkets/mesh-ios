import Foundation

// MARK: - Listing
public struct Listing: Codable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let category: String
    public let condition: String
    public let price: Decimal
    public let currency: String
    public let city: String?
    public let latitude: Double?
    public let longitude: Double?
    public let status: String
    public let sellerId: String
    public let seller: SellerInfo?
    public let photos: [ListingPhoto]?
    public let distanceMeters: Int?
    public let createdAt: String?
    public let updatedAt: String?
}

public struct ListingPhoto: Codable, Sendable {
    public let id: String?
    public let imageUrl: String
    public let imageOrder: Int?
}

public struct ListingsResponse: Codable, Sendable {
    public let listings: [Listing]
    public let total: Int
}
