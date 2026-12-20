import SwiftUI
@main struct LiquidChatApp: App {
    @StateObject private var auth = AuthViewModel()
    var body: some Scene { WindowGroup { RootView().environmentObject(auth) } }
}
