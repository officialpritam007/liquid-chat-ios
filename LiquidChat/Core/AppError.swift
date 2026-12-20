import Foundation
enum AppError: LocalizedError {
    case notConfigured, invalidResponse, server(String), network(Error), validation(String)
    var errorDescription: String? {
        switch self {
        case .notConfigured: return "Backend is not configured. Add SUPABASE_URL and SUPABASE_ANON_KEY in Config.xcconfig."
        case .invalidResponse: return "Unexpected response from server."
        case .server(let m): return m
        case .network(let e): return e.localizedDescription
        case .validation(let m): return m
        }
    }
}
