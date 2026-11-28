import SwiftUI
import AVKit
//import Mixpanel

class AVPlayerManager: ObservableObject {
    @Published var player: AVPlayer?

    func loadVideo(named videoName: String) {
        if let url = Bundle.main.url(forResource: videoName, withExtension: "mp4") {
            player = AVPlayer(url: url)
        }
    }

    func play() {
        player?.seek(to: .zero)
        player?.play()
        player?.isMuted = false
    }

    func pause() {
        player?.pause()
        player?.seek(to: .zero)
    }
}

struct VideoBackgroundView: UIViewControllerRepresentable {
    @ObservedObject var playerManager: AVPlayerManager

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        let playerLayer = AVPlayerLayer(player: playerManager.player)
        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.frame = UIScreen.main.bounds

        controller.view.layer.addSublayer(playerLayer)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        if let playerLayer = uiViewController.view.layer.sublayers?.first as? AVPlayerLayer {
            playerLayer.player = playerManager.player
        }
    }
}

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var showFinalScreen = false
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var navigationManager: NavigationManager
    @StateObject private var playerManager = AVPlayerManager()
    @State private var navigateToPersonalization = false
    

    let onboardingTexts = [
        "You Don’t Need More Willpower. You Need a System.",
        "Progress is a Science. Master It.",
        "Discipline is Built, Not Born."
    ]

    let videoNames = [
        "OnboardingVideo1",
        "OnboardingVideo3",
        "OnboardingVideo2"
    ]

    var body: some View {
        ZStack {
            Color("primaryColor").ignoresSafeArea()

            if !showFinalScreen {
                VideoBackgroundView(playerManager: playerManager)
                    .ignoresSafeArea()
                    .onAppear {
                        loadAndPlayVideo()
                    }

                VStack {
                    progressBar()
                        .padding(.top, 20)

                    Spacer()

                    overlayText(onboardingTexts[currentPage])

                    Spacer()
                }
                .transition(.opacity)
            } else {
                FinalScreen()
                    .transition(.opacity)
            }
        }.navigationBarBackButtonHidden()
        .animation(.easeInOut(duration: 1.5), value: showFinalScreen)
    }

    private func progressBar() -> some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { index in
                Rectangle()
                    .fill(currentPage >= index ? Color.white : Color.white.opacity(0.3))
                    .frame(height: 4)
                    .cornerRadius(2)
                    .animation(.easeInOut, value: currentPage)
            }
        }
        .padding(.horizontal, 40)
    }

    private func overlayText(_ title: String) -> some View {
        VStack {
            Spacer()
            ZStack {
                HStack {
                    Text(title)
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                        .padding(.leading, 20)

                    Spacer()

                    nextButton()
                        .padding(.trailing, 20)
                }
                .padding(.bottom, 20)
            }
        }
    }

    private func nextButton() -> some View {
        Button(action: {
            if currentPage < 2 {
                currentPage += 1
                loadAndPlayVideo()
//                Mixpanel.mainInstance().track(event: "Onboarding", properties: ["Step": "OnboardingStep\(currentPage)Complete"])
            } else {
//                Mixpanel.mainInstance().track(event: "Onboarding", properties: ["Step": "VideoOnboardingFinished"])
                playerManager.pause()

                // Show final screen with fade transition
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    showFinalScreen = true
                }
            }
        }) {
            Image(systemName: "chevron.right")
                .font(.title)
                .foregroundColor(Color("primaryColor"))
                .padding()
                .background(Color.white.opacity(0.99))
                .clipShape(Circle())
        }
    }

    


    private func loadAndPlayVideo() {
        playerManager.loadVideo(named: videoNames[currentPage])
        playerManager.play()
    }
}


struct FinalScreen: View {
    @State private var navigateToPersonalization = false
    @State private var showContinueButton = false
    
    
    var body: some View {
        ZStack {
            Color("primaryColor").ignoresSafeArea()
            
            VStack {
                Text("Welcome! Let's customize OutLoud for your goals.")
                    .font(.custom("BreeSerif-Regular", size: 29))
                    .bold()
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding()

                // Hidden NavigationLink
                NavigationLink(
                    destination: OnboardingQuestion(),
                    isActive: $navigateToPersonalization
                ) {
                    EmptyView()
                }
                .hidden()
            }

            // Continue button (appears after 2.5s)
            if showContinueButton {
                Button(action: {
                    navigateToPersonalization = true
                }) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                        .padding()
                }
                .position(x: UIScreen.main.bounds.width - 80, y: UIScreen.main.bounds.height - 80) // Bottom-right position
            }
        }
        .navigationBarBackButtonHidden()
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                navigateToPersonalization = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showContinueButton = true
                }
            }
        }
    }
}
