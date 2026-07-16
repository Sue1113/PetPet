//
//  ArchiveView.swift
//  PetPet
//

import AVFoundation
import SwiftUI

struct ArchiveView: View {
    @Environment(AppStore.self) private var store
    @State private var search = ""

    private var filtered: [Memory] {
        guard !search.isEmpty else { return store.memories }
        return store.memories.filter {
            $0.title.localizedCaseInsensitiveContains(search)
                || $0.transcript.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.memories.isEmpty {
                    ContentUnavailableView(
                        "No memories yet",
                        systemImage: "books.vertical",
                        description: Text("Record your first memory from the Home tab."))
                } else {
                    List {
                        ForEach(filtered) { memory in
                            NavigationLink {
                                MemoryDetailView(memoryID: memory.id)
                            } label: {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(memory.title.isEmpty ? "Untitled memory" : memory.title)
                                        .font(.subheadline.weight(.semibold))
                                    Text(memory.transcript)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                    Text(memory.date, format: .dateTime.day().month().hour().minute())
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        .onDelete { offsets in
                            for offset in offsets {
                                store.delete(filtered[offset])
                            }
                        }
                    }
                    .searchable(text: $search, prompt: "Search memories")
                }
            }
            .navigationTitle("My Memories")
        }
    }
}

struct MemoryDetailView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let memoryID: UUID
    @State private var showEdit = false
    @State private var confirmDelete = false
    @State private var player: AVAudioPlayer?
    @State private var isPlaying = false

    private var memory: Memory? {
        store.memories.first { $0.id == memoryID }
    }

    var body: some View {
        Group {
            if let memory {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text(memory.date, format: .dateTime.weekday(.wide).day().month(.wide).hour().minute())
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Prompt")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.brand)
                            Text(memory.prompt)
                                .font(.system(.subheadline, design: .rounded).weight(.medium))
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.brand.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))

                        VStack(alignment: .leading, spacing: 8) {
                            Text("What you said")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(memory.transcript.isEmpty ? "No transcript" : memory.transcript)
                                .font(.body)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.card, in: RoundedRectangle(cornerRadius: 14))

                        if memory.audioFileName != nil {
                            Button {
                                togglePlayback(memory)
                            } label: {
                                Label(isPlaying ? "Pause recording" : "Play recording",
                                      systemImage: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.headline)
                            }
                        }

                        Button {
                            confirmDelete = true
                        } label: {
                            Label("Delete Memory", systemImage: "trash")
                                .font(.headline)
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(20)
                }
                .background(Color.cream)
                .navigationTitle(memory.title.isEmpty ? "Untitled memory" : memory.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { showEdit = true }
                    }
                }
                .sheet(isPresented: $showEdit) {
                    EditMemoryView(memory: memory)
                }
                .confirmationDialog("Delete this memory?", isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button("Delete", role: .destructive) {
                        player?.stop()
                        store.delete(memory)
                        dismiss()
                    }
                } message: {
                    Text("This action cannot be undone.")
                }
                .onDisappear { player?.stop() }
            } else {
                ContentUnavailableView("Memory deleted", systemImage: "trash")
            }
        }
    }

    private func togglePlayback(_ memory: Memory) {
        if isPlaying {
            player?.pause()
            isPlaying = false
            return
        }
        guard let file = memory.audioFileName else { return }
        let url = AppStore.recordingsDirectory.appendingPathComponent(file)
        if player == nil {
            try? AVAudioSession.sharedInstance().setCategory(.playback)
            player = try? AVAudioPlayer(contentsOf: url)
        }
        player?.play()
        isPlaying = true
    }
}

struct EditMemoryView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var memory: Memory
    @State private var showSaved = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Title", text: $memory.title)
                }
                Section("What you said") {
                    TextEditor(text: $memory.transcript)
                        .frame(minHeight: 160)
                }
            }
            .navigationTitle("Edit Memory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save Changes") {
                        store.update(memory)
                        showSaved = true
                    }
                    .fontWeight(.semibold)
                }
            }
            .alert("Changes Saved", isPresented: $showSaved) {
                Button("OK") { dismiss() }
            } message: {
                Text("Your memory has been updated.")
            }
        }
    }
}
