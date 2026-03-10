import Foundation

// MARK: - Escrow
public struct EscrowPayment: Codable, Sendable {
    public let id: String?
    public let transactionId: String?
    public let stripePaymentIntentId: String?
    public let amount: Decimal?
    public let escrowStatus: String?
}

public struct PaymentIntentResponse: Codable, Sendable {
    public let clientSecret: String
    public let paymentIntentId: String
}

public struct EscrowReleaseResponse: Codable, Sendable {
    public let released: Bool?
    public let transactionId: String?
}
