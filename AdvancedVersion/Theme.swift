import SwiftUI

extension Color {
    /// A bright color for each number, so every times table has its own look.
    static func forNumber(_ number: Int) -> Color {
        let palette: [Color] = [.red, .orange, .yellow, .green, .mint, .teal, .cyan, .blue, .indigo, .purple, .pink]
        return palette[abs(number) % palette.count]
    }

    /// Dark text color used on the white cards.
    static let ink = Color(white: 0.2)
}

/// A big, chunky, 3D-looking button that squishes down when tapped.
struct ChunkyButtonStyle: ButtonStyle {
    var color: Color
    var textColor: Color = .white
    var cornerRadius: CGFloat = 20

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed

        configuration.label
            .font(.system(.title2, design: .rounded, weight: .heavy))
            .foregroundStyle(textColor)
            .shadow(color: .black.opacity(0.2), radius: 0, y: 2)
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(color.gradient)
                    // A hard, darker shadow underneath makes the button look raised.
                    .shadow(color: color.mix(with: .black, by: 0.35), radius: 0, y: pressed ? 1 : 5)
            }
            .offset(y: pressed ? 4 : 0)
            .scaleEffect(pressed ? 0.97 : 1)
            .opacity(isEnabled ? 1 : 0.4)
            .animation(.spring(duration: 0.15), value: pressed)
    }
}

extension View {
    /// The white rounded panel used for each section of the app.
    func cardStyle() -> some View {
        self
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(.white.opacity(0.92), in: .rect(cornerRadius: 28))
            .shadow(color: .black.opacity(0.15), radius: 10, y: 6)
    }
}

/// Section heading text used inside cards.
struct SectionTitle: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.system(.title3, design: .rounded, weight: .bold))
            .foregroundStyle(Color.ink)
    }
}

/// A sky-colored gradient with big faded numbers scattered across it.
struct PlayfulBackground: View {
    private let decorations: [(symbol: String, x: Double, y: Double, size: Double, angle: Double)] = [
        ("×", 0.12, 0.06, 110, -15),
        ("7", 0.88, 0.14, 130, 12),
        ("3", 0.08, 0.38, 100, 20),
        ("×", 0.92, 0.48, 90, 25),
        ("9", 0.15, 0.72, 120, -10),
        ("★", 0.85, 0.80, 100, 15),
        ("5", 0.55, 0.95, 110, -20),
        ("★", 0.45, 0.25, 60, -5),
    ]

    var body: some View {
        LinearGradient(
            colors: [Color(red: 0.36, green: 0.78, blue: 1.0), Color(red: 0.6, green: 0.42, blue: 0.98)],
            startPoint: .top,
            endPoint: .bottom
        )
        .overlay {
            GeometryReader { geo in
                ForEach(decorations.indices, id: \.self) { index in
                    let item = decorations[index]

                    Text(item.symbol)
                        .font(.system(size: item.size, weight: .black, design: .rounded))
                        .foregroundStyle(.white.opacity(0.15))
                        .rotationEffect(.degrees(item.angle))
                        .position(x: geo.size.width * item.x, y: geo.size.height * item.y)
                }
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    ZStack {
        PlayfulBackground()

        Button("Tap me!") { }
            .buttonStyle(ChunkyButtonStyle(color: .orange))
    }
}
