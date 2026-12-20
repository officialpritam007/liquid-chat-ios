import Foundation
/// Minimal Supabase Auth + PostgREST client (no third-party dependency).
/// Uses only the anon key; row-level security in supabase/schema.sql protects data.
final class SupabaseClient {
    static let shared = SupabaseClient()
    private let session = URLSession(configuration: .default)
    var accessToken: String? { KeychainStore.get("access_token") }

    private func request(path: String, method: String, body: Data? = nil, authorized: Bool = true) throws -> URLRequest {
        guard let base = AppConfig.supabaseURL, let key = AppConfig.supabaseAnonKey else { throw AppError.notConfigured }
        var req = URLRequest(url: base.appendingPathComponent(path))
        req.httpMethod = method; req.httpBody = body
        req.setValue(key, forHTTPHeaderField: "apikey")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if authorized, let token = accessToken { req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        else { req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization") }
        return req
    }
    func send<T: Decodable>(_ req: URLRequest) async throws -> T {
        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse else { throw AppError.invalidResponse }
            guard (200..<300).contains(http.statusCode) else {
                let msg = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])?["message"] as? String
                throw AppError.server(msg ?? "Server error \(http.statusCode)")
            }
            let decoder = JSONDecoder(); decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(T.self, from: data)
        } catch let e as AppError { throw e } catch { throw AppError.network(error) }
    }
    func auth(path: String, email: String, password: String) async throws -> AuthResponse {
        let body = try JSONSerialization.data(withJSONObject: ["email": email, "password": password])
        let parts = path.split(separator: "?", maxSplits: 1).map(String.init)
        var req = try request(path: parts[0], method: "POST", body: body, authorized: false)
        if parts.count == 2, var comps = URLComponents(url: req.url!, resolvingAgainstBaseURL: false) {
            comps.query = parts[1]; req.url = comps.url
        }
        return try await send(req)
    }
    func get<T: Decodable>(_ table: String, query: String = "select=*") async throws -> [T] {
        guard let base = AppConfig.supabaseURL else { throw AppError.notConfigured }
        var comps = URLComponents(url: base.appendingPathComponent("rest/v1/\(table)"), resolvingAgainstBaseURL: false)!
        comps.query = query
        var req = try request(path: "rest/v1/\(table)", method: "GET"); req.url = comps.url
        return try await send(req)
    }
    func insert<T: Decodable>(_ table: String, payload: [String: Any]) async throws -> [T] {
        var req = try request(path: "rest/v1/\(table)", method: "POST",
                              body: try JSONSerialization.data(withJSONObject: payload))
        req.setValue("return=representation", forHTTPHeaderField: "Prefer")
        return try await send(req)
    }
}
struct AuthResponse: Decodable {
    let accessToken: String?; let refreshToken: String?; let user: AuthUser?
    enum CodingKeys: String, CodingKey { case user; case accessToken = "access_token"; case refreshToken = "refresh_token" }
}
struct AuthUser: Decodable { let id: UUID; let email: String? }
