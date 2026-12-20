import Foundation
enum AppConfig {
    static var supabaseURL: URL? {
        guard let s = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
              !s.isEmpty, !s.contains("$("), let u = URL(string: s) else { return nil }
        return u
    }
    static var supabaseAnonKey: String? {
        guard let s = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
              !s.isEmpty, !s.contains("$(") else { return nil }
        return s
    }
    static var isBackendConfigured: Bool { supabaseURL != nil && supabaseAnonKey != nil }
}
