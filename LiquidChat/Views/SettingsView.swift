import SwiftUI
struct SettingsView: View {
    @EnvironmentObject var auth: AuthViewModel
    @AppStorage("readReceipts") private var readReceipts = true
    @AppStorage("notifications") private var notifications = true
    var body: some View {
        NavigationStack {
            List {
                Section { HStack { Avatar(name: "Pritam", size: 56)
                    VStack(alignment: .leading) { Text("Pritam").font(.headline)
                        Text(auth.email.isEmpty ? "Liquid Chat account" : auth.email).foregroundStyle(.secondary) } } }
                Section("Privacy") { Toggle("Read receipts", isOn: $readReceipts) }
                Section("Notifications") { Toggle("Message notifications", isOn: $notifications) }
                Section("Backend") {
                    Label(AppConfig.isBackendConfigured ? "Supabase connected" : "Demo mode (not configured)",
                          systemImage: AppConfig.isBackendConfigured ? "checkmark.circle.fill" : "info.circle")
                }
                Section { Button("Sign out", role: .destructive) { auth.signOut() } }
            }.navigationTitle("Settings")
        }
    }
}
