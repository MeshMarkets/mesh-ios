import Foundation

// MARK: - Media
public struct PresignedUploadResponse: Codable, Sendable {
    public let uploadUrl: String
    public let photoUrl: String?
}
