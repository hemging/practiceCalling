import SwiftUI

struct MonthlyArchiveView: View {
    let month: String
    let items: [GreedyBagItem]
    let onBack: () -> Void
    let onMarkPurchased: (GreedyBagItem) -> Void
    let onDelete: (GreedyBagItem) -> Void
    let onEditPrice: (GreedyBagItem) -> Void

    private var displayMonth: String {
        let parts = month.split(separator: ".")
        guard parts.count == 2,
              let year = parts.first,
              let m = Int(parts.last ?? "") else { return month }
        return "\(year)년 \(m)월"
    }

    private var totalAmount: Int { items.reduce(0) { $0 + $1.price } }
    private var purchasedCount: Int { items.filter { $0.isPurchased }.count }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            Color(hex: "0F0F0F").ignoresSafeArea()

            VStack(spacing: 0) {
                // Nav
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(Color(hex: "F5F5F0"))
                    }
                    Spacer()
                    Text(displayMonth)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color(hex: "F5F5F0"))
                    Spacer()
                    Color.clear.frame(width: 20, height: 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 56)
                .padding(.bottom, 16)

                // Summary strip
                HStack(spacing: 0) {
                    VStack(spacing: 2) {
                        Text("₩\(totalAmount.formatted())")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "89E900"))
                        Text("총 욕망액")
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: "F5F5F0").opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)

                    Rectangle()
                        .fill(Color(hex: "F5F5F0").opacity(0.1))
                        .frame(width: 1, height: 36)

                    VStack(spacing: 2) {
                        Text("\(items.count)개")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "F5F5F0"))
                        Text("담은 항목")
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: "F5F5F0").opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)

                    Rectangle()
                        .fill(Color(hex: "F5F5F0").opacity(0.1))
                        .frame(width: 1, height: 36)

                    VStack(spacing: 2) {
                        Text("\(purchasedCount)개")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "F5F5F0"))
                        Text("결국 구매")
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: "F5F5F0").opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 16)
                .background(Color(hex: "1A1A1A"))

                if items.isEmpty {
                    Spacer()
                    Text("항목이 없습니다")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.3))
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(items) { item in
                                ItemCardView(
                                    item: item,
                                    isHighlight: false,
                                    onTap: {},
                                    onSwipeRight: { onMarkPurchased(item) },
                                    onDelete: { onDelete(item) },
                                    onEdit: { onEditPrice(item) }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 40)
                    }
                    .scrollIndicators(.hidden)
                }
            }
        }
    }
}
