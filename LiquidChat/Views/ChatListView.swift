import SwiftUI
struct ChatListView: View {
    @EnvironmentObject var chats: ChatViewModel
    @State private var search = ""
    var filtered: [Conversation] { search.isEmpty ? chats.conversations : chats.conversations.filter { $0.title.localizedCaseInsensitiveContains(search) } }
    var body: some View {
        NavigationStack {
            List(filtered) { conv in
                NavigationLink { ConversationView(conversation: conv).environmentObject(chats) } label: {
                    HStack(spacing: 12) {
                        Avatar(name: conv.title)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(conv.title).font(.headline)
                            Text(conv.lastMessage ?? "").foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                }
            }
            .navigationTitle("Liquid Chat").searchable(text: $search, prompt: "Search chats")
            .overlay { if chats.isLoading { ProgressView() } }
            .task { await chats.load() }
            .refreshable { await chats.load() }
        }
    }
}
