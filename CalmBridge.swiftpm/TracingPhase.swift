import SwiftUI

// MARK: - Phase 3: Bilateral Movement Tracing
struct TracingPhase: View {
    @Binding var phase: Int
    @State private var pathProgress: CGFloat = 0
    @State private var currentShapeIndex: Int = 0 // 0: Circle, 1: Triangle, 2: Square
    @State private var isTracing = false
    
    let shapes = ["Circle", "Triangle", "Square"]
    
    var body: some View {
        VStack(spacing: 25) {
            VStack(spacing: 12) {
                Text("Bilateral Movement")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundColor(AppTheme.deepNavy)
                
                Text(instructionText)
                    .font(.system(.body, design: .rounded))
                    .foregroundColor(AppTheme.softText.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            
            ZStack {
                // Background Track
                shapePath(progress: 1.0)
                    .stroke(AppTheme.deepNavy.opacity(0.05), style: StrokeStyle(lineWidth: 30, lineCap: .round, lineJoin: .round))
                
                // Active Trace
                shapePath(progress: pathProgress)
                    .stroke(AppTheme.sageGreen, style: StrokeStyle(lineWidth: 26, lineCap: .round, lineJoin: .round))
                
                // Interaction Layer
                GeometryReader { geo in
                    let size = geo.size
                    let currentPos = pointOnPath(progress: pathProgress, in: size)
                    
                    // Handle
                    Circle()
                        .fill(AppTheme.sageGreen)
                        .frame(width: 40, height: 40)
                        .position(currentPos)
                        .shadow(color: .black.opacity(0.15), radius: isTracing ? 10 : 4)
                        .scaleEffect(isTracing ? 1.2 : 1.0)
                    
                    // "Start" Hint
                    if pathProgress < 0.05 && !isTracing {
                        Text("DRAG")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .padding(6)
                            .background(AppTheme.sageGreen)
                            .clipShape(Capsule())
                            .position(x: currentPos.x, y: currentPos.y - 45)
                    }
                    
                    // Gesture area
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    handleDrag(location: value.location, size: size)
                                }
                                .onEnded { _ in
                                    handleDragEnded()
                                }
                        )
                }
            }
            .frame(width: 280, height: 280)
            
            Spacer()
            
            HStack(spacing: 20) {
                Button {
                    withAnimation(.spring()) {
                        currentShapeIndex = (currentShapeIndex + 1) % shapes.count
                        pathProgress = 0
                        isTracing = false
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("Next Shape")
                    }
                    .font(.headline)
                    .padding()
                    .foregroundColor(AppTheme.deepNavy)
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(radius: 5)
                }
                
                Button {
                    phase = 4
                } label: {
                    Text(pathProgress > 0.98 ? "Finish Exercise" : "Skip Movement")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.vertical, 18)
                        .frame(maxWidth: .infinity)
                        .background(pathProgress > 0.98 ? AppTheme.deepNavy : AppTheme.deepNavy.opacity(0.5))
                        .cornerRadius(22)
                }
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    var instructionText: String {
        switch currentShapeIndex {
        case 0: return "Slowly trace the circle."
        case 1: return "Follow the triangle edges."
        default: return "Carefully trace the square."
        }
    }
    
    // MARK: - Paths & Math
    
    func shapePath(progress: CGFloat) -> AnyShape {
        switch currentShapeIndex {
        case 0: return AnyShape(CircleStartingAtTop().trim(from: 0, to: progress))
        case 1: return AnyShape(TriangleShape().trim(from: 0, to: progress))
        default: return AnyShape(SquareStartingAtTopCenter().trim(from: 0, to: progress))
        }
    }
    
    func pointOnPath(progress: CGFloat, in size: CGSize) -> CGPoint {
        switch currentShapeIndex {
        case 0: // Circle starting at top
            let angle = (progress * 2 * .pi) - (.pi / 2)
            let r = size.width / 2
            return CGPoint(x: size.width/2 + r * cos(angle), y: size.height/2 + r * sin(angle))
        case 1: // Triangle starting at top
            return trianglePoint(progress: progress, size: size)
        default: // Square starting at top-center
            return squarePoint(progress: progress, size: size)
        }
    }
    
    func trianglePoint(progress: CGFloat, size: CGSize) -> CGPoint {
        let p1 = CGPoint(x: size.width/2, y: 0)
        let p2 = CGPoint(x: size.width, y: size.height)
        let p3 = CGPoint(x: 0, y: size.height)
        if progress < 1/3 { return lerp(p1, p2, progress * 3) }
        else if progress < 2/3 { return lerp(p2, p3, (progress - 1/3) * 3) }
        else { return lerp(p3, p1, (progress - 2/3) * 3) }
    }
    
    func squarePoint(progress: CGFloat, size: CGSize) -> CGPoint {
        let w = size.width
        let h = size.height
        let p1 = CGPoint(x: w/2, y: 0) // Top Center
        let p2 = CGPoint(x: w, y: 0)   // Top Right
        let p3 = CGPoint(x: w, y: h)   // Bottom Right
        let p4 = CGPoint(x: 0, y: h)   // Bottom Left
        let p5 = CGPoint(x: 0, y: 0)   // Top Left
        
        let seg = 1.0 / 4.4 // 4 full sides + 2 half sides (total 4) or just 8 segments
        // Let's simplify: 8 segments of 0.125
        if progress < 0.125 { return lerp(p1, p2, progress / 0.125) }
        else if progress < 0.375 { return lerp(p2, p3, (progress - 0.125) / 0.25) }
        else if progress < 0.625 { return lerp(p3, p4, (progress - 0.375) / 0.25) }
        else if progress < 0.875 { return lerp(p4, p5, (progress - 0.625) / 0.25) }
        else { return lerp(p5, p1, (progress - 0.875) / 0.125) }
    }
    
    func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }
    
    func handleDrag(location: CGPoint, size: CGSize) {
        let currentPos = pointOnPath(progress: pathProgress, in: size)
        let dist = hypot(location.x - currentPos.x, location.y - currentPos.y)
        if dist < 60 || isTracing {
            isTracing = true
            updateProgress(location: location, size: size)
        }
    }
    
    func updateProgress(location: CGPoint, size: CGSize) {
        let center = CGPoint(x: size.width/2, y: size.height/2)
        var newProgress: CGFloat = 0
        
        if currentShapeIndex == 0 {
            let angle = atan2(location.y - center.y, location.x - center.x)
            var normalized = (angle + .pi/2) / (2 * .pi)
            if normalized < 0 { normalized += 1 }
            newProgress = normalized
        } else {
            // Precise projection for polygon segments
            let points: [CGPoint]
            if currentShapeIndex == 1 {
                points = [CGPoint(x: size.width/2, y: 0), CGPoint(x: size.width, y: size.height), CGPoint(x: 0, y: size.height), CGPoint(x: size.width/2, y: 0)]
            } else {
                let w = size.width; let h = size.height
                points = [CGPoint(x: w/2, y: 0), CGPoint(x: w, y: 0), CGPoint(x: w, y: h), CGPoint(x: 0, y: h), CGPoint(x: 0, y: 0), CGPoint(x: w/2, y: 0)]
            }
            newProgress = findNearestProgress(location, points: points)
        }
        
        if abs(newProgress - pathProgress) < 0.2 || (pathProgress > 0.9 && newProgress < 0.1) {
            pathProgress = newProgress
        }
    }
    
    func findNearestProgress(_ p: CGPoint, points: [CGPoint]) -> CGFloat {
        var bestT: CGFloat = 0
        var minDist: CGFloat = .infinity
        let totalLen = points.enumerated().dropFirst().reduce(0.0) { $0 + hypot($1.element.x - points[$1.offset-1].x, $1.element.y - points[$1.offset-1].y) }
        var currentLen: CGFloat = 0
        
        for i in 0..<points.count-1 {
            let a = points[i]; let b = points[i+1]
            let segLen = hypot(b.x - a.x, b.y - a.y)
            let v = CGPoint(x: b.x - a.x, y: b.y - a.y)
            let w = CGPoint(x: p.x - a.x, y: p.y - a.y)
            let t = max(0, min(1, (w.x*v.x + w.y*v.y) / (segLen*segLen)))
            let proj = CGPoint(x: a.x + t*v.x, y: a.y + t*v.y)
            let d = hypot(p.x - proj.x, p.y - proj.y)
            if d < minDist {
                minDist = d
                bestT = (currentLen + t * segLen) / totalLen
            }
            currentLen += segLen
        }
        return bestT
    }
    
    func handleDragEnded() {
        isTracing = false
        if pathProgress < 0.97 {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { pathProgress = 0 }
        } else {
            withAnimation(.spring()) { pathProgress = 1.0 }
        }
    }
}

// MARK: - Dedicated Shapes for Alignment
struct CircleStartingAtTop: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(center: CGPoint(x: rect.midX, y: rect.midY), radius: rect.width/2, startAngle: .degrees(-90), endAngle: .degrees(270), clockwise: false)
        return path
    }
}

struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct SquareStartingAtTopCenter: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        return path
    }
}
