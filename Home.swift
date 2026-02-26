import SwiftUI

struct HomeView: View {
    
    // MARK: - Animation States
    @State private var pulseScale: CGFloat = 1.0
    @State private var outerRingOpacity: Double = 0.15
    @State private var outerRingScale: CGFloat = 1.0
    @State private var innerRingOpacity: Double = 0.25
    @State private var innerRingScale: CGFloat = 1.0
    @State private var phoneOffset: CGFloat = 0
    @State private var phoneOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    @State private var showModeSheet = false
    @State private var showHistory = false
    
    // MARK: - Constants
    private let primaryIndigo = Color.indigo
    private let iconSize: CGFloat = 144
    private let circleBaseSize: CGFloat = 200
    
    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                // MARK: - Title
                VStack(spacing: 20) {
                    Text("Make the call")
                        .font(.system(size: 38, weight: .bold, design: .default))
                        .foregroundColor(.primary)
                    
                    Text("Take your time — You're in control")
                        .font(.system(size: 20, weight: .regular, design: .default))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(8)
                }
                .opacity(textOpacity)
                .padding(.top, 112)
                .padding(.bottom, 52)
                
                // MARK: - Animated Phone Icon
                ZStack {
                    Circle()
                        .stroke(primaryIndigo.opacity(outerRingOpacity), lineWidth: 1.5)
                        .frame(width: circleBaseSize + 60, height: circleBaseSize + 60)
                        .scaleEffect(outerRingScale)
                    
                    Circle()
                        .stroke(primaryIndigo.opacity(innerRingOpacity), lineWidth: 2)
                        .frame(width: circleBaseSize + 28, height: circleBaseSize + 28)
                        .scaleEffect(innerRingScale)
                    
                    Circle()
                        .fill(primaryIndigo.opacity(0.08))
                        .frame(width: circleBaseSize, height: circleBaseSize)
                        .scaleEffect(pulseScale)
                    
                    Image(systemName: "phone.connection.fill")
                        .font(.system(size: iconSize * 0.5, weight: .medium))
                        .foregroundStyle(primaryIndigo)
                        .scaleEffect(pulseScale)
                        .offset(x: -2, y: phoneOffset)
                }
                .opacity(phoneOpacity)
                .padding(.top, 32)
                
                Spacer()
                
                // MARK: - Start Button
                Button(action: {
                    showModeSheet = true
                }) {
                    Text("Start")
                        .font(.system(size: 17, weight: .semibold, design: .default))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(primaryIndigo)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 4)
                .opacity(buttonOpacity)
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("History") {
                    showHistory = true
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(primaryIndigo)
                .disabled(showModeSheet)
            }
        }
        .navigationDestination(isPresented: $showHistory) {
            HistoryView()
        }
        .onAppear {
            startEntryAnimations()
        }
        .overlay {
            if showModeSheet {
                ModeSelectSheet(isPresented: $showModeSheet)
            }
        }
    }   // ← body 닫힘
    
    // MARK: - Animations
    
    private func startEntryAnimations() {
        withAnimation(.easeOut(duration: 0.7).delay(0.2)) { textOpacity = 1 }
        withAnimation(.easeOut(duration: 0.8).delay(0.5)) { phoneOpacity = 1 }
        withAnimation(.easeOut(duration: 0.6).delay(0.8)) { buttonOpacity = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            startIdleAnimations()
        }
    }
    
    private func startIdleAnimations() {
        withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
            pulseScale = 1.05
        }
        withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
            outerRingScale = 1.12
            outerRingOpacity = 0.07
        }
        withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
            innerRingScale = 1.06
            innerRingOpacity = 0.18
        }
        withAnimation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true)) {
            phoneOffset = -4
        }
    }
}   // ← struct 닫힘
