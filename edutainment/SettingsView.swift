//
//  SettingsView.swift
//  edutainment
//
//  Created by Mohammed Alhashim on 07/12/2026.
//

import SwiftUI

// The first screen: the player picks the tables and how many questions.
struct SettingsView: View {
    // A function that ContentView gives us.
    // We call it when "Start" is tapped, and send back the two settings.
    let onStart: (Set<Int>, Int) -> Void

    @State private var selectedTables: Set<Int> = [2, 3, 4, 5]
    @State private var numberOfQuestions = 10

    let questionChoices = [5, 10, 20]

    var body: some View {
        VStack(spacing: 30) {
            Text("🦁 Times Tables 🐼")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            // The white card with the two settings
            VStack(alignment: .leading, spacing: 20) {
                Text("Which tables?")
                    .font(.title3)

                HStack {
                    ForEach(2...7, id: \.self) { number in
                        tableButton(number)
                    }
                }
                HStack {
                    ForEach(8...12, id: \.self) { number in
                        tableButton(number)
                    }
                }

                Text("How many questions?")
                    .font(.title3)

                Picker("How many questions?", selection: $numberOfQuestions) {
                    ForEach(questionChoices, id: \.self) { number in
                        Text("\(number)")
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding()
            .background(.regularMaterial)
            .clipShape(.rect(cornerRadius: 20))

            Button {
                // Send the settings back to ContentView.
                onStart(selectedTables, numberOfQuestions)
            } label: {
                Text("Start! 🚀")
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.green)
                    .clipShape(.rect(cornerRadius: 20))
            }
            .disabled(selectedTables.isEmpty)
            .opacity(selectedTables.isEmpty ? 0.25 : 1)
        }
        .padding()
    }
    
    func tableButton(_ number: Int) -> some View {
        Button {
            if selectedTables.contains(number){
                selectedTables.remove(number)
            } else{
                selectedTables.insert(number)
            }
        } label: {
            Text("\(number)")
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(selectedTables.contains(number) ? .green : .gray)
                .clipShape(.circle)
        }
    }
}



#Preview {
    ZStack {
        Color.purple
            .ignoresSafeArea()

        SettingsView(onStart: { tables, numberOfQuestions in
            print("Start with table \(tables), \(numberOfQuestions) questions")
        })
    }
}
