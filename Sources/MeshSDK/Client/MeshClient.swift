import Foundation

/// Main client for the Mesh API.
/// Use a single instance and call `setBearerToken(_:)` when the user authenticates.
public final class MeshClient: Sendable {

    private let baseURL: URL
    private let session: URLSession
    private var bearerToken: String?

    /// Create a client with the given base URL.
    /// - Parameter baseURL: Base URL of the mesh-core API (e.g. "https://api.example.com")
    public init(baseURL: String) throws {
        guard let url = URL(string: baseURL.hasSuffix("/") ? String(baseURL.dropLast()) : baseURL) else {
            throw MeshError.invalidURL
        }
        self.baseURL = url
        self.session = URLSession.shared
    }

    /// Set the Bearer token for authenticated requests. Pass `nil` to clear.
    public func setBearerToken(_ token: String?) {
        bearerToken = token
    }

    // MARK: - HTTP Helpers

    private func request<T: Decodable>(
        _ path: String,
        method: String = "GET",
        query: [String: String] = [:]
    ) async throws -> T {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        if !query.isEmpty {
            components.queryItems = query.map { URLQueryItem(name: $0, value: $1) }
        }
        guard let url = components.url else { throw MeshError.invalidURL }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token = bearerToken {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (data, response) = try await session.data(for: req)
        try Self.checkResponse(response, data: data)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    private func post<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        var req = URLRequest(url: baseURL.appendingPathComponent(path))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = bearerToken {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        req.httpBody = try encoder.encode(body)
        let (data, response) = try await session.data(for: req)
        try Self.checkResponse(response, data: data)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    private func patch<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        var req = URLRequest(url: baseURL.appendingPathComponent(path))
        req.httpMethod = "PATCH"
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = bearerToken {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        req.httpBody = try encoder.encode(body)
        let (data, response) = try await session.data(for: req)
        try Self.checkResponse(response, data: data)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    private static func checkResponse(_ response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else { return }
        guard (200...299).contains(http.statusCode) else {
            var msg: String?
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let m = json["message"] as? String { msg = m }
            else if let s = String(data: data, encoding: .utf8), !s.isEmpty { msg = s }
            throw MeshError.badResponse(statusCode: http.statusCode, message: msg)
        }
    }

    // MARK: - Health
    public func getHealth() async throws -> [String: String] {
        try await request("health")
    }

    // MARK: - Users
    public func createOrGetUser(email: String? = nil, phone: String? = nil, profilePhotoUrl: String? = nil, city: String? = nil) async throws -> User {
        struct Dto: Encodable { let email, phone, profilePhotoUrl, city: String? }
        return try await post("users", body: Dto(email: email, phone: phone, profilePhotoUrl: profilePhotoUrl, city: city))
    }

    public func getUser(id: String) async throws -> User {
        try await request("users/\(id)")
    }

    public func updateUser(id: String, email: String? = nil, phone: String? = nil, profilePhotoUrl: String? = nil, city: String? = nil) async throws -> User {
        struct Dto: Encodable { let email, phone, profilePhotoUrl, city: String? }
        return try await patch("users/\(id)", body: Dto(email: email, phone: phone, profilePhotoUrl: profilePhotoUrl, city: city))
    }

    public func getTrustScore(userId: String) async throws -> TrustScoreResponse {
        try await request("users/\(userId)/trust-score")
    }

    public func getTrustEvents(userId: String, limit: Int = 50) async throws -> TrustEventsResponse {
        try await request("users/\(userId)/trust-events", query: ["limit": "\(limit)"])
    }

    // MARK: - Listings
    public func listListings(limit: Int = 20, offset: Int = 0, status: String? = nil, sellerId: String? = nil) async throws -> ListingsResponse {
        var q: [String: String] = ["limit": "\(limit)", "offset": "\(offset)"]
        if let s = status { q["status"] = s }
        if let s = sellerId { q["sellerId"] = s }
        return try await request("listings", query: q)
    }

    public func searchListings(lat: Double? = nil, lng: Double? = nil, radiusKm: Double? = nil,
                              category: String? = nil, minPrice: Double? = nil, maxPrice: Double? = nil,
                              limit: Int = 20, offset: Int = 0) async throws -> ListingsResponse {
        var q: [String: String] = ["limit": "\(limit)", "offset": "\(offset)"]
        if let v = lat { q["lat"] = "\(v)" }
        if let v = lng { q["lng"] = "\(v)" }
        if let v = radiusKm { q["radiusKm"] = "\(v)" }
        if let v = category { q["category"] = v }
        if let v = minPrice { q["minPrice"] = "\(v)" }
        if let v = maxPrice { q["maxPrice"] = "\(v)" }
        return try await request("listings/search", query: q)
    }

    public func getListing(id: String) async throws -> Listing {
        try await request("listings/\(id)")
    }

    public func createListing(title: String, description: String, category: String, condition: String,
                             price: Double, currency: String? = nil, city: String? = nil,
                             latitude: Double? = nil, longitude: Double? = nil) async throws -> Listing {
        struct Dto: Encodable {
            let title, description, category, condition: String
            let price: Double
            let currency, city: String?
            let latitude, longitude: Double?
        }
        return try await post("listings", body: Dto(title: title, description: description, category: category,
            condition: condition, price: price, currency: currency, city: city, latitude: latitude, longitude: longitude))
    }

    public func updateListing(id: String, title: String? = nil, description: String? = nil, price: Double? = nil) async throws -> Listing {
        struct Dto: Encodable { let title, description: String?; let price: Double? }
        return try await patch("listings/\(id)", body: Dto(title: title, description: description, price: price))
    }

    public func addListingPhoto(listingId: String, imageUrl: String) async throws -> Listing {
        struct Dto: Encodable { let imageUrl: String }
        return try await post("listings/\(listingId)/photos", body: Dto(imageUrl: imageUrl))
    }

    public func archiveListing(id: String) async throws -> Listing {
        try await post("listings/\(id)/archive", body: EmptyBody())
    }

    // MARK: - Media
    public func getPresignedUploadUrl(listingId: String, contentType: String) async throws -> PresignedUploadResponse {
        struct Dto: Encodable { let listingId: String; let contentType: String }
        return try await post("media/presigned-upload", body: Dto(listingId: listingId, contentType: contentType))
    }

    // MARK: - Offers
    public func submitOffer(listingId: String, offerPrice: Decimal, message: String? = nil) async throws -> Offer {
        struct Dto: Encodable { let listingId: String; let offerPrice: Decimal; let message: String? }
        return try await post("offers", body: Dto(listingId: listingId, offerPrice: offerPrice, message: message))
    }

    public func acceptOffer(id: String) async throws -> Transaction {
        try await post("offers/\(id)/accept", body: EmptyBody())
    }

    public func rejectOffer(id: String) async throws -> Offer {
        try await post("offers/\(id)/reject", body: EmptyBody())
    }

    public func withdrawOffer(id: String) async throws -> Offer {
        try await post("offers/\(id)/withdraw", body: EmptyBody())
    }

    public func listMyOffersAsBuyer(limit: Int = 20, offset: Int = 0) async throws -> OffersResponse {
        try await request("offers/my/buyer", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    public func listOffersForListing(listingId: String) async throws -> [Offer] {
        struct W: Decodable { let offers: [Offer] }
        let w: W = try await request("offers/listing/\(listingId)")
        return w.offers
    }

    public func getOffer(id: String) async throws -> Offer {
        try await request("offers/\(id)")
    }

    // MARK: - Transactions
    public func listTransactionsAsBuyer(limit: Int = 20, offset: Int = 0, status: String? = nil) async throws -> TransactionsResponse {
        var q = ["limit": "\(limit)", "offset": "\(offset)"]
        if let s = status { q["status"] = s }
        return try await request("transactions/my/buyer", query: q)
    }

    public func listTransactionsAsSeller(limit: Int = 20, offset: Int = 0, status: String? = nil) async throws -> TransactionsResponse {
        var q = ["limit": "\(limit)", "offset": "\(offset)"]
        if let s = status { q["status"] = s }
        return try await request("transactions/my/seller", query: q)
    }

    public func getTransaction(id: String) async throws -> Transaction {
        try await request("transactions/\(id)")
    }

    // MARK: - Escrow
    public func createPaymentIntent(transactionId: String) async throws -> PaymentIntentResponse {
        struct Dto: Encodable { let transactionId: String }
        return try await post("escrow/create-payment-intent", body: Dto(transactionId: transactionId))
    }

    public func releaseEscrow(transactionId: String) async throws -> EscrowReleaseResponse {
        try await post("escrow/release/\(transactionId)", body: EmptyBody())
    }

    // MARK: - Exchanges
    public func scheduleExchange(transactionId: String, locationName: String? = nil, address: String? = nil, scheduledAt: String? = nil) async throws -> Exchange {
        struct Dto: Encodable { let locationName, address, scheduledAt: String? }
        return try await post("transactions/\(transactionId)/exchange", body: Dto(locationName: locationName, address: address, scheduledAt: scheduledAt))
    }

    public func confirmExchange(exchangeId: String) async throws -> Exchange {
        try await patch("exchanges/\(exchangeId)/confirm", body: EmptyBody())
    }

    public func getExchange(transactionId: String) async throws -> Exchange? {
        try await request("transactions/\(transactionId)/exchange")
    }

    // MARK: - Reviews
    public func createReview(transactionId: String, rating: Int, comment: String? = nil) async throws -> Review {
        struct Dto: Encodable { let rating: Int; let comment: String? }
        return try await post("transactions/\(transactionId)/reviews", body: Dto(rating: rating, comment: comment))
    }

    public func listReviewsForTransaction(transactionId: String) async throws -> [Review] {
        struct W: Decodable { let reviews: [Review]? }
        let w: W = try await request("transactions/\(transactionId)/reviews")
        return w.reviews ?? []
    }

    public func listReviewsForUser(userId: String, limit: Int = 20, offset: Int = 0) async throws -> ReviewsResponse {
        try await request("users/\(userId)/reviews", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    // MARK: - Notifications
    public func listNotifications(limit: Int = 50, offset: Int = 0) async throws -> NotificationsResponse {
        try await request("notifications", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    public func markNotificationRead(id: String) async throws {
        let _: EmptyResponse = try await patch("notifications/\(id)/read", body: EmptyBody())
    }
}

private struct EmptyBody: Encodable {}
private struct EmptyResponse: Decodable {}
