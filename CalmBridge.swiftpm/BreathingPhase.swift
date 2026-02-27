import SwiftUI

// MARK: - Phase 1: Interactive Breathing
struct BreathingPhase: View {
    @Binding var phase: Int
    
    @State private var isPressing = false
    @State private var countdown = 4
    @State private var circleScale: CGFloat = 1.0
    @State private var instruction = "Hold to Inhale"
    @State private var timer: Timer?
    @State private var breathCount = 0
    @State private var holdPhase = false
    @State private var isExhaling = false
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Breath Control")
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundColor(AppTheme.deepNavy)
            
            Text(description)
                .font(.system(.body, design: .rounded))
                .foregroundColor(AppTheme.softText.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .frame(height: 60)
            
            Spacer()
            
            ZStack {
                Circle()
                    .stroke(AppTheme.sageGreen.opacity(0.15), lineWidth: 30)
                    .frame(width: 280, height: 280)
                
                Circle()
                    .fill(AppTheme.sageGreen)
                    .frame(width: 200, height: 200)
                    .scaleEffect(circleScale)
                    .shadow(color: AppTheme.sageGreen.opacity(0.4), radius: isPressing ? 30 : 10)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in
                                if !isPressing && !holdPhase && !isExhaling { startInhale() }
                            }
                            .onEnded { _ in
                                if isPressing || holdPhase {
                                    startExhale()
                                }
                            }
                    )
                
                VStack {
                    Text(instruction)
                        .font(.system(.headline, design: .rounded))
                    if isPressing || holdPhase || isExhaling {
                        Text("\(countdown)")
                            .font(.system(size: 44, weight: .black, design: .rounded))
                            .transition(.scale)
                    }
                }
                .foregroundColor(.white)
            }
            .animation(.interactiveSpring(response: 0.8, dampingFraction: 0.7), value: circleScale)
            
            Spacer()
            
            VStack(spacing: 15) {
                Text("\(breathCount)/3 Breaths Ready")
                    .font(.caption.bold())
                    .foregroundColor(AppTheme.sageGreen)
                
                Button {
                    phase = 2
                } label: {
                    Text("Continue Sequence")
                        .font(.system(.headline, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.vertical, 18)
                        .frame(maxWidth: .infinity)
                        .background(AppTheme.deepNavy)
                        .cornerRadius(22)
                }
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    var description: String {
        if breathCount >= 3 { return "Well done. You have taken control of your breath." }
        if isExhaling { return "Slowly breath out. Let the tension go." }
        if holdPhase { return "Keep holding... almost there." }
        if isPressing { return "Inhaling... keep holding." }
        return "Press and hold the circle to begin a 4 second inhale."
    }
    
    func startInhale() {
        isPressing = true
        instruction = "Inhaling"
        countdown = 4
        withAnimation(.easeInOut(duration: 4)) {
            circleScale = 1.5
        }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if countdown > 1 {
                countdown -= 1
            } else {
                startHoldPhase()
            }
        }
    }
    
    func startHoldPhase() {
        timer?.invalidate()
        holdPhase = true
        instruction = "Hold Breath"
        countdown = 4
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if countdown > 1 {
                countdown -= 1
            } else {
                instruction = "RELEASE NOW"
                countdown = 0
            }
        }
    }
    
    func startExhale() {
        timer?.invalidate()
        let wasReadyToExhale = (instruction == "RELEASE NOW" || (holdPhase && countdown == 0))
        
        isPressing = false
        holdPhase = false
        isExhaling = true
        instruction = "Exhaling"
        countdown = 6
        
        withAnimation(.easeInOut(duration: 6)) {
            circleScale = 1.0
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if countdown > 1 {
                countdown -= 1
            } else {
                finishCycle(success: wasReadyToExhale)
            }
        }
    }
    
    func finishCycle(success: Bool) {
        timer?.invalidate()
        isExhaling = false
        instruction = "Hold to Inhale"
        countdown = 4
        if success {
            breathCount += 1
        }
    }
}
