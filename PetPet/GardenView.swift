//
//  GardenView.swift
//  PetPet
//

import SwiftUI

/// The garden grows one plant per saved memory.
struct GardenView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private static let flowers = ["🌱", "🌿", "🌷", "🌼", "🌸", "🌻", "🪻", "🌺"]

    private func flower(for index: Int) -> String {
        Self.flowers[index % Self.flowers.count]
    }

    private let columns = [GridItem(.adaptive(minimum: 64), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text("Your garden grows as you save memories.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if store.memories.isEmpty {
                        ContentUnavailableView(
                            "Nothing planted yet",
                            systemImage: "leaf",
                            description: Text("Each memory you record plants a new flower here."))
                            .padding(.top, 60)
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(Array(store.memories.enumerated()), id: \.element.id) { index, memory in
                                VStack(spacing: 4) {
                                    Text(flower(for: index))
                                        .font(.system(size: 40))
                                    Text(memory.date, format: .dateTime.day().month())
                                        .font(.system(size: 9))
                                        .foregroundStyle(.tertiary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                            }
                        }
                        Text("\(store.memories.count) \(store.memories.count == 1 ? "flower" : "flowers") in bloom")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.brand)
                            .padding(.top, 4)
                    }
                }
                .padding(20)
            }
            .background(Color.cream)
            .navigationTitle("Garden")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
