# Post Analytics SDK for iOS

CredVault Post Analytics is a hosted analytics service for developers and businesses. This Swift package sends app events to your Post project.

## Install

In Xcode, choose **File → Add Package Dependencies** and enter:

```text
https://github.com/credvaulthq/post-analytics-ios.git
```

Select version `0.1.2` (or the latest available release tag).

## Capture an event

```swift
let post = try PostAnalytics(apiKey: projectToken, host: "https://post.credvault.net")
try await post.capture("checkout_completed", distinctId: account.id, properties: ["plan": "team"])
```

This source implements event capture, identity, consent toggles and feature-flag requests. It does not yet implement offline disk queues, automatic screen capture, or session replay. See the included `LICENSE` for package terms.
