//
//  HomeView.swift
//  PetPet
//

import SwiftUI

struct HomeView: View {
    @Environment(AppStore.self) private var store
    @State private var showRecorder = false
    @State private var showGarden = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    petCardView
                    recordButton
                    HStack(spacing: 16) {
                        MoodCard()
                        StreakCard()
                    }
                    recentMemories
                    gardenLink
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Color.cream)
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(isPresented: $showRecorder) { RecordingFlowView() }
            .sheet(isPresented: $showGarden) { GardenView() }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date.now, format: .dateTime.weekday(.wide).day().month(.wide))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Hi, \(store.profile.name)!")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(Color.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private var petCardView: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top) {
                promptBubble
                Spacer(minLength: 8)
                Button {
                    store.nextPrompt()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.brand)
                        .padding(8)
                        .background(Color.brand.opacity(0.1), in: Circle())
                }
            }
            Image(store.pet.companion.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 180)
            HStack(spacing: 6) {
                Image(systemName: mood.symbol)
                Text("\(store.pet.name) is \(mood == .hungry ? "hungry" : mood.rawValue.lowercased())")
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(mood == .hungry ? Color.orange : Color.brand)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .petCard()
    }

    private var mood: Mood { store.mood }

    private var promptBubble: some View {
        Button {
            QuestionSpeaker.speak(store.dailyPrompt)
        } label: {
            HStack(spacing: 8) {
                Text(store.dailyPrompt)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.leading)
                Image(systemName: "speaker.wave.2.fill")
                    .font(.caption2)
                    .foregroundStyle(Color.brandLight)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.brand.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var recordButton: some View {
        Button {
            showRecorder = true
        } label: {
            VStack(spacing: 10) {
                Image(systemName: "mic.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(.white)
                    .frame(width: 88, height: 88)
                    .background(
                        Circle().fill(
                            LinearGradient(colors: [.brandLight, .brand],
                                           startPoint: .topLeading, endPoint: .bottomTrailing))
                    )
                    .shadow(color: Color.brand.opacity(0.4), radius: 12, y: 6)
                Text("tap to record")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        .padding(.vertical, 4)
    }

    private var recentMemories: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Memories")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundStyle(Color.ink)
                Spacer()
            }
            if store.memories.isEmpty {
                Text("Your memories will appear here. Tap the mic to record your first one!")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .petCard()
            } else {
                ForEach(store.memories.prefix(3)) { memory in
                    MemoryRow(memory: memory)
                }
            }
        }
    }

    private var gardenLink: some View {
        Button {
            showGarden = true
        } label: {
            HStack {
                Image(systemName: "leaf.fill")
                Text("Go to your Garden")
                    .font(.system(.body, design: .rounded).weight(.semibold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote)
            }
            .foregroundStyle(Color.brand)
            .padding(16)
            .background(Color.brand.opacity(0.1), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct MoodCard: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Current Mood", systemImage: store.mood.symbol)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text(store.mood.rawValue)
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(Color.ink)
            Gauge(value: store.fullness) { EmptyView() }
                .gaugeStyle(.accessoryLinearCapacity)
                .tint(store.mood == .hungry ? .orange : .brand)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .petCard()
    }
}

struct StreakCard: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Memory Streak", systemImage: "flame.fill")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text("\(store.streak) \(store.streak == 1 ? "Day" : "Days")")
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(Color.ink)
            Text("Level \(store.level)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.brand)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .petCard()
    }
}

struct MemoryRow: View {
    @Environment(AppStore.self) private var store
    let memory: Memory

    var body: some View {
        NavigationLink {
            MemoryDetailView(memoryID: memory.id)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "waveform")
                    .foregroundStyle(Color.brand)
                    .frame(width: 40, height: 40)
                    .background(Color.brand.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 2) {
                    Text(memory.title.isEmpty ? "Untitled memory" : memory.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.ink)
                        .lineLimit(1)
                    Text(memory.date, format: .relative(presentation: .named))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .petCard()
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
        .environment(AppStore())
}
