import SwiftUI
import SwiftData

struct HistoryView: View {

    @Query(sort: \PracticeRecord.createdAt, order: .reverse)
    private var records: [PracticeRecord]

    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext

    private let primaryIndigo = Color.indigo

    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()

            if records.isEmpty {
                VStack(spacing: 12) {
                    Text("No history yet")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    Text("Complete a practice session to see it here")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 40)
            } else {
                List {

                    // MARK: - Title
                    Text("History")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.top, 16)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 0, leading: 24, bottom: 18, trailing: 24))
                        .allowsHitTesting(false)

                    // MARK: - Records
                    ForEach(records) { record in
                        ZStack(alignment: .leading) {
                            // 숨겨진 NavigationLink (chevron 제거)
                            NavigationLink(destination: WrapUpView(
                                scenario: ScenarioData(
                                    title: record.title,
                                    mood: record.mood,
                                    partnerRole: record.partnerRole,
                                    goal: record.goal,
                                    dialogue: []
                                ),
                                mode: record.mode == "script" ? .script : .prompt,
                                tension: record.tension,
                                concerns: record.concerns,
                                onConfirm: {},
                                isReadOnly: true,
                                existingNote: record.note,
                                record: record
                            )) {
                                EmptyView()
                            }
                            .opacity(0)

                            HistoryRowView(record: record, primaryIndigo: primaryIndigo)
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 24, bottom: 6, trailing: 24))
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                modelContext.delete(record)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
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
    }
}

// MARK: - History Row

struct HistoryRowView: View {

    let record: PracticeRecord
    let primaryIndigo: Color

    private func truncated(_ text: String, maxLength: Int) -> String {
        guard text.count > maxLength else { return text }
        return String(text.prefix(maxLength)) + "..."
    }

    var body: some View {
        HStack(alignment: .center, spacing: 16) {

            // Left group: Tension label + value
            VStack(spacing: 0) {
                Text("Tension")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(.black)
                Text("\(record.tension)")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(primaryIndigo)
            }

            // Right group: Title + Note to Self
            VStack(alignment: .leading, spacing: 4) {
                Text(truncated(record.title, maxLength: 36))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.black)
                Text(truncated(record.note.isEmpty ? "—" : record.note, maxLength: 46))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.black)
            }

            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .frame(height: 71)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
