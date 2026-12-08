//
//  ResultsView.swift
//  edutainment
//
//  Created by Mohammed Alhashim on 07/12/2026.
//

import SwiftUI

struct ResultsView: View {
    let score: Int
    let total: Int
    let onPlayAgain: () -> Void

    var body: some View {
        VStack(spacing: 30) {
            
            Text("Well Done! 🎉")
                .font(.title)
                .fontWeight(.semibold)
            
            
            Text("You got \(score) out of \(total)")
                .font(.title3)
            
            //  a "Play again" button that calls onPlayAgain()
            Button {
                onPlayAgain()
            } label: {
                Text("Play again")
                    .font(.title.bold())
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.green)
                    .clipShape(.rect(cornerRadius: 20))
            }
            
        }
        .foregroundStyle(.white)
        .padding()
    }
}

#Preview {
    ZStack {
        Color.purple.ignoresSafeArea()
        ResultsView(score: 7, total: 10, onPlayAgain: { })
    }
}
