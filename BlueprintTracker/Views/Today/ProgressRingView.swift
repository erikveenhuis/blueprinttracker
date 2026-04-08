import SwiftUI

struct ProgressRingView: View {
    let completed: Int
    let total: Int
    var lineWidth: CGFloat = 8
    var size: CGFloat = 60

    private var progress: Double {
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(.separator), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [.green, .green.opacity(0.6), .green],
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(duration: 0.6, bounce: 0.3), value: progress)

            VStack(spacing: 0) {
                Text("\(completed)")
                    .font(.system(size: size * 0.3, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                Text("/\(total)")
                    .font(.system(size: size * 0.16, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(completed) of \(total) steps completed")
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}

#Preview {
    ProgressRingView(completed: 7, total: 10, size: 80)
}
