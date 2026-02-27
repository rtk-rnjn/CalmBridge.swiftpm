import SwiftUI

// MARK: - Self Panic Flow
struct SelfPanicFlow: View {
    @Binding var currentState: AppState
    @State private var phase: Int = 1
    @State private var groundingLevelIndex: Int = 0 
    @State private var showingScience = false
    
    var currentScienceContent: (String, String) {
        switch phase {
        case 1: 
            return ("Vagus Nerve Stimulation", "Controlled 4-4-6 breathing helps re-activate your Parasympathetic Nervous System, lowering your heart rate and ending the 'fight or flight' response.")
        case 2: 
            let levels = ["Sight", "Touch", "Hearing", "Smell", "Taste"]
            let reasons = [
                "Capturing visuals forces your brain to categorize external data, pulling focus away from internal panic.",
                "Tactile sensations anchor your nervous system by providing immediate, undeniable physical feedback.",
                "Audio focus requires cognitive processing that competes with the noise of anxious thoughts.",
                "Olfactory senses are directly linked to the emotional brain; intentional smelling can bypass panic loops.",
                "Taste requires the highest level of sensory integration, effectively grounding you in the present moment."
            ]
            // Clamp groundingLevelIndex to avoid out of bounds
            let idx = min(max(groundingLevelIndex, 0), levels.count - 1)
            return ("Sense: \(levels[idx])", reasons[idx])
        case 3: 
            return ("Bilateral Brain Activity", "Tracing simple shapes requires both hemispheres of your brain to coordinate. This activity effectively pulls awareness away from internal panic loops.")
        default: 
            return ("Restoration", "You have successfully navigated back to a state of calm. Your body is safe.")
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Group {
                    switch phase {
                    case 1: BreathingPhase(phase: $phase)
                    case 2: GroundingPhase(phase: $phase, currentLevel: $groundingLevelIndex)
                    case 3: TracingPhase(phase: $phase)
                    case 4: ReassuranceFlow(currentState: $currentState)
                    default: EmptyView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(phaseTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { currentState = .home } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "house.fill")
                            Text("Cancel").fontWeight(.bold)
                        }
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(AppTheme.deepNavy)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        ForEach(1...4, id: \.self) { i in
                            Circle()
                                .fill(i <= phase ? AppTheme.deepNavy : AppTheme.deepNavy.opacity(0.1))
                                .frame(width: 8, height: 8)
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if phase < 4 {
                        Button { 
                            showingScience = true 
                        } label: {
                            Image(systemName: "info.circle.fill")
                                .font(.title3)
                                .foregroundColor(AppTheme.deepNavy.opacity(0.6))
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingScience) {
            ScienceSheet(title: currentScienceContent.0, description: currentScienceContent.1)
        }
    }
    
    var phaseTitle: String {
        switch phase {
        case 1: return "Breathing"
        case 2: return "Grounding"
        case 3: return "Movement"
        case 4: return "Reassurance"
        default: return ""
        }
    }
}

// MARK: - Helpers
struct ScienceSheet: View {
    let title: String
    let description: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 25) {
            Capsule().frame(width: 40, height: 6).opacity(0.1).padding(.top)
            
            Image(systemName: "brain.head.profile")
                .font(.system(size: 70))
                .foregroundColor(AppTheme.deepNavy)
            
            Text(title)
                .font(.title2.bold())
            
            Text(description)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .foregroundColor(.secondary)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
            
            Button { dismiss() } label: {
                Text("I Understand")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.deepNavy)
                    .cornerRadius(20)
            }
            .padding()
            .buttonStyle(PlainButtonStyle())
        }
        .presentationDetents([.medium])
    }
}
