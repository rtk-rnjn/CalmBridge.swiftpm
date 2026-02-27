import SwiftUI

// MARK: - Education View
struct EducationView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    Text("The Logic of Calm")
                        .font(.system(.largeTitle, design: .rounded).weight(.black))
                        .foregroundColor(AppTheme.deepNavy)
                    
                    EduItem(title: "Misplaced Alarm", content: "A panic attack is your body's survival mechanism (Adrenaline) firing at the wrong time. It is uncomfortable but physically safe.", icon: "bell.fill")
                    
                    EduItem(title: "Motor Distraction", content: "By engaging in fine motor tasks (tracing) and sensory tasks (camera discovery), you force your brain to move control from the emotional Amygdala to the logical Prefrontal Cortex.", icon: "cpu.fill")
                    
                    EduItem(title: "Grounding Reality", content: "Focusing on physical sensations (Touch, Smell, Hear) stops the spiral of internal thoughts by demanding immediate environmental processing.", icon: "shield.righthalf.filled")
                }
                .padding()
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { dismiss() } label: {
                        Text("Done").bold()
                    }
                }
            }
        }
    }
}

struct EduItem: View {
    let title: String
    let content: String
    let icon: String
    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            Image(systemName: icon).font(.title).foregroundColor(AppTheme.sageGreen)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.headline)
                Text(content).font(.body).foregroundColor(.secondary)
            }
        }
    }
}
