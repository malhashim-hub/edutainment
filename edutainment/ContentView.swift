//
//  ContentView.swift
//  edutainment
//
//  Created by Mohammed Alhashim on 07/12/2026.
//

import SwiftUI

// ContentView is the "boss" of the app.
// It decides which screen to show.

enum Screen {
    case settings, game, results
}

struct ContentView: View {
    
    @State private var screen = Screen.settings
    
    // All the questions for this game. We make them when the game starts.
    @State private var questions = [Question]()
    
    @State private var finalScore = 0
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.cyan, .purple], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            switch screen {
            case .settings:
                // We give SettingsView a function to call when the player taps "Start".
                SettingsView(onStart: startGame)
            case .game:
                // We give GameView the questions, and a function to call when the game is over.
                GameView(questions: questions, onGameOver: endGame)
            case .results:
                ResultsView(score: finalScore, total: questions.count, onPlayAgain: playAgain)
            }
                
        }
    }
    
    // SettingsView calls this when the player taps "Start".
    func startGame(tables: Set<Int>, numberOfQuestions: Int) {
        // Make a deck with every possible question.
        var allQuestions = [Question]()
        
        // Make the new questions, one at a time.
        for first in tables {
            for second in 1...12 {
                allQuestions.append(Question(text: "\(first) × \(second)", answer: first * second))
            }
        }
        
        allQuestions.shuffle()
        
        questions = Array(allQuestions.prefix(numberOfQuestions))
        
        withAnimation {
            screen = .game
        }
    }
    
    func endGame(score: Int) {
        finalScore = score
        
        withAnimation {
            screen = .results
        }
    }
    
    func playAgain() {
        
        withAnimation {
            screen = .settings
        }
    }
}

#Preview {
    ContentView()
}
