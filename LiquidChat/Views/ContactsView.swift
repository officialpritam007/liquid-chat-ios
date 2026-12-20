import SwiftUI
struct ContactsView: View {
    @EnvironmentObject var chats: ChatViewModel
    @State private var search = ""
    var body: some View {
        NavigationStack {
            List(chats.conversations.filter { search.isEmpty || $0.title.localizedCaseInsensitiveContains(search) }) { conv in
                NavigationLink { ConversationView(conversation: conv).environmentObject(chats) } label: {
                    HStack { Avatar(name: conv.title); Text(conv.title) }
                }
            }.navigationTitle("Contacts").searchable(text: $search, prompt: "Search contacts")
            .task { await chats.load() }
        }
    }
}
