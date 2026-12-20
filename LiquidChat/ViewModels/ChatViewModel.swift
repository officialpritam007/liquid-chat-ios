import Foundation
@MainActor final class ChatViewModel: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var messages: [UUID: [Message]] = [:]
    @Published var isLoading = false; @Published var errorMessage: String?
    let demoUserId = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    func load() async {
        if conversations.isEmpty { seedDemo() }
        guard AppConfig.isBackendConfigured else { return }
        isLoading = true
        do { conversations = try await SupabaseClient.shared.get("conversations", query: "select=*&order=updated_at.desc") }
        catch { errorMessage = error.localizedDescription }
        isLoading = false
    }
    private func seedDemo() {
        let a = Conversation(id: UUID(), title: "Aarav", lastMessage: "See you at 7", updatedAt: Date())
        let b = Conversation(id: UUID(), title: "Mita", lastMessage: "Photo pathiyechi", updatedAt: Date())
        let c = Conversation(id: UUID(), title: "Family", lastMessage: "Sunday plan ready", updatedAt: Date())
        conversations = [a, b, c]
        for conv in conversations {
            messages[conv.id] = [Message(id: UUID(), conversationId: conv.id, senderId: UUID(), body: conv.lastMessage ?? "Hi", createdAt: Date())]
        }
    }
    func send(_ text: String, in conversation: Conversation) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let msg = Message(id: UUID(), conversationId: conversation.id, senderId: demoUserId, body: trimmed, createdAt: Date())
        messages[conversation.id, default: []].append(msg)
        if AppConfig.isBackendConfigured {
            do { _ = try await SupabaseClient.shared.insert("messages", payload: [
                "conversation_id": conversation.id.uuidString, "body": trimmed]) as [Message] }
            catch { errorMessage = error.localizedDescription }
        }
    }
}
