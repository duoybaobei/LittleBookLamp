import AVFoundation
import LittleBookLampCore
import Speech

@MainActor
final class SystemSpeechSynthesizer: NSObject, SpeechSynthesisServicing, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private var continuation: CheckedContinuation<Void, Error>?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, localeIdentifier: String) async throws {
        stop()
        try configurePlaybackSession()

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: localeIdentifier)
        utterance.rate = 0.43
        utterance.pitchMultiplier = 1.05

        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            synthesizer.speak(utterance)
        }
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        continuation?.resume()
        continuation = nil
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            continuation?.resume()
            continuation = nil
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            continuation?.resume()
            continuation = nil
        }
    }

    private func configurePlaybackSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try session.setActive(true)
    }
}

@MainActor
final class SystemSpeechRecognizer: NSObject, SpeechRecognitionServicing {
    private var audioEngine: AVAudioEngine?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var continuation: CheckedContinuation<SpeechRecognitionResult, Error>?

    func recognizeOnce(localeIdentifier: String) async throws -> SpeechRecognitionResult {
        stop()

        guard await requestSpeechAuthorization() else {
            throw LocalSpeechError.permissionDenied
        }
        guard await requestMicrophoneAuthorization() else {
            throw LocalSpeechError.permissionDenied
        }
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier)), recognizer.isAvailable else {
            throw LocalSpeechError.unavailable
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            request.requiresOnDeviceRecognition = true
        }

        let engine = AVAudioEngine()
        let inputNode = engine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        audioEngine = engine
        recognitionRequest = request

        engine.prepare()
        try engine.start()

        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            var bestResult: SpeechRecognitionResult?
            var silenceTimer: Task<Void, Never>?

            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor in
                    guard let self else { return }

                    if let result {
                        let text = result.bestTranscription.formattedString.trimmingCharacters(in: .whitespacesAndNewlines)
                        let segments = result.bestTranscription.segments
                        let confidence = segments.isEmpty ? Float(0.4) : segments.map(\.confidence).reduce(0, +) / Float(segments.count)
                        if !text.isEmpty {
                            bestResult = SpeechRecognitionResult(text: text, confidence: confidence)
                        }
                        if result.isFinal, let bestResult {
                            silenceTimer?.cancel()
                            self.finish(result: .success(bestResult))
                        }
                    }

                    if let error {
                        silenceTimer?.cancel()
                        self.finish(result: .failure(error))
                    }
                }
            }

            silenceTimer = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                await MainActor.run {
                    guard let self else { return }
                    if let bestResult {
                        self.finish(result: .success(bestResult))
                    } else {
                        self.finish(result: .failure(LocalSpeechError.noSpeechDetected))
                    }
                }
            }
        }
    }

    func stop() {
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        recognitionRequest = nil
        recognitionTask = nil
        audioEngine = nil
        continuation?.resume(throwing: LocalSpeechError.noSpeechDetected)
        continuation = nil
    }

    private func finish(result: Result<SpeechRecognitionResult, Error>) {
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        recognitionRequest = nil
        recognitionTask = nil
        audioEngine = nil

        switch result {
        case .success(let speechResult):
            continuation?.resume(returning: speechResult)
        case .failure(let error):
            continuation?.resume(throwing: error)
        }
        continuation = nil
    }

    private func requestSpeechAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    private func requestMicrophoneAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }
}
