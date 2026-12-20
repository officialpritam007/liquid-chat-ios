import Foundation
@MainActor final class AuthViewModel: ObservableObject {
    @Published var isSignedIn = false; @Published var email = ""
    @Published var isLoading = false; @Published var errorMessage: String?
    var isDemoMode: Bool { !AppConfig.isBackendConfigured }
    init() { isSignedIn = KeychainStore.get("access_token") != nil }
    func signIn(email: String, password: String) async { await authenticate(path: "auth/v1/token?grant_type=password", email: email, password: password) }
    func signUp(email: String, password: String) async { await authenticate(path: "auth/v1/signup", email: email, password: password) }
    private func authenticate(path: String, email: String, password: String) async {
        guard email.contains("@"), password.count >= 6 else { errorMessage = "Enter a valid email and a password of at least 6 characters."; return }
        if isDemoMode { self.email = email; isSignedIn = true; return }
        isLoading = true; errorMessage = nil
        do {
            let response = try await SupabaseClient.shared.auth(path: path, email: email, password: password)
            if let token = response.accessToken { KeychainStore.set(token, for: "access_token") }
            self.email = email; isSignedIn = true
        } catch { errorMessage = error.localizedDescription }
        isLoading = false
    }
    func signOut() { KeychainStore.delete("access_token"); isSignedIn = false; email = "" }
}
