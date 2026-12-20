import SwiftUI
struct RootView: View {
    @EnvironmentObject var auth: AuthViewModel
    var body: some View { if auth.isSignedIn { MainTabView() } else { AuthView() } }
}
struct Avatar: View {
    let name: String; var size: CGFloat = 48
    var body: some View {
        Text(String(name.prefix(1)).uppercased()).font(.headline).foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(Circle())
    }
}
struct ErrorBanner: View {
    let message: String
    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.footnote).foregroundStyle(.white).padding(10)
            .frame(maxWidth: .infinity, alignment: .leading).background(.red).cornerRadius(10)
    }
}
