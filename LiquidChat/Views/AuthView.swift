import SwiftUI
struct AuthView: View {
    @EnvironmentObject var auth: AuthViewModel
    @State private var email = ""; @State private var password = ""; @State private var isSignUp = false
    var body: some View {
        NavigationStack {
            Form {
                Section { Text("Liquid Chat").font(.largeTitle.bold()); Text("Fast, private messaging.").foregroundStyle(.secondary) }
                Section("Account") {
                    TextField("Email", text: $email).keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField("Password", text: $password)
                }
                if let error = auth.errorMessage { Section { ErrorBanner(message: error) } }
                if auth.isDemoMode { Section { Label("Demo mode: backend not configured yet. See README.", systemImage: "info.circle").font(.footnote).foregroundStyle(.secondary) } }
                Section {
                    Button(isSignUp ? "Create account" : "Sign in") {
                        Task { if isSignUp { await auth.signUp(email: email, password: password) } else { await auth.signIn(email: email, password: password) } }
                    }.disabled(auth.isLoading)
                    Button(isSignUp ? "I already have an account" : "Create a new account") { isSignUp.toggle() }
                }
            }.navigationTitle("Welcome")
        }
    }
}
