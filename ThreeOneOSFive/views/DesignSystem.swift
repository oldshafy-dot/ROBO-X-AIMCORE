    }
}

struct VitaBannerVideo: UIViewRepresentable, Equatable {
    @Environment(\.scenePhase) private var scenePhase
    var isPlaying: Bool
    var resourceName: String = "banner"

    static func == (lhs: VitaBannerVideo, rhs: VitaBannerVideo) -> Bool {
        lhs.isPlaying == rhs.isPlaying && lhs.resourceName == rhs.resourceName
    }

    func makeUIView(context: Context) -> VitaBannerPlayerView {
        let view = VitaBannerPlayerView(resourceName: resourceName)
        let shouldPlay = isPlaying && scenePhase == .active