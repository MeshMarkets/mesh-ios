# Standalone Repository Setup

This document describes how to publish and use mesh-ios (Swift) as its own repository.

## Prerequisites

- Swift 5.9+
- Xcode 15+ (for iOS/macOS targets)

## Development

```bash
swift build
```

## Publishing (Swift Package Manager)

When this folder is the repo root, add the package via SPM:

```swift
.package(url: "https://github.com/project-mesh/mesh-ios", from: "1.0.0")
```

## Usage (Consumers)

Add the package dependency and instantiate:

```swift
import MeshSDK

let client = try MeshClient(baseURL: "https://api.example.com")
client.setBearerToken(session.accessToken)
let health = try await client.getHealth()
```

## Dependencies on Other Repos

- **mesh-core**: All API calls; consumers pass `baseURL`
