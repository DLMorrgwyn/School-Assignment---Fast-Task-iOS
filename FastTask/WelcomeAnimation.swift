import SwiftUI

struct WelcomeAnimation: View {
    // Defaults preserve the current FastTaskApp launch behaviour until
    // its loading-state connection is added.
    var shouldDepart: Bool = true
    var onDepartureFinished: () -> Void = {}

    @State private var welcomeScale: CGFloat = 0.15
    @State private var welcomeOpacity = 1.0

    @State private var fastTaskScale: CGFloat = 0.15
    @State private var fastTaskOpacity = 0.0

    @State private var circleScale: CGFloat = 0.01
    @State private var circleDarkness = 0.0
    @State private var circleOpacity = 0.0

    @State private var sloganOpacity = 0.0
    @State private var arrivalFinished = false
    @State private var departureStarted = false

    private var textGradient: LinearGradient {
        LinearGradient(
            colors: [.cyan, .blue, .indigo, .blue, .cyan],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    Color(red: 0.80, green: 0.835, blue: 0.973),
                    Color(red: 0.80, green: 0.835, blue: 0.973)
                ],
                center: .center,
                startRadius: 30,
                endRadius: 500
            )
            .ignoresSafeArea()
            .ignoresSafeArea()

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.cyan.opacity(0.20),
                            Color.cyan.opacity(0.30),
                            Color.cyan.opacity(0.45),
                            Color.cyan.opacity(0.60),
                            Color.blue.opacity(0.65),
                            Color.blue.opacity(0.75),
                            Color.blue.opacity(0.85),
                            Color.indigo.opacity(0.85),
                            Color.indigo.opacity(0.95),
                            Color.indigo
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 40
                    )
                )
                .overlay {
                    Circle()
                        .fill(Color.indigo.opacity(circleDarkness))
                }
                .frame(width: 80, height: 80)
                .scaleEffect(circleScale)
                .opacity(circleOpacity)
                .allowsHitTesting(false)

            VStack(spacing: 10) {
                Text("Welcome to")
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .foregroundStyle(textGradient)
                    .scaleEffect(welcomeScale)
                    .opacity(welcomeOpacity)

                Text("Fast Task")
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                    .foregroundStyle(textGradient)
                    .scaleEffect(fastTaskScale)
                    .opacity(fastTaskOpacity)

                Text("Life is so complicated,\ngetting your tasks done shouldn't be!")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(textGradient)
                    .multilineTextAlignment(.center)
                    .opacity(sloganOpacity)
                    .padding(.top, 16)
            }
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal)
        }
        .task {
            await animateArrival()
        }
        .onChange(of: shouldDepart) { _, _ in
            beginDepartureIfReady()
        }
    }

    private func animateArrival() async {
        try? await Task.sleep(for: .milliseconds(100))

        withAnimation(.easeOut(duration: 1.2)) {
            welcomeScale = 1.0
            welcomeOpacity = 1.0
        }

        try? await Task.sleep(for: .seconds(0.3))
        fastTaskOpacity = 1.0
        try? await Task.sleep(for: .milliseconds(100))

        withAnimation(.easeOut(duration: 1.2)) {
            fastTaskScale = 1.0
        }

        // Wait for the title to reach normal size before showing the slogan.
        try? await Task.sleep(for: .seconds(1.2))

        withAnimation(.easeIn(duration: 0.4)) {
            sloganOpacity = 1.0
        }
        try? await Task.sleep(for: .seconds(0.4))

        arrivalFinished = true
        beginDepartureIfReady()
    }

    private func beginDepartureIfReady() {
        guard shouldDepart, arrivalFinished, !departureStarted else { return }
        departureStarted = true

        Task {
            await animateDeparture()
        }
    }

    private func animateDeparture() async {
        // Original expanding-circle effect; only triggered after success
        // when the parent later supplies shouldDepart: false/true as appropriate.
        withAnimation(.easeIn(duration: 2.7)) {
            circleScale = 32.0
            circleDarkness = 1.0
            circleOpacity = 1.0
        }

        withAnimation(.linear(duration: 2.2)) {
            welcomeScale = 6.0
            fastTaskScale = 6.0
            welcomeOpacity = 0.0
            fastTaskOpacity = 0.0
            sloganOpacity = 0.0
        }

        try? await Task.sleep(for: .seconds(2.7))
        onDepartureFinished()
    }
}
