import Foundation
/// Call signalling structure. Media transport (WebRTC) plugs in behind
/// CallMediaEngine; signalling rows are written to the `calls` table so the
/// peer can be notified via Supabase Realtime / push. No fake media is claimed:
/// until a WebRTC engine is linked, the call screen runs signalling + UI only.
protocol CallMediaEngine { func start(video: Bool) async throws; func end() }
final class SignallingOnlyEngine: CallMediaEngine {
    func start(video: Bool) async throws {}
    func end() {}
}
@MainActor final class CallService: ObservableObject {
    @Published var activePeer: String?; @Published var isVideo = false
    @Published var isMuted = false; @Published var isSpeaker = false
    @Published var seconds = 0; @Published var errorMessage: String?
    private var timer: Timer?; private let engine: CallMediaEngine = SignallingOnlyEngine()
    func start(peer: String, video: Bool) async {
        activePeer = peer; isVideo = video; seconds = 0
        do { try await engine.start(video: video) } catch { errorMessage = error.localizedDescription }
        if AppConfig.isBackendConfigured {
            _ = try? await SupabaseClient.shared.insert("calls",
                payload: ["peer_name": peer, "is_video": video]) as [CallRecord]
        }
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.seconds += 1 }
        }
    }
    func end() { engine.end(); timer?.invalidate(); activePeer = nil; seconds = 0 }
}
