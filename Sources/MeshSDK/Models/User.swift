import Foundation

// MARK: - User
public struct User: Codable, Sendable {
    public let id: String
    public let email: String?
    public let phone: String?
    public let profilePhotoUrl: String?
    public let city: String?
    public let trustScore: Double?
    public let createdAt: String?
    public let updatedAt: String?
}

public struct SellerInfo: Codable, Sendable {
    public let id: String
    public let city: String?
    public let trustScore: Double?
}

public struct UserSummary: Codable, Sendable {
    public let id: String
    public let city: String?
    public let trustScore: Double?
}
