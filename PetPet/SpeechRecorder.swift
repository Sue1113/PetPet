//
//  SpeechRecorder.swift
//  PetPet
//

import AVFoundation
import Foundation
import Observation
import Speech

/// Records microphone audio to a file while transcribing it live.
@Observable
final class SpeechRecorder {
    enum State: Equatable {
        case idle, denied, recording, finished
    }

    var state: State = .idle
    var transcript = ""
    var elapsed: TimeInterval = 0
    /// Rolling microphone levels (0...1) for the waveform, newest last.
    var levels: [Double] = Array(repeating: 0.05, count: 36)
    var audioFileName: String?

    private let engine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer? = SFSpeechRecognizer()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var file: AVAudioFile?
    private var timer: Timer?

    func start() {
        transcript = ""
        elapsed = 0
        audioFileName = nil

        AVAudioApplication.requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                guard granted else { self?.state = .denied; return }
                SFSpeechRecognizer.requestAuthorization { status in
                    DispatchQueue.main.async {
                        self?.begin(canTranscribe: status == .authorized)
                    }
                }
            }
        }
    }

    private func begin(canTranscribe: Bool) {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            if canTranscribe, let recognizer, recognizer.isAvailable {
                let request = SFSpeechAudioBufferRecognitionRequest()
                request.shouldReportPartialResults = true
                self.request = request
                task = recognizer.recognitionTask(with: request) { [weak self] result, _ in
                    if let result {
                        DispatchQueue.main.async {
                            self?.transcript = result.bestTranscription.formattedString
                        }
                    }
                }
            }

            let fileName = "\(UUID().uuidString).caf"
            let url = AppStore.recordingsDirectory.appendingPathComponent(fileName)
            let format = engine.inputNode.outputFormat(forBus: 0)
            file = try AVAudioFile(forWriting: url, settings: format.settings)
            audioFileName = fileName

            engine.inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                guard let self else { return }
                self.request?.append(buffer)
                try? self.file?.write(from: buffer)

                guard let channel = buffer.floatChannelData?[0] else { return }
                let frames = Int(buffer.frameLength)
                guard frames > 0 else { return }
                var sum: Float = 0
                for i in 0..<frames { sum += channel[i] * channel[i] }
                let rms = sqrt(sum / Float(frames))
                let level = min(1, Double(rms) * 12)
                DispatchQueue.main.async {
                    self.levels.removeFirst()
                    self.levels.append(max(0.05, level))
                }
            }

            engine.prepare()
            try engine.start()
            state = .recording

            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                self?.elapsed += 0.1
            }
        } catch {
            state = .denied
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        request?.endAudio()
        task?.finish()
        request = nil
        task = nil
        file = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        state = .finished
    }

    func discard() {
        if state == .recording { stop() }
        if let audioFileName {
            try? FileManager.default.removeItem(
                at: AppStore.recordingsDirectory.appendingPathComponent(audioFileName))
        }
        audioFileName = nil
        state = .idle
        transcript = ""
        elapsed = 0
        levels = Array(repeating: 0.05, count: 36)
    }
}

/// Speaks the daily question out loud, as called for in the design.
enum QuestionSpeaker {
    private static let synthesizer = AVSpeechSynthesizer()

    static func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.48
        synthesizer.speak(utterance)
    }
}
