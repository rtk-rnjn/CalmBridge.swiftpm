import SwiftUI

struct ReassuranceFlow: View {
    @Binding var currentState: AppState
    @State private var currentIndex = 0
    let phrases = [
        "This panic is temporary.",
        "Your body is safe; it is only misfiring an alarm.",
        "Wait a few minutes. This adrenaline will pass.",
        "You are back. You are present. You are okay.",
        "You are the master of your mind and body."
    ]
    var body: some View {
        VStack(spacing: 30) {
            VStack(spacing: 8) {
                Text("Things to Remember")
                    .font(.system(.headline, design: .rounded).weight(.black))
                    .foregroundColor(AppTheme.sageGreen)
                Text("Take a deep breath. You are doing great.")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
            }
            .padding(.top, 20)
            
            Spacer()
            ZStack {
                ForEach(0..<phrases.count, id: \.self) { i in
                    if i == currentIndex {
                        VStack(spacing: 20) {
                            Image(systemName: "quote.bubble.fill")
                                .font(.system(size: 40))
                                .foregroundColor(AppTheme.sageGreen.opacity(0.6))
                            Text(phrases[i])
                                .font(.system(.title2, design: .rounded).weight(.bold))
                                .foregroundColor(AppTheme.deepNavy)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 30)
                        }
                        .padding(40)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 30)
                                .fill(Color.white)
                                .shadow(color: Color.black.opacity(0.05), radius: 15, y: 10)
                        )
                        .padding(30)
                        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity)))
                    }
                }
            }
            .frame(height: 350)
            Spacer()
            Button {
                if currentIndex < phrases.count - 1 {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { currentIndex += 1 }
                } else {
                    currentState = .home
                }
            } label: {
                Text(currentIndex < phrases.count - 1 ? "Take this in" : "I am back")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.sageGreen)
                    .cornerRadius(25)
                    .shadow(color: AppTheme.sageGreen.opacity(0.3), radius: 10, y: 5)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
}
