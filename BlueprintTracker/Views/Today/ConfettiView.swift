import SwiftUI

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var isAnimating = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .offset(
                            x: isAnimating ? particle.endX : geo.size.width / 2,
                            y: isAnimating ? particle.endY : -20
                        )
                        .opacity(isAnimating ? 0 : 1)
                }
            }
            .onAppear {
                particles = (0..<50).map { _ in
                    ConfettiParticle(
                        maxWidth: geo.size.width,
                        maxHeight: geo.size.height
                    )
                }
                withAnimation(.easeOut(duration: 2.0)) {
                    isAnimating = true
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct ConfettiParticle: Identifiable {
    let id = UUID()
    let color: Color
    let size: CGFloat
    let endX: CGFloat
    let endY: CGFloat

    init(maxWidth: CGFloat, maxHeight: CGFloat) {
        let colors: [Color] = [
            .green, .orange, .blue, .purple, .pink, .yellow, .mint, .cyan
        ]
        color = colors.randomElement() ?? .green
        size = CGFloat.random(in: 4...10)
        endX = CGFloat.random(in: -maxWidth * 0.3...maxWidth * 1.3)
        endY = CGFloat.random(in: maxHeight * 0.3...maxHeight * 1.2)
    }
}

struct CompletionBannerView: View {
    let streak: Int
    let onDismiss: () -> Void

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 20) {
                ConfettiView()
                    .frame(height: 200)
                    .clipped()

                VStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(.largeTitle))
                        .imageScale(.large)
                        .foregroundStyle(.green)
                        .symbolEffect(.bounce, value: scale)

                    Text("Protocol Complete!")
                        .font(.system(.title, design: .rounded).bold())

                    Text("You're on a \(streak)-day streak")
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.secondary)

                    Button {
                        onDismiss()
                    } label: {
                        Text("Continue")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundStyle(.green)
                    }
                    .padding(.top, 4)
                }
                .padding(30)
                .background {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.ultraThinMaterial)
                }
                .scaleEffect(scale)
                .opacity(opacity)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Protocol complete! You're on a \(streak) day streak.")
                .accessibilityAddTraits(.isModal)
            }
        }
        .accessibilityAction(.escape) { onDismiss() }
        .onAppear {
            withAnimation(.spring(duration: 0.6, bounce: 0.4)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

#Preview {
    CompletionBannerView(streak: 7) {}
}
