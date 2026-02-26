import SwiftUI
import SwiftData

// MARK: - HistoryDetailView

struct HistoryDetailView: View {

    let record: PracticeRecord

    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var noteText = ""
    @State private var isEditingNote = false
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
                    Image(systemName: record.mode == "script"
                          ? "text.quote"
                          : "bubble.left.and.text.bubble.right.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(primaryIndigo)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 52)

                    // MARK: - 시나리오 타이틀
                    Text(record.title)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 16)

                    // MARK: - Note to Self
                    HStack(alignment: .center, spacing: 6) {
                        Text("Note to Self")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        Button(action: {
                            isEditingNote = true
                            isEditorFocused = true
                        }) {
                            Image(systemName: "pencil")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.indigo)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.leading, -10)
                        .padding(.trailing, -2)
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

                        if isEditingNote {
                            TextEditor(text: $noteText)
                                .font(.system(size: 15))
                                .scrollContentBackground(.hidden)
                                .background(Color.clear)
                                .padding(.leading, 8)
                                .padding(.trailing, 8)
                                .frame(width: 355, height: 92)
                                .focused($isEditorFocused)
                        } else {
                            ScrollView(.vertical, showsIndicators: false) {
                                Text(noteText.isEmpty ? "—" : noteText)
                                    .font(.system(size: 15, weight: .regular))
                                    .foregroundColor(noteText.isEmpty ? Color(UIColor.systemGray) : .primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 10)
                                    .padding(.trailing, 8)
                                    .padding(.vertical, 8)
                            }
                            .frame(width: 355, height: 92)
                            .clipped()
                        }
                    }
                    .padding(.top, 8)

                    // MARK: - Tension
                    Text("Tension")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.top, 40)

                    TensionDisplay(value: record.tension, primaryIndigo: primaryIndigo)
                        .padding(.top, 14)

                    // MARK: - Concerns
                    Text("Concerns")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.top, 40)

                    if !record.concerns.isEmpty {
                        FlowLayout(hSpacing: 8, vSpacing: 12) {
                            ForEach(record.concerns, id: \.self) { concern in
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
                .padding(.bottom, 40)
            }
            .ignoresSafeArea(.keyboard)
            .onTapGesture {
                isEditorFocused = false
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
        .onAppear {
            noteText = record.note
            UITextView.appearance().textContainerInset = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0)
        }
        .onChange(of: isEditorFocused) { focused in
            if !focused && isEditingNote {
                record.note = noteText
                try? modelContext.save()
                isEditingNote = false
            }
        }
    }
}
