import SwiftUI
import AVFoundation
import SwiftData

// MARK: - TTS Speaker

private class TTSSpeaker: ObservableObject {
    private let synth = AVSpeechSynthesizer()

    func speak(_ text: String) {
        synth.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.52
        synth.speak(utterance)
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
    }
}

struct CallingView: View {

    let scenario: ScenarioData
    let mode: PracticeMode
    let tension: Int
    let concerns: [String]
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var navPath: NavigationPathHolder
    @StateObject private var tts = TTSSpeaker()

    @State private var isConnected = false
    @State private var secondsElapsed = 0
    @State private var callTimer: Timer? = nil
    @State private var isDoneEnabled = false
    @State private var isHolding = false

    // 대화 진행
    @State private var currentLineIndex = 0
    @State private var displayedText = ""
    @State private var isShowingLine = false
    @State private var typingTimer: Timer? = nil

    // 유저 턴
    @State private var userTurnOpacity: Double = 0
    @State private var scriptOpacity: Double = 0
    @State private var currentUserText = ""
    @State private var currentUserKeywords: [String] = []

    // 완료 화면
    @State private var isPracticeComplete = false
    @State private var completeOpacity: Double = 0
    @State private var emojiOpacity: Double = 1

    // WrapUp 화면
    @State private var showWrapUp = false
    @State private var wrapUpOpacity: Double = 0

    // 중복 방지
    @State private var hasStarted = false
    @State private var hasSaved = false

    // 버튼 영역
    @State private var controlsOpacity: Double = 1

