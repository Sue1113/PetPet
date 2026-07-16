//
//  RecordingFlowView.swift
//  PetPet
//

import SwiftUI

struct RecordingFlowView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var recorder = SpeechRecorder()
    @State private var title = ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.cream.ignoresSafeArea()
                if saved {
                    savedView
                } else {
                    switch recorder.state {
                    case .idle, .recording:
                        listeningView
                    case .finished:
                        reviewView
                    case .denied:
                        deniedView
                    }
                }
            }
            .toolbar {
                if !saved {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            recorder.discard()
                            dismiss()
                        }
                    }
                }
            }
        }
        .interactiveDismissDisabled()
        .onAppear { recorder.start() }
    }

    // MARK: Listening

    private var listeningView: some View {
        VStack(spacing: 28) {
            Spacer()
            Text(store.dailyPrompt)
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.ink)
                .padding(.horizontal, 32)
            Text("Listening…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(timeString)
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color.brand)
            WaveformView(levels: recorder.levels)
                .frame(height: 60)
                .padding(.horizontal, 40)
            if !recorder.transcript.isEmpty {
                Text(recorder.transcript)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 32)
            }
            Spacer()
            Button {
                recorder.stop()
            } label: {
                Image(systemName: "stop.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.white)
                    .frame(width: 84, height: 84)
                    .background(Circle().fill(Color.red.gradient))
                    .shadow(color: .red.opacity(0.35), radius: 12, y: 6)
            }
            Text("Tap to stop")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.bottom, 32)
        }
    }

    private var timeString: String {
        let seconds = Int(recorder.elapsed)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    // MARK: Review

    private var reviewView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Nice! You said:")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(Color.ink)

                Text(recorder.transcript.isEmpty
                     ? "We couldn't hear anything — you can still save the audio, or retake."
                     : recorder.transcript)
                    .font(.body)
                    .foregroundStyle(Color.ink)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 6) {
                    Text("Add a title (optional)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("Coffee with Mary", text: $title)
                        .textFieldStyle(.plain)
                        .padding(14)
                        .background(Color.card, in: RoundedRectangle(cornerRadius: 14))
                }

                Button {
                    save()
                } label: {
                    Text("Save Memory")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.brand, in: RoundedRectangle(cornerRadius: 16))
                }

                Button {
                    recorder.discard()
                    recorder.start()
                } label: {
                    Text("Retake")
                        .font(.headline)
                        .foregroundStyle(Color.brand)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16).stroke(Color.brand.opacity(0.4)))
                }
            }
            .padding(24)
        }
    }

    private func save() {
        let memory = Memory(
            title: title.trimmingCharacters(in: .whitespaces),
            transcript: recorder.transcript,
            prompt: store.dailyPrompt,
            duration: recorder.elapsed,
            audioFileName: recorder.audioFileName)
        store.add(memory)
        withAnimation { saved = true }
    }

    // MARK: Saved

    private var savedView: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("Memory saved!")
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                .foregroundStyle(Color.ink)
            Text("Your memory has been safely added to \(store.pet.name)'s archive.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Image(store.pet.companion.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 200)
                .padding(.vertical, 8)
            Spacer()
            Button {
                dismiss()
            } label: {
                Text("Back Home")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.brand, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
    }

    private var deniedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "mic.slash.fill")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("Microphone access is needed")
                .font(.headline)
            Text("Enable microphone and speech recognition for PetPet in Settings to record memories.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

struct WaveformView: View {
    let levels: [Double]

    var body: some View {
        HStack(alignment: .center, spacing: 3) {
            ForEach(Array(levels.enumerated()), id: \.offset) { _, level in
                Capsule()
                    .fill(Color.brand.opacity(0.8))
                    .frame(width: 4, height: max(6, level * 60))
            }
        }
        .animation(.linear(duration: 0.1), value: levels)
    }
}
