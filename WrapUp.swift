import SwiftUI

// MARK: - WrapUpView

struct WrapUpView: View {

    let scenario: ScenarioData
    let mode: PracticeMode
    let tension: Int
    let concerns: [String]
    let onConfirm: (String) -> Void

    @State private var noteText = ""
    @FocusState private var isEditorFocused: Bool

    private let primaryIndigo = Color.indigo
    private let sidePadding: CGFloat = 24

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

                    // MARK: - Note to Self
                    HStack(alignment: .center, spacing: 6) {
                        Text("Note to Self")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        Text("(Optional)")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundColor(Color(UIColor.systemGray))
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

                        if noteText.isEmpty && !isEditorFocused {
                            Text("How did that feel?")
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(Color(UIColor.systemGray))
                                .padding(.leading, 10)
                                .padding(.trailing, 2)
                                .padding(.top, 8)
                                .allowsHitTesting(false)
                        }

                        TextEditor(text: $noteText)
                            .font(.system(size: 15))
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .padding(.leading, 8)
                            .padding(.trailing, 8)
                            .frame(width: 355, height: 92)
                            .focused($isEditorFocused)
                    }
                    .padding(.top, 8)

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
                .padding(.bottom, 110)
            }
            .ignoresSafeArea(.keyboard)
            .onTapGesture { isEditorFocused = false }

            // MARK: - Complete 버튼
            VStack(spacing: 0) {
                Button(action: {
                    onConfirm(noteText)
                }) {
                    Text("Confirm")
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
        .ignoresSafeArea(.keyboard)
        .onAppear {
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
