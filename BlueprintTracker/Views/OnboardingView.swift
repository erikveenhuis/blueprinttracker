import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var currentPage = 0

    private let pages: [(icon: String, title: String, subtitle: String, color: Color)] = [
        (
            "leaf.fill",
            "Your Blueprint Protocol",
            "Track your daily wellness protocol and build lasting habits. Customize which steps to include.",
            .green
        ),
        (
            "flame.fill",
            "Streaks Keep You Going",
            "Complete all your steps each day to build your streak. Don't break the chain!",
            .orange
        ),
        (
            "bell.badge.fill",
            "Smart Reminders",
            "Get Duolingo-style nudges that adapt to your progress and keep you accountable.",
            .blue
        ),
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    VStack(spacing: 24) {
                        Spacer()

                        Image(systemName: page.icon)
                            .font(.system(size: 70))
                            .foregroundStyle(page.color)
                            .symbolEffect(.bounce, value: currentPage)

                        VStack(spacing: 12) {
                            Text(page.title)
                                .font(.system(.title, design: .rounded).bold())
                                .multilineTextAlignment(.center)

                            Text(page.subtitle)
                                .font(.system(.body, design: .rounded))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }

                        Spacer()
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .animation(.easeInOut(duration: 0.3), value: currentPage)

            Button {
                if currentPage < pages.count - 1 {
                    currentPage += 1
                } else {
                    Task {
                        await NotificationManager.shared.requestPermission()
                    }
                    onComplete()
                }
            } label: {
                Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(pages[currentPage].color)
                    }
                    .animation(.easeInOut(duration: 0.2), value: currentPage)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)

            Button("Skip") {
                Task {
                    await NotificationManager.shared.requestPermission()
                }
                onComplete()
            }
            .font(.system(.subheadline, design: .rounded))
            .foregroundStyle(.secondary)
            .padding(.bottom, 24)
            .opacity(currentPage < pages.count - 1 ? 1 : 0)
            .accessibilityHidden(currentPage >= pages.count - 1)
        }
        .interactiveDismissDisabled()
    }
}

#Preview {
    OnboardingView {}
}