    private let gradientTop    = Color(red: 0x2F/255, green: 0x4A/255, blue: 0x77/255)
    private let gradientBottom = Color(red: 0x28/255, green: 0x42/255, blue: 0x6D/255)
    private let primaryIndigo  = Color.indigo

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [gradientTop, gradientBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - 타이머 / Calling...
                Group {
                    if isConnected {
                        Text(timeString(secondsElapsed))
                    } else {
                        Text("Calling...")
                    }
                }
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(UIColor.systemGray3))
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.top, 48)
                .animation(nil, value: isConnected)

                // MARK: - Partner Role Name
                Text(formattedPartnerRole)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 12)

                // MARK: - Emoji
                Text(scenario.mood)
                    .font(.system(size: 97, weight: .semibold))
                    .scaleEffect(isConnected ? (52.0 / 97.0) : 1.0, anchor: .top)
                    .frame(maxWidth: .infinity)
                    .frame(height: isConnected ? 52 : 97, alignment: .top)
                    .padding(.top, isConnected ? 24 : 44)
                    .opacity(emojiOpacity)
                    .animation(.easeInOut(duration: 0.9), value: isConnected)
                    .animation(.easeOut(duration: 0.4), value: emojiOpacity)

                if isPracticeComplete {

                    // MARK: - Practice Complete
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(Color(UIColor.systemGreen))
                                .frame(width: 44, height: 44)
                            Image(systemName: "checkmark")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        Text("Practice Complete")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(y: -4)
                    .opacity(completeOpacity)

                } else {

                    // MARK: - 파트너 대사 (이모지 아래 70)
                    Text(displayedText)
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 40)
                        .padding(.top, 70)
                        .opacity(isShowingLine && isConnected ? 1 : 0)

                    // MARK: - ✦ + Your Turn (파트너 대사 아래 58)
                    VStack(spacing: 0) {
                        SparkleIcon()
                            .frame(width: 24, height: 24)
                        Text("Your Turn")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.top, 8)
                    }
                    .padding(.top, 58)
                    .frame(maxWidth: .infinity)
                    .opacity(userTurnOpacity)

                    // MARK: - Script / Keywords 박스 (Your Turn 아래 20)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(mode == .script ? "Script" : "Keywords")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)

                        Text(mode == .script ? currentUserText : currentUserKeywords.joined(separator: " / "))
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(16)
                            .frame(width: 345, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(UIColor.systemGray5).opacity(0.10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(Color.white.opacity(0.20), lineWidth: 1)
                                    )
                            )
                    }
                    .padding(.top, 32)
                    .frame(maxWidth: .infinity)
                    .opacity(scriptOpacity)

                    Spacer()
                }

                // MARK: - 버튼 영역
                ZStack(alignment: .bottom) {

                    // Hold
                    HStack {
                        VStack(spacing: 6) {
                            Button(action: { isHolding = true }) {
                                Circle()
                                    .fill(primaryIndigo)
                                    .frame(width: 57, height: 57)
                                    .overlay(
                                        Image(systemName: "pause.fill")
                                            .font(.system(size: 22, weight: .regular))
                                            .foregroundColor(.white)
                                    )
                            }
                            Text("Hold")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.white)
                        }
                        Spacer()
                    }
                    .padding(.leading, calcButtonLeading())
                    .padding(.bottom, 48)

                    // End
                    VStack(spacing: 6) {
                        Button(action: {
                            callTimer?.invalidate()
                            typingTimer?.invalidate()
                            tts.stop()
                            print("📵 [Call] Ended by user at \(timeString(secondsElapsed))")
                            navPath.shouldGoHome = true
                            dismiss()
                        }) {
                            Circle()
                                .fill(Color(red: 0xEB/255, green: 0x00/255, blue: 0x00/255))
                                .frame(width: 80, height: 80)
                                .overlay(
                                    Image(systemName: "phone.fill")
                                        .font(.system(size: 28, weight: .regular))
                                        .foregroundColor(.white)
                                        .rotationEffect(.degrees(135))
                                )
                        }
                        Text("End")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 48)

                    // Done
                    HStack {
                        Spacer()
                        VStack(spacing: 6) {
                            Button(action: { handleDoneTapped() }) {
                                Circle()
                                    .fill(isDoneEnabled ? primaryIndigo : primaryIndigo.opacity(0.30))
                                    .frame(width: 57, height: 57)
                                    .overlay(
                                        Image(systemName: "arrow.up")
                                            .font(.system(size: 22, weight: .regular))
                                            .foregroundColor(isDoneEnabled ? .white : Color(UIColor.systemGray4))
                                    )
                            }
                            .disabled(!isDoneEnabled)
                            Text("Done")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.trailing, calcButtonLeading())
                    .padding(.bottom, 48)
                }
                .frame(maxWidth: .infinity)
                .opacity(controlsOpacity)
            }

            // MARK: - Hold 오버레이
            if isHolding {
                HoldOverlay(isHolding: $isHolding)
                    .transition(.opacity)
            }

            // MARK: - WrapUp 오버레이
            if showWrapUp {
                WrapUpView(
                    scenario: scenario,
                    mode: mode,
                    tension: tension,
                    concerns: concerns,
                    onConfirm: { note in
                        guard !hasSaved else { return }
                        hasSaved = true
                        showWrapUp = false  // 즉시 제거해서 중복 탭 원천 차단

                        // 1. SwiftData 저장 (NavigationStack 안 → modelContext 정상)
                        let record = PracticeRecord(
                            title: scenario.title,
                            partnerRole: scenario.partnerRole,
                            goal: scenario.goal,
                            mood: scenario.mood,
                            tension: tension,
                            concerns: concerns,
                            mode: mode == .script ? "script" : "prompt",
                            note: note
                        )
                        modelContext.insert(record)
                        do {
                            try modelContext.save()
                            print("💾 [Data] Saved — \(record.title) | tension:\(record.tension) | note:\(note.isEmpty ? "(empty)" : note)")
                        } catch {
                            print("❌ [Data] Save failed: \(error)")
                        }

                        callTimer?.invalidate()
                        tts.stop()
                        print("✅ [WrapUp] Complete — returning to Home")

                        // 2. 현재 화면 스냅샷
                        let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
                        let window = windowScene?.windows.first(where: { $0.isKeyWindow }) ?? windowScene?.windows.first
                        var snapshotView: UIView? = nil
                        if let window = window {
                            let renderer = UIGraphicsImageRenderer(bounds: window.bounds)
                            let image = renderer.image { _ in
                                window.drawHierarchy(in: window.bounds, afterScreenUpdates: false)
                            }
                            let iv = UIImageView(image: image)
                            iv.frame = window.bounds
                            window.addSubview(iv)
                            snapshotView = iv
                        }

                        // 3. CallingView pop → SummaryView가 shouldGoHome 감지해서 연쇄 dismiss
                        navPath.shouldGoHome = true
                        UIView.setAnimationsEnabled(false)
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            UIView.setAnimationsEnabled(true)
                            UIView.animate(withDuration: 1.0, delay: 0.05) {
                                snapshotView?.alpha = 0
                            } completion: { _ in
                                snapshotView?.removeFromSuperview()
                            }
                        }
                    }
                )
                .opacity(wrapUpOpacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: isHolding)
        .navigationBarHidden(true)
        .onAppear {
            guard !hasStarted else { return }
            hasStarted = true
            print("📞 [Session] Started — \(scenario.title) | Mode: \(mode == .script ? "Script" : "Prompt") | Partner: \(scenario.partnerRole)")
            let callingDuration = Double.random(in: 1.0...3.0)
            DispatchQueue.main.asyncAfter(deadline: .now() + callingDuration) {
                withAnimation { isConnected = true }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                print("✅ [Call] Connected")
                callTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    guard !isHolding else { return }
                    secondsElapsed += 1
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    startCurrentLine()
                }
            }
        }
        .onDisappear {
            callTimer?.invalidate()
            typingTimer?.invalidate()
            tts.stop()
        }
    }

    // MARK: - 대사 진행

    private func startCurrentLine() {
        guard currentLineIndex < scenario.dialogue.count else {
            // 모든 대사 완료
            tts.stop()
            isPracticeComplete = true
            print("🏁 [Session] Practice Complete — \(scenario.title)")
            withAnimation(.easeIn(duration: 0.4)) {
                completeOpacity = 1
            }
            // 2초 후 WrapUp으로 디졸브
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                showWrapUp = true
                withAnimation(.easeInOut(duration: 0.5)) {
                    completeOpacity = 0
                    wrapUpOpacity = 1
                }
            }
            return
        }
        let line = scenario.dialogue[currentLineIndex]
        guard line.isPartner else { return }

        // 유저 턴 숨기기
        withAnimation(.easeOut(duration: 0.3)) { userTurnOpacity = 0 }
        isDoneEnabled = false

        displayedText = ""
        isShowingLine = true

        let fullText = line.text
        var charIndex = fullText.startIndex

        let totalLines = scenario.dialogue.count
        print("🗣 [Partner] Line \(currentLineIndex + 1)/\(totalLines): \"\(fullText.replacingOccurrences(of: "\n", with: " "))\"")

        // TTS: \n을 공백으로 변환해서 자연스럽게 읽기
        tts.speak(fullText.replacingOccurrences(of: "\n", with: " "))

        typingTimer?.invalidate()
        typingTimer = Timer.scheduledTimer(withTimeInterval: 0.035, repeats: true) { t in
            guard !isHolding else { return }
            if charIndex < fullText.endIndex {
                displayedText.append(fullText[charIndex])
                charIndex = fullText.index(after: charIndex)
            } else {
                t.invalidate()
                // 타이핑 완료 1초 후 → 유저 턴
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    currentLineIndex += 1
                    enterUserTurn()
                }
            }
        }
    }

    private func enterUserTurn() {
        guard currentLineIndex < scenario.dialogue.count else { return }
        let line = scenario.dialogue[currentLineIndex]
        guard !line.isPartner else { return }

        currentUserText = line.text
        currentUserKeywords = line.keywords

        let hint = mode == .script ? "\"\(line.text)\"" : "[\(line.keywords.joined(separator: ", "))]"
        print("👤 [User] Turn \(currentLineIndex + 1) — \(hint)")

        withAnimation(.easeIn(duration: 0.5)) { userTurnOpacity = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeIn(duration: 0.5)) { scriptOpacity = 1 }
            withAnimation { isDoneEnabled = true }
        }
    }

    // MARK: - Done 탭

    private func handleDoneTapped() {
        isDoneEnabled = false
        tts.stop()
        print("✔️ [User] Done — advancing to line \(currentLineIndex + 2)")

        let isLastTurn = currentLineIndex + 1 >= scenario.dialogue.count

        // 파트너 대사 + 유저 턴 디졸브 (마지막 턴이면 이모지도 함께)
        withAnimation(.easeOut(duration: 0.4)) {
            userTurnOpacity = 0
            scriptOpacity = 0
            isShowingLine = false
            if isLastTurn {
                emojiOpacity = 0
                controlsOpacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            displayedText = ""
        }

        // 1~3초 랜덤 후 다음 파트너 대사 (마지막 턴은 1초 빠르게)
        let delay = isLastTurn ? Double.random(in: 0.0...2.0) : Double.random(in: 1.0...3.0)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            currentLineIndex += 1
            startCurrentLine()
        }
    }

    // MARK: - Helpers

    private var formattedPartnerRole: String {
        let words = scenario.partnerRole.split(separator: " ").map(String.init)
        guard words.count >= 3 else { return scenario.partnerRole }
        return words.prefix(2).joined(separator: " ") + "\n" + words.dropFirst(2).joined(separator: " ")
    }

    private func calcButtonLeading() -> CGFloat {
        UIScreen.main.bounds.width / 2 - 40 - 80 / 2 - 57
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - Sparkle Icon

struct SparkleIcon: View {
    var body: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let cy = size.height / 2
            let outerR: CGFloat = size.width / 2
            let innerR: CGFloat = outerR * 0.382
            let points = 4
            var path = Path()
            for i in 0 ..< points * 2 {
                let angle = CGFloat(i) * .pi / CGFloat(points) - .pi / 2
                let r = i.isMultiple(of: 2) ? outerR : innerR
                let x = cx + r * cos(angle)
                let y = cy + r * sin(angle)
                if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                else       { path.addLine(to: CGPoint(x: x, y: y)) }
            }
            path.closeSubpath()
            context.fill(path, with: .color(.indigo))
        }
    }
}

