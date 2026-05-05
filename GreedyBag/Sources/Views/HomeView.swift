import SwiftUI

struct HomeView: View {
    let items: [GreedyBagItem]
    let allItems: [GreedyBagItem]
    let monthKey: String
    let previousMonthKey: String
    let hasPreviousMonth: Bool
    let monthAmount: Int
    let monthCount: Int
    let highlightItemId: UUID?
    let onCameraOpen: () -> Void
    let onDigest: () -> Void
    let onArchive: (String) -> Void
    let onItemTap: (GreedyBagItem) -> Void
    let onDelete: (GreedyBagItem) -> Void
    let onEdit: (GreedyBagItem) -> Void
    let onMarkPurchased: (GreedyBagItem) -> Void

    // 배너 dismiss 상태: 닫은 달의 key 저장
    @AppStorage("dismissedBannerMonth") private var dismissedBannerMonth = ""

    private var showBanner: Bool {
        hasPreviousMonth && dismissedBannerMonth != previousMonthKey
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: 0) {
                    // KPI Header
                    KPISectionView(
                        amount: monthAmount,
                        count: monthCount,
                        monthKey: monthKey
                    )

                    // Previous month banner
                    if showBanner {
                        MonthlySummaryBannerView(
                            previousMonthKey: previousMonthKey,
                            onTap: onDigest,
                            onDismiss: { dismissedBannerMonth = previousMonthKey }
                        )
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    // Grid or empty state
                    if items.isEmpty {
                        EmptyStateView()
                            .padding(.top, 80)
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(items) { item in
                                ItemCardView(
                                    item: item,
                                    isHighlight: item.id == highlightItemId,
                                    onTap: { onItemTap(item) },
                                    onSwipeRight: { onMarkPurchased(item) },
                                    onDelete: { onDelete(item) },
                                    onEdit: { onEdit(item) }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    Spacer().frame(height: 120)
                }
            }
            .scrollIndicators(.hidden)

            // Bottom CTA
            CaptureBarView(onTap: onCameraOpen)
        }
        .background(Color(hex: "0F0F0F"))
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - KPI Section
struct KPISectionView: View {
    let amount: Int
    let count: Int
    let monthKey: String

    private var displayMonth: String {
        let parts = monthKey.split(separator: ".")
        guard parts.count == 2,
              let year = parts.first,
              let month = Int(parts.last ?? "") else { return monthKey }
        return "\(year)년 \(month)월"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(displayMonth)
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(Color(hex: "F5F5F0").opacity(0.7))

            Text("₩\(amount.formatted())")
                .font(.system(size: 44, weight: .bold))
                .foregroundColor(Color(hex: "F5F5F0"))

            // "N개" 초록 semibold + "수집" 흰색 regular
            HStack(spacing: 0) {
                Text("\(count)개")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(Color(hex: "89E900"))
                Text(" 수집")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundColor(Color(hex: "F5F5F0"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 64)
        .padding(.bottom, 28)
    }
}

// MARK: - Monthly Summary Banner
struct MonthlySummaryBannerView: View {
    let previousMonthKey: String
    let onTap: () -> Void
    let onDismiss: () -> Void

    private var displayMonth: String {
        let parts = previousMonthKey.split(separator: ".")
        guard let month = Int(parts.last ?? "") else { return "" }
        return "\(month)월"
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // 레이어 아이콘
                Image(systemName: "square.3.layers.3d.down.right")
                    .font(.system(size: 22))
                    .foregroundColor(Color(hex: "F5F5F0").opacity(0.7))
                    .frame(width: 32)

                // 텍스트
                VStack(alignment: .leading, spacing: 3) {
                    Text("지난 한 달 동안의 기록을 돌아볼까요?")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "F5F5F0"))
                    Text("\(displayMonth) 돌아보기")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: "89E900"))
                }

                Spacer()

                // × 닫기
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.4))
                        .frame(width: 28, height: 28)
                        .background(Color(hex: "F5F5F0").opacity(0.08))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: "303030"))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "bag")
                .font(.system(size: 48))
                .foregroundColor(Color(hex: "F5F5F0").opacity(0.15))
            Text("아직 아무것도 없습니다")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Color(hex: "F5F5F0").opacity(0.4))
            Text("구매하고 싶은 것이라면 무엇이든 담아보세요")
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "F5F5F0").opacity(0.25))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
    }
}

// MARK: - Capture Bar
struct CaptureBarView: View {
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onTap) {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 17, weight: .semibold))
                    Text("등록하기")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundColor(Color(hex: "0F0F0F"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(hex: "89E900"))
                    .cornerRadius(16)
                    .padding(.horizontal, 20)
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 36)
        .padding(.top, 12)
        .background(
            LinearGradient(
                colors: [Color(hex: "0F0F0F").opacity(0), Color(hex: "0F0F0F")],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}
