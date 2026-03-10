import Foundation

/// Errors thrown by the Mesh SDK.
public enum MeshError: Error, Sendable {
    case invalidURL
    case badResponse(statusCode: Int, message: String?)
    case decodingFailed
}
