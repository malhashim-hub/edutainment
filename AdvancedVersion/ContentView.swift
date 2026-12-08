import SwiftUI

/// Which screen the app is showing right now.
enum GameStage {
    case settings
    case playing
    case results
}

/// The parent view. It owns the game's state and decides which screen to show.
/// Child views send information back up by calling the closures we give them.
struct ContentView: View {
    @State private var stage = GameStage.settings
    @State private var settings = GameSettings()

    @State private var questions = [Question]()
    @State private var score = 0
    @State private var missed = [Question]()

    var body: some View {
        ZStack {
            PlayfulBackground()

            switch stage {
            case .settings:
                SettingsView(settings: settings, onStart: startGame)
                    .transition(.move(edge: .leading).combined(with: .opacity))

            case .playing:
                GameView(questions: questions, buddy: settings.buddy, onFinish: finishGame, onQuit: showSettings)
                    .transition(.scale(scale: 0.8).combined(with: .opacity))

            case .results:
                ResultsView(
                    score: score,
                    total: questions.count,
                    missed: missed,
                    buddy: settings.buddy,
                    onPlayAgain: { startGame(with: settings) },
                    onChangeSettings: showSettings
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.5), value: stage)
        .preferredColorScheme(.light)
    }

    func startGame(with newSettings: GameSettings) {
        let newQuestions = Question.generate(tables: newSettings.tables, count: newSettings.questionCount)
        guard newQuestions.isEmpty == false else { return }

        settings = newSettings
        questions = newQuestions
        score = 0
        missed = []
        stage = .playing
    }

    func finishGame(score: Int, missed: [Question]) {
        self.score = score
        self.missed = missed
        stage = .results
    }

    func showSettings() {
        stage = .settings
    }
}

#Preview {
    ContentView()
}
