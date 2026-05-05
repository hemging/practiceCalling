import SwiftUI

struct MonthlyDigestView: View {
    let month: String
    let items: [GreedyBagItem]
    let onBack: () -> Void

    // 원본 로직 그대로: 자동 진행 타이머 기반
    @State private var showImages = true
    @State private var step = 0          // 0→3 순차 등장
    @State private var showFinal = false
    @State private var showButton = false

    private var totalAmount: Int   { items.reduce(0) { $0 + $1.price } }
    private var totalCount: Int    { items.count }
    private var purchasedCount: Int { items.filter { $0.isPurchased }.count }

    private var displayMonth: String {
        let parts = month.split(separator: ".")
        guard parts.count == 2,
              let year = parts.first,
              let m = Int(parts.last ?? "") else { return month }
        return "\(year)년 \(m)월"
    }

    var body: some View {
        ZStack {
            Color(hex: "0F0F0F").ignoresSafeArea()

            // 상단 고정 헤더
            VStack {
                VStack(spacing: 8) {
                    Text("한 달 요약")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.6))
                    Text(displayMonth)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color(hex: "F5F5F0"))
                }
                .padding(.top, 64)
                Spacer()
            }

            // 중앙 콘텐츠
            VStack {
                Spacer()
                if showImages {
                    ImageCarouselSection(items: items)
                        .transition(.opacity)
                } else if !showFinal {
                    statsSection
                        .transition(.opacity)
                } else {
                    finalSection
                        .transition(.opacity)
                }
                Spacer()
            }

            // 하단 버튼 (showButton 시 등장)
            VStack {
                Spacer()
                if showButton {
                    Button(action: onBack) {
                        Text("확인")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Color(hex: "0F0F0F"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color(hex: "89E900"))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 48)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
        }
        .onAppear { startSequence() }
    }

    // MARK: - Stats (단계별 페이드인)
    private var statsSection: some View {
        VStack(spacing: 48) {
            statRow(label: "담은 금액",
                    value: "₩\(totalAmount.formatted())",
                    color: Color(hex: "89E900"),
                    visible: step >= 1)

            statRow(label: "욕망 개수",
                    value: "\(totalCount)개",
                    color: Color(hex: "F5F5F0"),
                    visible: step >= 2)

            statRow(label: "구매한 항목",
                    value: "\(purchasedCount)개",
                    color: Color(hex: "F5F5F0"),
                    visible: step >= 3)
        }
        .padding(.horizontal, 32)
    }

    private func statRow(label: String, value: String, color: Color, visible: Bool) -> some View {
        VStack(spacing: 12) {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "F5F5F0").opacity(0.6))
            Text(value)
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(color)
        }
        .opacity(visible ? 1 : 0)
        .animation(.easeIn(duration: 0.6), value: visible)
    }

    // MARK: - Final
    private var finalSection: some View {
        ZStack {
            if showFinal { CelebrationParticles() }
            Text("다음 한 달도 같이\n욕망을 수집해요!")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(Color(hex: "F5F5F0"))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
    }

    // MARK: - 타이머 시퀀스
    private func startSequence() {
        let imageDuration = max(Double(items.count) * 0.5, 1.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + imageDuration) {
            withAnimation(.easeInOut(duration: 0.5)) { showImages = false }
            scheduleNextStat()
        }
    }

    private func scheduleNextStat() {
        guard step < 3 else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeOut(duration: 0.5)) { showFinal = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation(.easeOut(duration: 0.4)) { showButton = true }
                }
            }
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            step += 1
            scheduleNextStat()
        }
    }
}

// MARK: - 이미지 캐러셀
struct ImageCarouselSection: View {
    let items: [GreedyBagItem]
    @State private var offsetX: CGFloat = 0

    private let itemWidth: CGFloat = 128
    private let spacing: CGFloat = 16

    private var allItems: [GreedyBagItem] { items + items }

    var body: some View {
        let totalWidth = CGFloat(items.count) * (itemWidth + spacing)
        let duration = max(Double(items.count) * 0.8, 1.5)

        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spacing) {
                ForEach(Array(allItems.enumerated()), id: \.offset) { idx, item in
                    CarouselImageCell(item: item)
                        .frame(width: itemWidth, height: itemWidth)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .opacity(idx < items.count ? 1.0 : max(0, 1.0 - Double(idx - items.count) / Double(max(items.count, 1))))
                }
            }
            .padding(.horizontal, 20)
            .offset(x: offsetX)
        }
        .disabled(true)
        .onAppear {
            withAnimation(.linear(duration: duration)) {
                offsetX = -totalWidth
            }
        }
    }
}

struct CarouselImageCell: View {
    let item: GreedyBagItem
    @State private var image: UIImage? = nil

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Rectangle()
                    .fill(Color(hex: "303030"))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(Color(hex: "89E900").opacity(0.4))
                    )
            }
        }
        .onAppear {
            DispatchQueue.global(qos: .userInitiated).async {
                let loaded = ImageStorageService.load(path: item.imagePath)
                DispatchQueue.main.async { image = loaded }
            }
        }
    }
}

// MARK: - 축하 파티클
struct CelebrationParticles: View {
    @State private var animate = false

    private struct Particle: Identifiable {
        let id: Int
        let angle: Double
        let delay: Double
    }

    private let particles: [Particle] = (0..<12).map {
        Particle(id: $0,
                 angle: Double($0) / 12.0 * 360.0,
                 delay: Double.random(in: 0...0.2))
    }

    var body: some View {
        GeometryReader { geo in
            let cx = geo.size.width / 2
            let cy = geo.size.height / 2

            ForEach(particles) { p in
                Circle()
                    .fill(Color(hex: "89E900"))
                    .frame(width: 8, height: 8)
                    .position(
                        x: animate
                            ? cx + cos(p.angle * .pi / 180) * 150
                            : cx,
                        y: animate
                            ? cy + sin(p.angle * .pi / 180) * 150
                            : cy
                    )
                    .scaleEffect(animate ? 0 : 1)
                    .opacity(animate ? 0 : 1)
                    .animation(
                        .easeOut(duration: 1.2).delay(p.delay),
                        value: animate
                    )
            }
        }
        .onAppear { animate = true }
    }
}