// MARK: - Hold Overlay

struct HoldOverlay: View {

    @Binding var isHolding: Bool

    @State private var countdown = 5
    @State private var holdTimer: Timer? = nil
    @State private var progress: CGFloat = 0.0

    private let totalSeconds = 5
    private let circleSize: CGFloat = 128
    private let strokeWidth: CGFloat = 7

    var body: some View {
        ZStack {
            Color.black.opacity(0.40)
                .ignoresSafeArea()

            Color.clear
                .background(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 290)

                ZStack {
                    Circle()
                        .stroke(
                            Color.gray.opacity(0.40),
                            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                        )
                        .frame(width: circleSize, height: circleSize)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            Color.indigo,
                            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                        )
                        .frame(width: circleSize, height: circleSize)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1.0), value: progress)

                    Text("\(countdown)")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.white)
                }

                Text("Take a breath...")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundColor(.white)
                    .padding(.top, 20)

                Spacer()
            }
        }
        .onAppear {
            progress = 1.0 / CGFloat(totalSeconds)
            holdTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { t in
                if countdown > 1 {
                    countdown -= 1
                    progress = CGFloat(totalSeconds - countdown + 1) / CGFloat(totalSeconds)
                } else {
                    t.invalidate()
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isHolding = false
                    }
                }
            }
        }
        .onDisappear {
            holdTimer?.invalidate()
        }
    }
}
