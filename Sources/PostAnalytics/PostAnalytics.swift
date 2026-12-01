import Foundation

public enum PostAnalyticsError: Error { case invalidConfiguration, invalidResponse, httpStatus(Int, String) }

public final class PostAnalytics {
    private let apiKey: String
    private let host: URL
    private let session: URLSession
    private var optedOut = false

    public init(apiKey: String, host: String, session: URLSession = .shared) throws {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty, let url = URL(string: host), ["https", "http"].contains(url.scheme) else {
            throw PostAnalyticsError.invalidConfiguration
        }
        self.apiKey = key
        self.host = url
        self.session = session
    }

    public func capture(_ event: String, distinctId: String, properties: [String: Any] = [:]) async throws {
        guard !optedOut else { return }
        guard !event.isEmpty, !distinctId.isEmpty else { throw PostAnalyticsError.invalidConfiguration }
        var enriched = properties
        enriched["$lib"] = "post-analytics-ios"
        enriched["$lib_version"] = "0.1.0"
        try await post(path: "/i/v0/e/", body: [
            "api_key": apiKey, "event": event, "distinct_id": distinctId,
            "properties": enriched, "timestamp": ISO8601DateFormatter().string(from: Date()),
        ])
    }

    public func identify(_ userId: String, anonymousId: String? = nil, properties: [String: Any] = [:]) async throws {
        var fields: [String: Any] = ["$set": properties]
        if let anonymousId { fields["$anon_distinct_id"] = anonymousId }
        try await capture("$identify", distinctId: userId, properties: fields)
    }

    public func loadFeatureFlags(distinctId: String) async throws -> [String: Any] {
        guard !optedOut else { return [:] }
        return try await post(path: "/flags/?v=2", body: ["api_key": apiKey, "distinct_id": distinctId])
    }

    public func optOut() { optedOut = true }
    public func optIn() { optedOut = false }

    private func post(path: String, body: [String: Any]) async throws -> [String: Any] {
        let url = URL(string: path, relativeTo: host)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw PostAnalyticsError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            throw PostAnalyticsError.httpStatus(http.statusCode, String(data: data, encoding: .utf8) ?? "")
        }
        guard !data.isEmpty else { return [:] }
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }
}
