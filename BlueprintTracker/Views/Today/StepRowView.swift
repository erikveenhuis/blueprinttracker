import SwiftUI

struct StepRowView: View {
    let step: ProtocolStep
    let isCompleted: Bool
    let onToggle: () -> Void

    @State private var animateCheck = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(duration: 0.4, bounce: 0.3)) {
                animateCheck.toggle()
            }
            onToggle()
        }) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? step.category.color.opacity(0.2) : Color(.tertiarySystemFill))
                        .frame(width: 40, height: 40)

                    Image(systemName: step.icon)
                        .font(.system(.callout).weight(.semibold))
                        .foregroundStyle(isCompleted ? step.category.color : .secondary)
                }

                Text(step.title)
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(isCompleted ? .primary : .secondary)
                    .strikethrough(isCompleted, color: .secondary.opacity(0.5))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer()

                ZStack {
                    Circle()
                        .strokeBorder(isCompleted ? Color.clear : Color(.separator), lineWidth: 2)
                        .frame(width: 28, height: 28)

                    if isCompleted {
                        Circle()
                            .fill(step.category.color)
                            .frame(width: 28, height: 28)
                            .overlay {
                                Image(systemName: "checkmark")
                                    .font(.system(.caption).bold())
                                    .foregroundStyle(.white)
                            }
                            .scaleEffect(animateCheck ? 1.2 : 1.0)
                            .animation(.spring(duration: 0.3, bounce: 0.5), value: animateCheck)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isCompleted
                        ? step.category.color.opacity(0.06)
                        : Color(.quaternarySystemFill))
            }
        }
        .buttonStyle(.plain)
        .sensoryFeedback(isCompleted ? .success : .impact(flexibility: .soft), trigger: isCompleted)
        .accessibilityLabel("\(step.title), \(isCompleted ? "completed" : "not completed")")
        .accessibilityHint("Double tap to toggle")
    }
}

#Preview {
    VStack(spacing: 8) {
        StepRowView(step: ProtocolStep.allAvailableSteps[0], isCompleted: true) {}
        StepRowView(step: ProtocolStep.allAvailableSteps[4], isCompleted: false) {}
        StepRowView(step: ProtocolStep.allAvailableSteps[8], isCompleted: true) {}
    }
    .padding()
    .background(Color(red: 0.04, green: 0.09, blue: 0.16))
}
