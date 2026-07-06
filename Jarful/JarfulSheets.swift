import SwiftUI

/// One unified sheet enum per screen — stacking multiple `.sheet(item:)` or
/// `.alert(...)` modifiers on the same view is a known SwiftUI bug (only the
/// last-declared one reliably fires). Route every sheet through this enum.
enum JarfulSheetMode: Identifiable {
    case add
    case edit(Compliment)
    case reveal(Compliment)
    case paywall

    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let c): return "edit-\(c.id.uuidString)"
        case .reveal(let c): return "reveal-\(c.id.uuidString)"
        case .paywall: return "paywall"
        }
    }
}

struct ComplimentEditSheet: View {
    let mode: JarfulSheetMode
    let onSave: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var fromWhom: String

    init(mode: JarfulSheetMode, onSave: @escaping (String, String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        if case .edit(let c) = mode {
            _text = State(initialValue: c.text)
            _fromWhom = State(initialValue: c.fromWhom)
        } else {
            _text = State(initialValue: "")
            _fromWhom = State(initialValue: "")
        }
    }

    private var title: String {
        if case .edit = mode { return "Edit Compliment" }
        return "New Compliment"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Compliment") {
                    TextField("e.g. You always make people feel heard", text: $text, axis: .vertical)
                        .lineLimit(1...4)
                        .accessibilityIdentifier("complimentTextField")
                }
                Section("From") {
                    TextField("Who said it (optional)", text: $fromWhom)
                        .accessibilityIdentifier("complimentFromField")
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(text, fromWhom)
                        dismiss()
                    }
                    .accessibilityIdentifier("complimentSaveButton")
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}

struct ComplimentRevealSheet: View {
    let compliment: Compliment
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                JFTheme.backdrop.ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 40))
                        .foregroundStyle(JFTheme.honeyBright)
                        .padding(.top, 40)

                    Text(compliment.text)
                        .font(.title3.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(JFTheme.ink)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("revealedComplimentText")

                    if !compliment.fromWhom.isEmpty {
                        Text("— \(compliment.fromWhom)")
                            .font(.subheadline)
                            .foregroundStyle(JFTheme.inkFaded)
                    }

                    Spacer()
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }
                        .accessibilityIdentifier("closeRevealButton")
                }
            }
        }
    }
}
