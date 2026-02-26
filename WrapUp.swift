import SwiftUI
import SwiftData

// MARK: - WrapUpView

struct WrapUpView: View {

    let scenario: ScenarioData
    let mode: PracticeMode
    let tension: Int
    let concerns: [String]
    let onConfirm: () -> Void
    var isReadOnly: Bool = false
    var existingNote: String = ""
    var record: PracticeRecord? = nil

    @Environment(\.modelContext) private var modelContext
    @State private var noteText = ""
    @FocusState private var isEditorFocused: Bool
    @State private var isEditingNote: Bool = false

    private let primaryIndigo = Color.indigo
    private let sidePadding: CGFloat = 24

    private func saveRecord() {
        let record = PracticeRecord(
            title: scenario.title,
            partnerRole: scenario.partnerRole,
            goal: scenario.goal,
            mood: scenario.mood,
            tension: tension,
            concerns: concerns,
            mode: mode == .script ? "script" : "prompt",
            note: noteText
        )
        modelContext.insert(record)
        do {
            try modelContext.save()
            let concernsStr = concerns.isEmpty ? "none" : concerns.joined(separator: ", ")
            print("💾 [Data] Saved — \(record.title) | \(record.mode) | Tension: \(record.tension) | Concerns: \(concernsStr) | Note: \(noteText.isEmpty ? "(empty)" : noteText)")
        } catch {
            print("❌ [Data] Save failed: \(error)")
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // MARK: - 모드 아이콘
                    Image(systemName: mode == .script
                          ? "text.quote"
                          : "bubble.left.and.text.bubble.right.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(primaryIndigo)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 52)

                    // MARK: - 시나리오 타이틀
                    Text(scenario.title)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 16)

                    // MARK: - Note to myself
                    HStack(alignment: .center, spacing: 6) {
                        Text("Note to Self")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        if isReadOnly {
                            Button(action: {
                                isEditingNote = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                    isEditorFocused = true
                                }
                            }) {
                                Image(systemName: "pencil")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.indigo)
                                    .frame(width: 24, height: 24)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        } else {
                            Text("(Optional)")
                                .font(.system(size: 8, weight: .semibold))
                                .foregroundColor(Color(UIColor.systemGray))
                        }
                    }
                    .padding(.top, 52)

                    // MARK: - 텍스트 필드
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white)
                            .frame(width: 355, height: 92)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color(UIColor.systemGray3), lineWidth: 1)
                            )

                        if isReadOnly && !isEditingNote {
                            // 읽기 전용 표시
                            Text(noteText.isEmpty ? "—" : noteText)
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(noteText.isEmpty ? Color(UIColor.systemGray) : .primary)
                                .padding(.leading, 6)
                                .padding(.trailing, 8)
                                .padding(.top, 8)
                        } else {
                            // 편집 가능 (일반 WrapUp 또는 pencil 탭 후)
                            if noteText.isEmpty && !isEditorFocused && !isReadOnly {
                                Text("How did that feel?")
                                    .font(.system(size: 15, weight: .regular))
                                    .foregroundColor(Color(UIColor.systemGray))
                                    .padding(.leading, 6)
                                    .padding(.trailing, 2)
                                    .padding(.top, 8)
                                    .allowsHitTesting(false)
                            }

                            TextEditor(text: $noteText)
                                .font(.system(size: 15))
                                .scrollContentBackground(.hidden)
                                .background(Color.clear)
                                .padding(.leading, 4)
                                .frame(width: 355, height: 92)
                                .focused($isEditorFocused)
                                .toolbar {
                                    ToolbarItemGroup(placement: .keyboard) {
                                        Spacer()
                                        Button(action: { isEditorFocused = false }) {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(.blue)
                                        }
                                    }
                                }
                        }
                    }
                    .padding(.top, 8)
                    .onChange(of: isEditorFocused) { newValue in
                        if !newValue && isReadOnly && isEditingNote {
                            record?.note = noteText
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                isEditingNote = false
                            }
                        }
                    }

                    // MARK: - Tension
                    Text("Tension")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.top, 40)

                    TensionDisplay(value: tension, primaryIndigo: primaryIndigo)
                        .padding(.top, 14)

                    // MARK: - Concerns
                    Text("Concerns")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.top, 40)

                    if !concerns.isEmpty {
                        FlowLayout(hSpacing: 8, vSpacing: 12) {
                            ForEach(concerns, id: \.self) { concern in
                                Text(concern)
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 12)
                                    .background(
                                        Capsule()
                                            .fill(Color(red: 150/255, green: 147/255, blue: 195/255)
                                                .opacity(0.20))
                                    )
                            }
                        }
                        .padding(.top, 12)
                    }
                }
                .padding(.horizontal, sidePadding)
                .padding(.bottom, isReadOnly ? 40 : 110)
            }
            .ignoresSafeArea(.keyboard)
            .onTapGesture { isEditorFocused = false }

            // MARK: - Confirm 버튼
            if !isReadOnly {
                VStack(spacing: 0) {
                    Button(action: {
                        saveRecord()
                        onConfirm()
                    }) {
                        Text("Complete")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(primaryIndigo)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 4)
                    .padding(.top, 12)
                    .background(Color(UIColor.systemGroupedBackground))
                }
            }
        }
        .ignoresSafeArea(.keyboard)
        .onAppear {
            if isReadOnly {
                noteText = existingNote
            }
            UITextView.appearance().textContainerInset = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0)
        }
    }
}

// MARK: - TensionDisplay (Read-only, Grabber 없음)

struct TensionDisplay: View {

    let value: Int
    let primaryIndigo: Color

    private let steps = 5
    private let sliderHeight: CGFloat = 12
    private let grabberWidth: CGFloat = 38  // TensionSlider와 동일한 기준으로 레이블 위치 맞춤

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let filledWidth = max(CGFloat(value - 1) / CGFloat(steps - 1) * width, 25)

            VStack(spacing: 0) {
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: sliderHeight / 2)
                        .fill(Color(UIColor.systemGray4))
                        .frame(width: width, height: sliderHeight)

                    RoundedRectangle(cornerRadius: sliderHeight / 2)
                        .fill(primaryIndigo)
                        .frame(width: max(filledWidth, 0), height: sliderHeight)
                }
                .frame(width: width, height: sliderHeight)

                ZStack {
                    ForEach(0..<steps, id: \.self) { i in
                        Text("\(i + 1)")
                            .font(.system(size: 8, weight: .regular))
                            .foregroundColor(.black)
                            .position(
                                x: CGFloat(i) / CGFloat(steps - 1) * width,
                                y: 6
                            )
                    }
                }
                .frame(width: width, height: 12)
                .padding(.top, 10)
            }
        }
        .frame(height: 34)
    }
}
