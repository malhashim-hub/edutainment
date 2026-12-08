//
//  GameView.swift
//  edutainment
//
//  Created by Mohammed Alhashim on 07/12/2026.
//

import SwiftUI

// The game screen: asks the questions one by one and keeps the score.
struct GameView: View {
    // Things ContentView gives us
    let questions: [Question]
    let onGameOver: (Int) -> Void

    // Things this screen keeps track of
    @State private var questionNumber = 0    // which question we're on (0 is the first one)
    @State private var typedAnswer = ""      // the digits the player has typed so far
    @State private var score = 0
    @State private var hasAnswered = false   // becomes true after the player taps ✓
    @State private var feedback = ""         // "Correct!" or "Oops!..."
    @State private var animal = "🐶"
    @State private var isCorrect = false

    let animals = ["🐶", "🐱", "🦁", "🐼", "🐸", "🐵", "🐰", "🦊", "🐧", "🐨"]

    var body: some View {
        VStack(spacing: 16) {
            // Progress and score at the top
            HStack {
                Text("Question \(questionNumber + 1) of \(questions.count)")
                Spacer()
                Text("⭐️ \(score)")
            }
            .font(.title3.bold())
            .foregroundStyle(.white)

            Spacer()

            // The animal asking the question. It grows a little when you answer.
            Text(animal)
                .font(.system(size: 70))
                .scaleEffect(hasAnswered ? 1.3 : 1)
                .animation(.spring(duration: 0.3, bounce: 0.6), value: hasAnswered)

            Text("\(questions[questionNumber].text) = ?")
                .font(.system(size: 50, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            // The box showing what the player typed
            Text(typedAnswer)
                .font(.system(size: 50, weight: .bold, design: .rounded))
                .frame(width: 150, height: 80)
                .background(hasAnswered && !isCorrect ? .bar : .regularMaterial)
                .foregroundStyle(hasAnswered ? .green : .primary)
                .clipShape(.rect(cornerRadius: 20))

            Spacer()

            // Before answering: show the number pad.
            // After answering: show the feedback and a "Next" button.
            if hasAnswered {
                Text(feedback)
                    .font(.largeTitle.bold())
                    .foregroundStyle(isCorrect ? .green : .red)
                    

                Button {
                    nextQuestion()
                } label: {
                    Text("Next ➜")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.orange)
                        .clipShape(.rect(cornerRadius: 20))
                }
            } else {
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        numberButton(1)
                        numberButton(2)
                        numberButton(3)
                    }
                    HStack(spacing: 10) {
                        numberButton(4)
                        numberButton(5)
                        numberButton(6)
                    }
                    HStack(spacing: 10) {
                        numberButton(7)
                        numberButton(8)
                        numberButton(9)
                    }
                    HStack(spacing: 10) {
                        Button {
                            deleteDigit()
                        } label: {
                            KeyLabel(text: "⌫", color: .gray)
                        }

                        numberButton(0)

                        Button {
                            checkAnswer()
                        } label: {
                            KeyLabel(text: "✓", color: .green)
                        }
                        .disabled(typedAnswer.isEmpty)
                        .opacity(typedAnswer.isEmpty ? 0.5 : 1)
                    }
                }
            }
        }
        .padding()
    }

    // Makes one orange number button. We use it 10 times above.
    func numberButton(_ number: Int) -> some View {
        Button {
            press(number)
        } label: {
            KeyLabel(text: "\(number)", color: .orange)
        }
    }

    // Adds a digit to the answer: pressing 5 then 6 makes "56".
    func press(_ number: Int) {
        // The biggest answer is 12 × 12 = 144, so 3 digits is enough.
        if typedAnswer.count < 3 {
            typedAnswer += "\(number)"
        }
    }

    // Removes the last digit typed.
    func deleteDigit() {
        if typedAnswer.isEmpty == false {
            typedAnswer.removeLast()
        }
    }

    func checkAnswer() {
        let correctAnswer = questions[questionNumber].answer
        let playerAnswer = Int(typedAnswer) ?? 0   // turn "56" into the number 56

        if playerAnswer == correctAnswer {
            score += 1
            feedback = "Correct! 🎉"
            isCorrect = true
        } else {
            feedback = "Oops! It's \(correctAnswer)"
            typedAnswer = String(correctAnswer)
            isCorrect = false
        }

        hasAnswered = true
    }

    func nextQuestion() {
        if questionNumber + 1 == questions.count {
            // That was the last question, so the game is over.
            onGameOver(score)
        } else {
            // Get ready for the next question.
            questionNumber += 1
            typedAnswer = ""
            hasAnswered = false
            animal = animals.randomElement() ?? "🐶"
        }
    }
}

// How every key on the number pad looks. (Like FlagImage in Guess the Flag.)
struct KeyLabel: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 34, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: 90, height: 64)
            .background(color)
            .clipShape(.rect(cornerRadius: 16))
    }
}

#Preview {
    ZStack {
        Color.purple
            .ignoresSafeArea()

        GameView(
            questions: [
                Question(text: "7 × 8", answer: 56),
                Question(text: "3 × 4", answer: 12)
            ],
            onGameOver: { _ in }
        )
    }
}
