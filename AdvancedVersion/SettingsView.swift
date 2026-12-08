import SwiftUI

/// Lets the player pick a buddy, which tables to practice, and how many questions.
struct SettingsView: View {
    @State private var settings: GameSettings
    let onStart: (GameSettings) -> Void

    /// `onStart` is stored and called later when the player taps "Let's go",
    /// so it has to be marked `@escaping`.
    init(settings: GameSettings, onStart: @escaping (GameSettings) -> Void) {
        // Start from whatever the player chose last time.
        _settings = State(initialValue: settings)
        self.onStart = onStart
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                title
                buddyPicker
                tablePicker
                questionCountPicker

                Button {
                    onStart(settings)
                } label: {
                    Text("Let's go! 🚀")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(color: .green, cornerRadius: 28))
                .disabled(settings.tables.isEmpty)
            }
            .padding()
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .sensoryFeedback(.selection, trigger: settings.tables)
        .sensoryFeedback(.selection, trigger: settings.questionCount)
        .sensoryFeedback(.selection, trigger: settings.buddy)
    }

    private var title: some View {
        VStack(spacing: 4) {
            Text("Times Table Zoo")
                .font(.system(size: 40, weight: .black, design: .rounded))
            Text("Practice multiplying with an animal friend!")
                .font(.system(.headline, design: .rounded))
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.2), radius: 0, y: 3)
        .multilineTextAlignment(.center)
        .padding(.top)
    }

    private var buddyPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("1. Pick a buddy")

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 8) {
                ForEach(GameSettings.buddies, id: \.self) { buddy in
                    let isChosen = settings.buddy == buddy

                    Button {
                        withAnimation(.bouncy) {
                            settings.buddy = buddy
                        }
                    } label: {
                        Text(buddy)
                            .font(.system(size: 40))
                            .padding(6)
                            .background(Circle().fill(isChosen ? Color.yellow.opacity(0.6) : .clear))
                            .scaleEffect(isChosen ? 1.15 : 0.9)
                            .opacity(isChosen ? 1 : 0.6)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var tablePicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionTitle("2. Which tables?")

                Spacer()

                let hasAll = settings.tables == GameSettings.allTables
                Button(hasAll ? "Clear" : "Pick all") {
                    withAnimation(.bouncy) {
                        settings.tables = hasAll ? [] : GameSettings.allTables
                    }
                }
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .tint(.purple)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60), spacing: 10)], spacing: 14) {
                ForEach(GameSettings.allTables.sorted(), id: \.self) { table in
                    let isOn = settings.tables.contains(table)

                    Button {
                        withAnimation(.bouncy) {
                            toggle(table)
                        }
                    } label: {
                        Text("\(table)")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ChunkyButtonStyle(
                        color: isOn ? .forNumber(table) : Color(white: 0.9),
                        textColor: isOn ? .white : .gray
                    ))
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }

            if settings.tables.isEmpty {
                Text("Tap at least one table to play!")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var questionCountPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("3. How many questions?")

            HStack(spacing: 12) {
                ForEach(GameSettings.questionCounts, id: \.self) { count in
                    let isChosen = settings.questionCount == count

                    Button {
                        withAnimation(.bouncy) {
                            settings.questionCount = count
                        }
                    } label: {
                        Text("\(count)")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ChunkyButtonStyle(
                        color: isChosen ? .orange : Color(white: 0.9),
                        textColor: isChosen ? .white : .gray
                    ))
                    .accessibilityAddTraits(isChosen ? .isSelected : [])
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func toggle(_ table: Int) {
        if settings.tables.contains(table) {
            settings.tables.remove(table)
        } else {
            settings.tables.insert(table)
        }
    }
}

#Preview {
    ZStack {
        PlayfulBackground()
        SettingsView(settings: GameSettings()) { _ in }
    }
}
