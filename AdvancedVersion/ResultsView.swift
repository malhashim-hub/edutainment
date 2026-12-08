import SwiftUI

/// Shows how the player did, the questions to practice, and lets them play again.
struct ResultsView: View {
    let score: Int
    let total: Int
    let missed: [Question]
    let buddy: String
    let onPlayAgain: () -> Void
    let onChangeSettings: () -> Void

    @State private var showStars = false

    /// 0 to 3 stars, depending on how many answers were right.
    private var starCount: Int {
        guard total > 0 else { return 0 }
        let fraction = Double(score) / Double(total)

        switch fraction {
        case 1: return 3
        case 0.7...: return 2
        case 0.4...: return 1
        default: return 0
        }
    }

    private var message: String {
        switch starCount {
        case 3: "Perfect score! You're a times table superstar!"
        case 2: "Great job! You're nearly perfect!"
        case 1: "Good work! A little more practice and you'll be a pro."
        default: "Every try makes your brain stronger. Let's play again!"
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(buddy)
                    .font(.system(size: 100))
                    // Keep the buddy dancing while this screen is showing.
                    .phaseAnimator([false, true]) { content, phase in
                        content
                            .rotationEffect(.degrees(phase ? 10 : -10))
                            .scaleEffect(phase ? 1.08 : 1)
                    } animation: { _ in
                        .easeInOut(duration: 0.5)
                    }
                    .padding(.top)

                HStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { index in
                        Image(systemName: "star.fill")
                            .foregroundStyle(index < starCount ? Color.yellow : Color.white.opacity(0.4))
                            .shadow(color: .orange.opacity(index < starCount ? 0.8 : 0), radius: 0, y: 4)
                            .scaleEffect(showStars ? 1 : 0.1)
                            .rotationEffect(.degrees(showStars ? 0 : -90))
                            .animation(.spring(bounce: 0.6).delay(0.3 + Double(index) * 0.25), value: showStars)
                    }
                }
                .font(.system(size: 60))
                .accessibilityElement()
                .accessibilityLabel("\(starCount) out of 3 stars")

                VStack(spacing: 8) {
                    Text("You got")
                        .font(.system(.title3, design: .rounded, weight: .bold))
                    Text("\(score) out of \(total)")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(Color.forNumber(score + 7))
                    Text(message)
                        .font(.system(.headline, design: .rounded))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(Color.ink)
                .cardStyle()

                if missed.isEmpty == false {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle("Let's remember these:")

                        ForEach(missed) { question in
                            HStack {
                                Text(question.text)
                                Spacer()
                                Text("= \(question.answer)")
                                    .foregroundStyle(.green)
                            }
                            .font(.system(.title2, design: .rounded, weight: .heavy))
                            .foregroundStyle(Color.ink)
                        }
                    }
                    .cardStyle()
                }

                Button(action: onPlayAgain) {
                    Text("Play again 🔁")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(color: .green, cornerRadius: 28))

                Button(action: onChangeSettings) {
                    Text("Change settings ⚙️")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(color: .blue, cornerRadius: 28))
            }
            .padding()
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            showStars = true
        }
    }
}

#Preview {
    ZStack {
        PlayfulBackground()
        ResultsView(
            score: 8,
            total: 10,
            missed: [Question(left: 7, right: 8), Question(left: 6, right: 9)],
            buddy: "🐼",
            onPlayAgain: { },
            onChangeSettings: { }
        )
    }
}
