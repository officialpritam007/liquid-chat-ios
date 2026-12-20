import SwiftUI
struct ConversationView: View {
    let conversation: Conversation
    @EnvironmentObject var chats: ChatViewModel
    @State private var text = ""
    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(chats.messages[conversation.id] ?? []) { msg in
                            HStack {
                                if msg.senderId == chats.demoUserId { Spacer() }
                                Text(msg.body).padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(msg.senderId == chats.demoUserId ? Color.green.opacity(0.25) : Color.gray.opacity(0.15))
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                if msg.senderId != chats.demoUserId { Spacer() }
                            }.id(msg.id)
                        }
                    }.padding()
                }
                .onChange(of: chats.messages[conversation.id]?.count) { _, _ in
                    if let last = chats.messages[conversation.id]?.last { withAnimation { proxy.scrollTo(last.id, anchor: .bottom) } }
                }
            }
            if let error = chats.errorMessage { ErrorBanner(message: error).padding(.horizontal) }
            HStack(spacing: 10) {
                TextField("Message", text: $text, axis: .vertical).lineLimit(1...4)
                    .padding(10).background(Color.gray.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 20))
                Button { let t = text; text = ""; Task { await chats.send(t, in: conversation) } } label: {
                    Image(systemName: "arrow.up.circle.fill").font(.title)
                }.disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
            }.padding()
        }.navigationTitle(conversation.title).navigationBarTitleDisplayMode(.inline)
    }
}
