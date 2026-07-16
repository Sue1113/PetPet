//
//  PetView.swift
//  PetPet
//

import SwiftUI

struct PetView: View {
    @Environment(AppStore.self) private var store
    @State private var showSwitcher = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    profileCard
                    feedButton
                    switchCompanionButton
                }
                .padding(20)
            }
            .background(Color.cream)
            .navigationTitle(store.pet.name)
            .sheet(isPresented: $showSwitcher) { CompanionSwitcherView() }
        }
    }

    private var profileCard: some View {
        VStack(spacing: 14) {
            Image(store.pet.companion.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 220)
            HStack(spacing: 10) {
                Label("Level \(store.level)", systemImage: "star.fill")
                Label(store.mood.rawValue, systemImage: store.mood.symbol)
                Label("\(store.streak)d streak", systemImage: "flame.fill")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color.brand)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Fullness")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(store.mood == .hungry ? "Feed me!" : "Doing great")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(store.mood == .hungry ? .orange : Color.brand)
                }
                Gauge(value: store.fullness) { EmptyView() }
                    .gaugeStyle(.accessoryLinearCapacity)
                    .tint(store.mood == .hungry ? .orange : .brand)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .petCard()
    }

    private var feedButton: some View {
        Button {
            withAnimation { store.feed() }
        } label: {
            Label("Feed \(store.pet.name)", systemImage: "carrot.fill")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.brand, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var switchCompanionButton: some View {
        Button {
            showSwitcher = true
        } label: {
            HStack {
                Image(systemName: "arrow.triangle.2.circlepath")
                Text("Switch Companion")
                    .font(.system(.body, design: .rounded).weight(.semibold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote)
            }
            .foregroundStyle(Color.brand)
            .padding(16)
            .background(Color.brand.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

struct CompanionSwitcherView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Companion?
    @State private var name = ""

    private let columns = [GridItem(.adaptive(minimum: 100), spacing: 14)]

    var body: some View {
        NavigationStack {
            Group {
                if let selected {
                    confirmView(selected)
                } else {
                    grid
                }
            }
            .background(Color.cream)
            .navigationTitle(selected == nil ? "Choose Companion" : "Change Pet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var grid: some View {
        ScrollView {
            Text("Find Your Companion")
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 12)
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(Companion.allCases) { companion in
                    Button {
                        selected = companion
                    } label: {
                        VStack(spacing: 8) {
                            Image(companion.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 80)
                            Text(companion.displayName)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.ink)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(companion == store.pet.companion ? Color.brand.opacity(0.15) : Color.card))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(companion == store.pet.companion ? Color.brand : .clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
    }

    private func confirmView(_ companion: Companion) -> some View {
        VStack(spacing: 18) {
            Spacer()
            Image(companion.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 180)
            Text("You're going to change your pet to a \(Text(companion.displayName).foregroundStyle(Color.brand).bold()).")
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            VStack(alignment: .leading, spacing: 14) {
                Label("Your memories and progress will be kept.", systemImage: "heart.fill")
                Label("Feeding streak and level will continue.", systemImage: "flame.fill")
                Label("You can change again anytime.", systemImage: "arrow.triangle.2.circlepath")
            }
            .font(.subheadline)
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 32)

            VStack(alignment: .leading, spacing: 6) {
                Text("Pet name")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField(store.pet.name, text: $name)
                    .padding(14)
                    .background(Color.card, in: RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 32)

            Spacer()
            Button {
                store.pet.companion = companion
                let trimmed = name.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { store.pet.name = trimmed }
                dismiss()
            } label: {
                Text("Confirm Change")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.brand, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 24)
            Button("Back") { selected = nil }
                .padding(.bottom, 20)
        }
    }
}
