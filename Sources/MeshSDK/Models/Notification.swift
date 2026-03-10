import Foundation

// MARK: - Notification
public struct NotificationItem: Codable, Sendable {
    public let id: String
    public let userId: String
    public let type: String
    public let readAt: String?
    public let createdAt: String?
}

public struct NotificationsResponse: Codable, Sendable {
    public let items: [NotificationItem]
    public let total: Int
}
