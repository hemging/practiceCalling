import SwiftUI
import SwiftData

enum AppScreen {
    case home
    case camera
    case priceInput(image: UIImage)
    case completion(price: Int, count: Int, total: Int)
    case monthlyDigest(month: String)
    case monthlyArchive(month: String)
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GreedyBagItem.savedAt, order: .reverse) private var allItems: [GreedyBagItem]

    @State private var screen: AppScreen = .home
    @State private var highlightItemId: UUID? = nil
    @State private var showDeleteConfirm: GreedyBagItem? = nil
    @State private var showEditPrice: GreedyBagItem? = nil
    @State private var detailItem: GreedyBagItem? = nil

    // MARK: - Current month helpers
    private var currentMonthKey: String {
        let f = DateFormatter(); f.dateFormat = "yyyy.MM"
        return f.string(from: Date())
    }

    private var previousMonthKey: String {
        let cal = Calendar.current
        let prev = cal.date(byAdding: .month, value: -1, to: Date())!
        let f = DateFormatter(); f.dateFormat = "yyyy.MM"
        return f.string(from: prev)
    }

    private var thisMonthItems: [GreedyBagItem] {
        allItems.filter { $0.monthKey == currentMonthKey }
    }

    private var previousMonthItems: [GreedyBagItem] {
        allItems.filter { $0.monthKey == previousMonthKey }
    }

    private var monthAmount: Int { thisMonthItems.reduce(0) { $0 + $1.price } }
    private var monthCount: Int  { thisMonthItems.count }

    // MARK: - Body
    var body: some View {
        ZStack {
            Color(hex: "0F0F0F").ignoresSafeArea()

            switch screen {
            case .home:
                HomeView(
                    items: thisMonthItems,
                    allItems: allItems,
                    monthKey: currentMonthKey,
                    previousMonthKey: previousMonthKey,
                    hasPreviousMonth: !previousMonthItems.isEmpty,
                    monthAmount: monthAmount,
                    monthCount: monthCount,
                    highlightItemId: highlightItemId,
                    onCameraOpen: { screen = .camera },
                    onDigest: { screen = .monthlyDigest(month: previousMonthKey) },
                    onArchive: { month in screen = .monthlyArchive(month: month) },
                    onItemTap: { item in detailItem = item },
                    onDelete: { item in showDeleteConfirm = item },
                    onEdit: { item in showEditPrice = item },
                    onMarkPurchased: markPurchased
                )

            case .camera:
                CameraView(
                    onCapture: { image in screen = .priceInput(image: image) },
                    onClose: { screen = .home }
                )

            case .priceInput(let image):
                PriceInputView(
                    image: image,
                    onSave: { price in saveItem(image: image, price: price) },
                    onBack: { screen = .camera }
                )

            case .completion(let price, let count, let total):
                CompletionView(
                    price: price,
                    count: count,
                    totalAmount: total,
                    onViewList: { screen = .home }
                )

            case .monthlyDigest(let month):
                MonthlyDigestView(
                    month: month,
                    items: previousMonthItems,
                    onBack: { screen = .home }
                )

            case .monthlyArchive(let month):
                MonthlyArchiveView(
                    month: month,
                    items: allItems.filter { $0.monthKey == month },
                    onBack: { screen = .home },
                    onMarkPurchased: markPurchased,
                    onDelete: { item in showDeleteConfirm = item },
                    onEditPrice: { item in showEditPrice = item }
                )
            }

            // ── EditPrice: 센터 팝업 오버레이 (원본과 동일) ──
            if let item = showEditPrice {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture { showEditPrice = nil }

                EditPriceView(
                    currentPrice: item.price,
                    onCancel: { showEditPrice = nil },
                    onConfirm: { newPrice in
                        item.price = newPrice
                        showEditPrice = nil
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showEditPrice != nil)
            }
        }
        // Detail sheet
        .sheet(item: $detailItem) { item in
            ItemDetailView(
                item: item,
                onClose: { detailItem = nil },
                onMarkPurchased: { markPurchased(item); detailItem = nil },
                onDelete: { detailItem = nil; showDeleteConfirm = item }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        // Delete confirm
        .confirmationDialog("삭제하시겠습니까?", isPresented: Binding(
            get: { showDeleteConfirm != nil },
            set: { if !$0 { showDeleteConfirm = nil } }
        ), titleVisibility: .visible) {
            Button("삭제", role: .destructive) {
                if let item = showDeleteConfirm { deleteItem(item) }
                showDeleteConfirm = nil
            }
            Button("취소", role: .cancel) { showDeleteConfirm = nil }
        }
    }

    // MARK: - Actions
    private func saveItem(image: UIImage, price: Int) {
        guard allItems.count < 100 else { return }
        guard let path = ImageStorageService.save(image) else { return }
        let item = GreedyBagItem(imagePath: path, price: price)
        modelContext.insert(item)
        highlightItemId = item.id
        let count = thisMonthItems.count + 1
        let total = monthAmount + price
        screen = .completion(price: price, count: count, total: total)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            highlightItemId = nil
        }
    }

    private func markPurchased(_ item: GreedyBagItem) {
        item.purchasedAt = Date()
    }

    private func deleteItem(_ item: GreedyBagItem) {
        ImageStorageService.delete(path: item.imagePath)
        modelContext.delete(item)
    }
}
