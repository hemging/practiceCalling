import SwiftUI

// MARK: - SummaryView

struct SummaryView: View {

    let mode: PracticeMode

    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var scenario: ScenarioData = scenarios.randomElement()!
    @State private var tension: Double = 1
    @State private var selectedConcerns: Set<String> = []
    @State private var showCalling = false

    // Home까지 pop하기 위한 path
    @EnvironmentObject var navPath: NavigationPathHolder

    private let concerns = ["Bad news", "What to say", "Not estimated", "Sound awkward", "General worry"]
    private let primaryIndigo = Color.indigo
    private let sidePadding: CGFloat = 24

    var body: some View {
        ZStack(alignment: .bottom) {

            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // MARK: - Title
                    Text(scenario.title)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 16)
                        .padding(.bottom, 48)

                    // MARK: - Partner Role
                    sectionLabel("Partner Role")
                        .padding(.bottom, 8)

                    infoBox {
                        HStack(spacing: 12) {
                            Text(scenario.mood)
                                .font(.system(size: 24))
                            Text(scenario.partnerRole)
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.primary)
                        }
                    }

                    // MARK: - Goal
                    sectionLabel("Goal")
                        .padding(.top, 32)
                        .padding(.bottom, 8)

                    infoBox {
                        Text(scenario.goal)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.primary)
                    }

                    // MARK: - Tension
                    sectionLabel("Tension")
                        .padding(.top, 32)
                        .padding(.bottom, 14)

                    // TensionSlider: GeometryReader로 infoBox와 동일한 너비 자동 적용
                    TensionSlider(value: $tension, primaryIndigo: primaryIndigo)

                    // MARK: - Concerns
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        sectionLabel("Concerns")
                        Text("(Optional)")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundColor(Color(UIColor.systemGray))
                    }
                    .padding(.top, 32)
                    .padding(.bottom, 12)

                    FlowLayout(hSpacing: 8, vSpacing: 12) {
                        ForEach(concerns, id: \.self) { concern in
                            ConcernChip(
                                label: concern,
                                isSelected: selectedConcerns.contains(concern),
                                primaryIndigo: primaryIndigo
                            ) {
                                withAnimation(.easeInOut(duration: 0.05)) {
                                    if selectedConcerns.contains(concern) {
                                        selectedConcerns.remove(concern)
                                    } else {
                                        selectedConcerns.insert(concern)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, sidePadding)
                .padding(.bottom, 110)
            }
            .scrollDisabled(true)

            // MARK: - Call Button (바닥 고정, 아이폰 전화앱 스타일)
            VStack(spacing: 0) {
                Button(action: {
                    showCalling = true
                }) {
                    ZStack {
                        // 초록 원 배경 (90x90)
                        Circle()
                            .fill(Color.indigo)
                            .frame(width: 90, height: 90)

                        // phone.fill, Regular, 28
                        Image(systemName: "phone.fill")
                            .font(.system(size: 28, weight: .regular))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 4)
                .padding(.top, 12)
                .background(Color(UIColor.systemGroupedBackground))
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.black)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .background(BackSwipeEnabler())
        .fullScreenCover(isPresented: $showCalling) {
            CallingView(
                scenario: scenario,
                mode: mode,
                tension: Int(tension),
                concerns: Array(selectedConcerns),
                onEnd: {
                    dismiss()
                }
            )
            // fullScreenCover는 SwiftData modelContext를 자동 전달하지 않는 iOS 버그가 있어
            // 동일한 container를 명시적으로 주입해서 WrapUpView에서 저장이 가능하게 함
            .modelContainer(modelContext.container)
        }
    }

    @ViewBuilder
    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.black)
    }

    @ViewBuilder
    private func infoBox<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        HStack {
            content()
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

// MARK: - Back Swipe Enabler

struct BackSwipeEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        DispatchQueue.main.async {
            uiViewController.navigationController?.interactivePopGestureRecognizer?.isEnabled = true
            uiViewController.navigationController?.interactivePopGestureRecognizer?.delegate = nil
        }
    }
}

// MARK: - Tension Slider

struct TensionSlider: View {

    @Binding var value: Double
    let primaryIndigo: Color

    private let steps = 5
    private let sliderHeight: CGFloat = 12
    private let grabberWidth: CGFloat = 38
    private let grabberHeight: CGFloat = 24

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            // 트랙은 full width, grabber는 그 위를 이동
            // grabber 왼쪽 끝 기준으로 이동 범위: 0 ~ (width - grabberWidth)
            let travelWidth = width - grabberWidth
            let grabberOffsetX = CGFloat(value - 1) / CGFloat(steps - 1) * travelWidth

            VStack(spacing: 0) {
                ZStack(alignment: .leading) {

                    // Disabled 트랙 (gray4) - 전체 width
                    RoundedRectangle(cornerRadius: sliderHeight / 2)
                        .fill(Color(UIColor.systemGray4))
                        .frame(width: width, height: sliderHeight)

                    // Selected 트랙 (indigo) - grabber 중앙까지
                    RoundedRectangle(cornerRadius: sliderHeight / 2)
                        .fill(primaryIndigo)
                        .frame(width: max(grabberOffsetX + grabberWidth / 2, 0), height: sliderHeight)

                    // Grabber
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                        .frame(width: grabberWidth, height: grabberHeight)
                        .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 0)
                        .offset(x: grabberOffsetX)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { drag in
                                    let step = travelWidth / CGFloat(steps - 1)
                                    let rawStep = drag.location.x / step
                                    let snapped = min(max(rawStep.rounded(), 0), CGFloat(steps - 1))
                                    value = Double(snapped) + 1
                                }
                        )
                }
                .frame(width: width, height: grabberHeight)

                // 1~5 레이블: grabber 중앙 위치에 정렬
                ZStack {
                    ForEach(0..<steps, id: \.self) { i in
                        Text("\(i + 1)")
                            .font(.system(size: 8, weight: .regular))
                            .foregroundColor(.secondary)
                            .position(
                                x: grabberWidth / 2 + CGFloat(i) / CGFloat(steps - 1) * travelWidth,
                                y: 6
                            )
                    }
                }
                .frame(width: width, height: 12)
                .padding(.top, 10)
            }
        }
        .frame(height: 46)
    }
}

// MARK: - Concern Chip

struct ConcernChip: View {

    let label: String
    let isSelected: Bool
    let primaryIndigo: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(isSelected ? primaryIndigo.opacity(0.10) : Color(UIColor.systemGray6))
                )
                .overlay(
                    Capsule()
                        .stroke(
                            isSelected ? primaryIndigo : Color(UIColor.systemGray3),
                            lineWidth: 1
                        )
                        .padding(0.5)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {

    var hSpacing: CGFloat = 8
    var vSpacing: CGFloat = 12

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let totalHeight = rows.reduce(0.0) { total, row in
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            return total + rowHeight + vSpacing
        } - vSpacing
        return CGSize(width: proposal.width ?? 0, height: max(totalHeight, 0))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            for subview in row {
                let size = subview.sizeThatFits(.unspecified)
                subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + hSpacing
            }
            y += rowHeight + vSpacing
        }
    }

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[LayoutSubview]] {
        var rows: [[LayoutSubview]] = [[]]
        var currentRowWidth: CGFloat = 0
        let maxWidth = proposal.width ?? 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentRowWidth + size.width > maxWidth && !rows[rows.count - 1].isEmpty {
                rows.append([])
                currentRowWidth = 0
            }
            rows[rows.count - 1].append(subview)
            currentRowWidth += size.width + hSpacing
        }
        return rows
    }
}
