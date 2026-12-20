import SwiftUI
struct MainTabView: View {
    @StateObject private var chats = ChatViewModel()
    @StateObject private var calls = CallService()
    var body: some View {
        TabView {
            ChatListView().environmentObject(chats).tabItem { Label("Chats", systemImage: "message.fill") }
            CallsView().environmentObject(calls).tabItem { Label("Calls", systemImage: "phone.fill") }
            ContactsView().environmentObject(chats).tabItem { Label("Contacts", systemImage: "person.2.fill") }
            SettingsView().tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }.tint(.green)
        .sheet(item: Binding(get: { calls.activePeer.map { CallPeer(name: $0) } }, set: { if $0 == nil { calls.end() } })) { peer in
            CallView(peer: peer.name).environmentObject(calls)
        }
    }
}
struct CallPeer: Identifiable { let name: String; var id: String { name } }
