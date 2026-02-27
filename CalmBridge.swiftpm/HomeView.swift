import SwiftUI

// MARK: - Home View
struct HomeView: View {
    @Binding var currentState: AppState
    @State private var showingEducation = false
    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
            
            VStack(spacing: 15) {
                Image(systemName: "bridge")
                    .font(.system(size: 70))
                    .foregroundColor(AppTheme.deepNavy)
                
                Text("CalmBridge")
                    .font(.system(.largeTitle, design: .rounded))
                    .fontWeight(.black)
                    .foregroundColor(AppTheme.deepNavy)
            }
            .padding(.bottom, 20)
            
            VStack(spacing: 18) {
                MainButton(
                    title: "I Need Help",
                    subTitle: "Restore your calm step-by-step",
                    icon: "wind",
                    color: AppTheme.sageGreen
                ) {
                    currentState = .selfPanic
                }
                
                MainButton(
                    title: "Helping Someone",
                    subTitle: "Step-by-step assistant mode",
                    icon: "hand.raised.fill",
                    color: AppTheme.dustyBlue
                ) {
                    currentState = .helpingOther
                }
                
                MainButton(
                    title: "The Vault",
                    subTitle: "Visual safe place & memories",
                    icon: "lock.shield.fill",
                    color: AppTheme.mutedLavender
                ) {
                    currentState = .vault
                }
            }
            .padding(.horizontal, 25)
            
            Spacer()
            
            Button {
                showingEducation = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "brain.head.profile")
                    Text("The Science of Calm")
                }
                .font(.system(.subheadline, design: .rounded).weight(.bold))
                .foregroundColor(AppTheme.deepNavy)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.05), radius: 10, y: 5)
                )
            }
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $showingEducation) {
            EducationView()
        }
    }
}

// MARK: - Ambient Background
struct AmbientBackground: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            AppTheme.background
            
            Circle()
                .fill(AppTheme.sageGreen.opacity(0.12))
                .frame(width: 450, height: 450)
                .offset(x: animate ? 120 : -100, y: animate ? -180 : 130)
                .blur(radius: 90)
            
            Circle()
                .fill(AppTheme.dustyBlue.opacity(0.12))
                .frame(width: 380, height: 380)
                .offset(x: animate ? -130 : 110, y: animate ? 160 : -140)
                .blur(radius: 90)
        }
        .onAppear {
            withAnimation(AppTheme.liquidAnimation) {
                animate = true
            }
        }
    }
}

// MARK: - Components
struct MainButton: View {
    let title: String
    let subTitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.25))
                        .frame(width: 56, height: 56)
                    Image(systemName: icon)
                        .font(.system(size: 26, weight: .bold))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.bold)
                    Text(subTitle)
                        .font(.system(.caption, design: .rounded))
                        .opacity(0.85)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .black))
                    .opacity(0.3)
            }
            .padding(24)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 32)
                        .fill(color)
                    
                    // Subtle glass highlight
                    RoundedRectangle(cornerRadius: 32)
                        .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                    
                    // Soft bottom glow
                    RoundedRectangle(cornerRadius: 32)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.15), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .shadow(color: color.opacity(0.3), radius: 15, x: 0, y: 10)
            )
            .foregroundColor(.white)
        }
    }
}
