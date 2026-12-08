import SwiftUI

/// Asks the questions one at a time and keeps score.
struct GameView: View {
    let questions: [Question]
    let buddy: String
    let onFinish: (_ score: Int, _ missed: [Question]) -> Void
    let onQuit: () -> Void

    /// Which question in `questions` we're on right now.
    @State private var questionNumber = 0
    @State private var typedAnswer = ""
    @State private var score = 0
    @State private var missed = [Question]()

    /// `nil` while the player is still typing; `true` or `false` once they've checked.
    @State private var wasCorrect: Bool?
    @State private var showingQuitAlert = false

    private let cheers = ["You can do it!", "Take your time!", "Think hard!", "I believe in you!", "What do you think?"]
    private let praises = ["Awesome! 🎉", "You're a star! ⭐️", "Super smart! 🧠", "Nailed it! 💪", "Wow, yes! 🙌", "Perfect! 🌈"]
    private let keypadRows = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]

    private var currentQuestion: Question {
        questions[questionNumber]
    }

    private var isLastQuestion: Bool {
        questionNumber == questions.count - 1
    }

    var body: some View {
        VStack(spacing: 16) {
            header

            // Use a tall layout if it fits, otherwise side-by-side (e.g. phone in landscape).
            ViewThatFits(in: .vertical) {
                VStack(spacing: 20) {
                    buddyRow
                    questionCard
                    keypad
                }

                HStack(alignment: .top, spacing: 20) {
                    VStack(spacing: 16) {
                        buddyRow
                        questionCard
                    }
                    keypad
                }
            }
            // Take up the rest of the screen, keeping the game centered in it.
            .frame(maxHeight: .infinity)
        }
        .padding()
        .frame(maxWidth: 600)
        .sensoryFeedback(.success, trigger: score)
        .sensoryFeedback(.error, trigger: missed.count)
        .alert("Stop this game?", isPresented: $showingQuitAlert) {
            Button("Keep playing", role: .cancel) { }
            Button("Stop", role: .destructive, action: onQuit)
        } message: {
            Text("Your score for this game won't be saved.")
        }
    }

    // MARK: - Pieces of the screen

    private var header: some View {
        HStack(spacing: 14) {
            Button {
                showingQuitAlert = true
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(ChunkyButtonStyle(color: .white, textColor: .gray, cornerRadius: 16))
            .accessibilityLabel("Stop game")

            VStack(alignment: .leading, spacing: 6) {
                Text("Question \(questionNumber + 1) of \(questions.count)")
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())

                progressBar
            }

            Text("⭐️ \(score)")
                .font(.system(.title2, design: .rounded, weight: .heavy))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .shadow(color: .black.opacity(0.2), radius: 0, y: 2)
        }
    }

    private var progressBar: some View {
        let answered = questionNumber + (wasCorrect == nil ? 0 : 1)
        let fraction = Double(answered) / Double(questions.count)

        return Capsule()
            .fill(.white.opacity(0.35))
            .frame(height: 14)
            .overlay(alignment: .leading) {
                GeometryReader { geo in
                    Capsule()
                        .fill(.yellow)
                        .frame(width: geo.size.width * fraction)
                }
            }
    }

    private var buddyRow: some View {
        HStack(spacing: 18) {
            Text(buddy)
                .font(.system(size: 64))
                // Jump for joy whenever the score goes up…
                .keyframeAnimator(initialValue: 0.0, trigger: score) { content, y in
                    content.offset(y: y)
                } keyframes: { _ in
                    KeyframeTrack {
                        SpringKeyframe(-45, duration: 0.2)
                        SpringKeyframe(0, duration: 0.5, spring: .bouncy)
                    }
                }
                // …and shake head on a wrong answer.
                .keyframeAnimator(initialValue: 0.0, trigger: missed.count) { content, x in
                    content.offset(x: x)
                } keyframes: { _ in
                    KeyframeTrack {
                        LinearKeyframe(-12, duration: 0.07)
                        LinearKeyframe(12, duration: 0.07)
                        LinearKeyframe(-8, duration: 0.07)
                        LinearKeyframe(8, duration: 0.07)
                        LinearKeyframe(0, duration: 0.07)
                    }
                }

            ZStack(alignment: .leading) {
                // An invisible two-line placeholder keeps the bubble the same
                // height for short and long messages, so the screen doesn't jump.
                Text(verbatim: "Line one\nLine two")
                    .hidden()

                Text(bubbleText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .font(.system(.title3, design: .rounded, weight: .bold))
            .foregroundStyle(Color.ink)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .leading) {
                // A little tail pointing at the buddy.
                RoundedRectangle(cornerRadius: 3)
                    .fill(.white)
                    .frame(width: 18, height: 18)
                    .rotationEffect(.degrees(45))
                    .offset(x: -7)
            }
            .background(.white, in: .rect(cornerRadius: 20))
            .animation(nil, value: bubbleText)
        }
    }

    private var bubbleText: String {
        switch wasCorrect {
        case nil:
            cheers[questionNumber % cheers.count]
        case true?:
            praises[questionNumber % praises.count]
        case false?:
            "Oops! \(currentQuestion.text) = \(currentQuestion.answer). You'll get the next one!"
        }
    }

    private var questionCard: some View {
        HStack(spacing: 10) {
            Text("\(currentQuestion.left)")
                .foregroundStyle(Color.forNumber(currentQuestion.left))
            Text("×")
            Text("\(currentQuestion.right)")
                .foregroundStyle(Color.forNumber(currentQuestion.right))
            Text("=")

            Text(typedAnswer.isEmpty ? "?" : typedAnswer)
                .foregroundStyle(typedAnswer.isEmpty ? .gray.opacity(0.5) : Color.ink)
                .contentTransition(.numericText())
                .frame(minWidth: 100)
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(answerBoxColor.opacity(0.15), in: .rect(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(answerBoxColor, lineWidth: 4)
                }
        }
        .font(.system(size: 52, weight: .black, design: .rounded))
        .foregroundStyle(Color.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .cardStyle()
        // A new id for each question makes SwiftUI slide the old card out and the new one in.
        .id(questionNumber)
        .transition(.push(from: .trailing))
    }

    private var answerBoxColor: Color {
        switch wasCorrect {
        case nil: .blue
        case true?: .green
        case false?: .red
        }
    }

    private var keypad: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 12) {
            ForEach(keypadRows, id: \.self) { row in
                GridRow {
                    ForEach(row, id: \.self) { digit in
                        digitKey(digit)
                    }
                }
            }

            GridRow {
                Button(action: deleteDigit) {
                    Image(systemName: "delete.left.fill")
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(ChunkyButtonStyle(color: .gray))
                .disabled(typedAnswer.isEmpty)
                .accessibilityLabel("Delete")

                digitKey(0)

                Button(action: checkAnswer) {
                    Image(systemName: "checkmark")
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(ChunkyButtonStyle(color: .green))
                .disabled(typedAnswer.isEmpty)
                .accessibilityLabel("Check answer")
            }
        }
        .frame(maxWidth: 420)
        .disabled(wasCorrect != nil)
        .overlay {
            if wasCorrect != nil {
                Button(action: nextQuestion) {
                    Text(isLastQuestion ? "See my stars! 🌟" : "Next ➜")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                }
                .buttonStyle(ChunkyButtonStyle(color: .orange, cornerRadius: 28))
                .transition(.scale.combined(with: .opacity))
            }
        }
    }

    private func digitKey(_ digit: Int) -> some View {
        Button {
            press(digit)
        } label: {
            Text("\(digit)")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .frame(maxWidth: .infinity, minHeight: 40)
        }
        .buttonStyle(ChunkyButtonStyle(color: .forNumber(digit + 2)))
    }

    // MARK: - Game logic

    private func press(_ digit: Int) {
        // The biggest answer is 12 × 12 = 144, so three digits is plenty.
        guard typedAnswer.count < 3 else { return }

        withAnimation(.snappy) {
            if typedAnswer == "0" {
                typedAnswer = "\(digit)"
            } else {
                typedAnswer += "\(digit)"
            }
        }
    }

    private func deleteDigit() {
        guard typedAnswer.isEmpty == false else { return }

        withAnimation(.snappy) {
            _ = typedAnswer.removeLast()
        }
    }

    private func checkAnswer() {
        guard let answer = Int(typedAnswer), wasCorrect == nil else { return }

        withAnimation(.spring) {
            if answer == currentQuestion.answer {
                score += 1
                wasCorrect = true
            } else {
                missed.append(currentQuestion)
                wasCorrect = false
            }
        }
    }

    private func nextQuestion() {
        // Only move on once this question has been answered. Without this, a quick
        // double tap on "Next" (while it fades out) would skip a question entirely.
        guard wasCorrect != nil else { return }

        if isLastQuestion {
            onFinish(score, missed)
        } else {
            withAnimation(.spring) {
                questionNumber += 1
                typedAnswer = ""
                wasCorrect = nil
            }
        }
    }
}

#Preview {
    ZStack {
        PlayfulBackground()
        GameView(
            questions: Question.generate(tables: [7, 8], count: 5),
            buddy: "🦁",
            onFinish: { _, _ in },
            onQuit: { }
        )
    }
}
