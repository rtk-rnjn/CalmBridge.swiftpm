import SwiftUI

// MARK: - Priority Helping Mode
struct HelpingOtherFlow: View {
    @Binding var currentState: AppState
    @State private var priorityIndex = 0
    
    let priorities = [
        ("Slow Down", "Speak half as fast as you feel like speaking. Your calm is contagious.", "gauge.with.dots.needle.bottom.100percent"),
        ("Breathing Check", "Ask them gently: 'Can you try to breathe with me?' Avoid making it a command.", "wind"),
        ("The Environment", "Quickly scan for onlookers or bright lights. Create a quiet 'safety bubble'.", "person.3.sequence.fill"),
        ("Physical Anchor", "Offer them a cold water bottle or a heavy object to hold. Physical weight grounds the brain.", "drop.fill"),
        ("Simple Phrases", "Say things like: 'You're doing great' or 'I am right here.' Avoid 'Why?' questions.", "quote.bubble.fill")
    ]
    
    @State private var showingSyncTool = false
    @State private var syncPulse = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.dustyBlue.ignoresSafeArea()
                
                VStack(spacing: 30) {
                    if showingSyncTool {
                        VStack(spacing: 40) {
                            Text("Visual Breathing Sync")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                    .frame(width: 150, height: 150)
                                
                                Circle()
                                    .fill(Color.white.opacity(0.3))
                                    .frame(width: syncPulse ? 240 : 80, height: syncPulse ? 240 : 80)
                                    .animation(.easeInOut(duration: syncPulse ? 4 : 6).repeatForever(autoreverses: true), value: syncPulse)
                                
                                Text(syncPulse ? "INHALE" : "EXHALE")
                                    .font(.system(.title, design: .rounded).weight(.black))
                                    .foregroundColor(.white)
                            }
                            .frame(height: 250) // Concentric pulse container
                            .onAppear { syncPulse = true }
                            
                            Text("Hold your phone up. Ask them to watch the circle and breathe with it.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        .transition(.move(edge: .top).combined(with: .opacity))
                    } else {
                        VStack(spacing: 25) {
                            Image(systemName: priorities[priorityIndex].2)
                                .font(.system(size: 80))
                                .foregroundColor(.white)
                                .transition(.scale.combined(with: .opacity))
                            
                            Text(priorities[priorityIndex].0)
                                .font(.system(size: 42, weight: .black, design: .rounded))
                                .multilineTextAlignment(.center)
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                            
                            Divider().background(Color.white.opacity(0.5)).padding(.horizontal, 60)
                            
                            VStack(spacing: 12) {
                                Text("GOAL")
                                    .font(.caption.bold())
                                    .foregroundColor(.white.opacity(0.7))
                                
                                Text(priorities[priorityIndex].1)
                                    .font(.system(.title3, design: .rounded))
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 35)
                                    .lineSpacing(4)
                            }
                        }
                        .padding(30)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(35)
                        .padding(20)
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                        .id(priorityIndex)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 12) {
                        Button {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                if showingSyncTool {
                                    showingSyncTool = false
                                } else if priorityIndex < priorities.count - 1 {
                                    priorityIndex += 1
                                } else {
                                    currentState = .home
                                }
                            }
                        } label: {
                            HStack {
                                Text(showingSyncTool ? "Back to Guide" : (priorityIndex < priorities.count - 1 ? "Step Completed" : "Support Complete"))
                                Image(systemName: showingSyncTool ? "arrow.left.circle.fill" : "checkmark.circle.fill")
                            }
                            .font(.headline)
                            .foregroundColor(AppTheme.deepNavy)
                            .padding(.vertical, 20)
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .cornerRadius(22)
                            .shadow(radius: 5)
                        }
                        
                        if !showingSyncTool {
                            Button {
                                withAnimation(.spring()) { showingSyncTool = true }
                            } label: {
                                Text("Use Visual Breathing Sync")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.vertical, 20)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.white.opacity(0.2))
                                    .cornerRadius(22)
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 20)
                    
                    if !showingSyncTool {
                        HStack(spacing: 8) {
                            ForEach(0..<priorities.count, id: \.self) { i in
                                Capsule()
                                    .fill(i == priorityIndex ? Color.white : Color.white.opacity(0.4))
                                    .frame(width: i == priorityIndex ? 30 : 8, height: 8)
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle(showingSyncTool ? "Breathing Sync" : "Support Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { 
                        withAnimation { currentState = .home }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "house.fill")
                            Text("Home").fontWeight(.bold)
                        }
                        .font(.system(.subheadline, design: .rounded))
                    }
                }
            }
        }
    }
}
