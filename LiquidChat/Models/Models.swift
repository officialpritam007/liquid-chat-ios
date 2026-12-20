import Foundation
struct UserProfile: Codable, Identifiable, Hashable {
    let id: UUID; var displayName: String; var email: String?
    enum CodingKeys: String, CodingKey { case id, email; case displayName = "display_name" }
}
struct Conversation: Codable, Identifiable, Hashable {
    let id: UUID; var title: String; var lastMessage: String?; var updatedAt: Date?
    enum CodingKeys: String, CodingKey { case id, title; case lastMessage = "last_message"; case updatedAt = "updated_at" }
}
struct Message: Codable, Identifiable, Hashable {
    let id: UUID; let conversationId: UUID; let senderId: UUID; var body: String; var createdAt: Date?
    enum CodingKeys: String, CodingKey { case id, body; case conversationId = "conversation_id"; case senderId = "sender_id"; case createdAt = "created_at" }
}
struct CallRecord: Codable, Identifiable, Hashable {
    let id: UUID; var peerName: String; var isVideo: Bool; var startedAt: Date?
    enum CodingKeys: String, CodingKey { case id; case peerName = "peer_name"; case isVideo = "is_video"; case startedAt = "started_at" }
}
