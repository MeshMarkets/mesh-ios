# Mesh iOS SDK

Swift package wrapping the Mesh API.

## Installation

Add the package to your project (Xcode: File → Add Package Dependencies):

```
https://github.com/project-mesh/mesh-ios
```

Or add to your `Package.swift`:

```swift
dependencies: [
    .package(path: "../sdk/ios")
],
targets: [
    .target(name: "YourApp", dependencies: ["MeshSDK"])
]
```

## Usage

```swift
import MeshSDK

// Create client
let client = try MeshClient(baseURL: "https://api.example.com")

// Set JWT token after user signs in (Supabase session.access_token)
client.setBearerToken(session.access_token)

// Public endpoints (no auth required)
let health = try await client.getHealth()
let user = try await client.getUser(id: userId)
let listings = try await client.listListings(limit: 20)
let search = try await client.searchListings(lat: 37.7, lng: -122.4, radiusKm: 10)

// Authenticated endpoints
let me = try await client.createOrGetUser(email: "user@example.com")
let offer = try await client.submitOffer(listingId: "abc", offerPrice: 99.99, message: "Hi")
let transactions = try await client.listTransactionsAsBuyer()
```
