import SwiftUI
struct CallsView: View {
    @EnvironmentObject var calls: CallService
    let people = ["Aarav", "Mita", "Rohan", "Sana"]
    var body: some View {
        NavigationStack {
            List(people, id: \.self) { name in
                HStack { Avatar(name: name); Text(name); Spacer()
                    Button { Task { await calls.start(peer: name, video: false) } } label: { Image(systemName: "phone.fill") }
                    Button { Task { await calls.start(peer: name, video: true) } } label: { Image(systemName: "video.fill") }
                }.buttonStyle(.borderless)
            }.navigationTitle("Calls")
        }
    }
}
struct CallView: View {
    let peer: String; @EnvironmentObject var calls: CallService
    var body: some View {
        VStack(spacing: 24) {
            Spacer(); Avatar(name: peer, size: 110)
            Text(peer).font(.title.bold())
            Text(calls.isVideo ? "Video call" : "Voice call").foregroundStyle(.secondary)
            Text(String(format: "%02d:%02d", calls.seconds / 60, calls.seconds % 60)).monospacedDigit()
            if let error = calls.errorMessage { ErrorBanner(message: error).padding(.horizontal) }
            HStack(spacing: 28) {
                Button { calls.isMuted.toggle() } label: { Image(systemName: calls.isMuted ? "mic.slash.fill" : "mic.fill").font(.title2) }
                Button { calls.isSpeaker.toggle() } label: { Image(systemName: "speaker.wave.2.fill").font(.title2) }
                Button { calls.end() } label: { Image(systemName: "phone.down.fill").font(.title2).foregroundStyle(.white)
                    .padding(16).background(.red).clipShape(Circle()) }
            }
            Spacer()
        }
    }
}
