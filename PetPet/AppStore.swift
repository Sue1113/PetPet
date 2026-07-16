//
//  AppStore.swift
//  PetPet
//

import Foundation
import Observation
import UserNotifications

@Observable
final class AppStore {
    var memories: [Memory] = [] { didSet { save() } }
    var pet = PetState() { didSet { save() } }
    var profile = UserProfile() { didSet { save() } }
    var theme: ThemeChoice = .auto { didSet { save() } }
    var reminders = ReminderSettings() { didSet { save() } }
    var promptIndex = 0

    static let prompts = [
        "What made you smile today?",
        "How was your day yesterday?",
        "What's your favourite colour today?",
        "Who did you spend time with today?",
        "What was the best part of your day?",
        "Did you do anything new or fun?",
        "What did you do today?",
        "Anything else you want to remember?",
    ]

    var dailyPrompt: String {
        let dayOffset = Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0
        return Self.prompts[(dayOffset + promptIndex) % Self.prompts.count]
    }

    func nextPrompt() { promptIndex += 1 }

    // MARK: - Derived pet state

    /// Consecutive days with at least one memory, ending today or yesterday.
    var streak: Int {
        let calendar = Calendar.current
        let days = Set(memories.map { calendar.startOfDay(for: $0.date) })
        guard !days.isEmpty else { return 0 }
        var day = calendar.startOfDay(for: .now)
        if !days.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day),
                  days.contains(yesterday) else { return 0 }
            day = yesterday
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    var level: Int { 1 + memories.count / 5 }

    var hoursSinceFed: Double { Date.now.timeIntervalSince(pet.lastFed) / 3600 }

    /// 1 = full, 0 = starving. Empties over 24 hours.
    var fullness: Double { max(0, min(1, 1 - hoursSinceFed / 24)) }

    var mood: Mood {
        if hoursSinceFed < 8 { .happy } else if hoursSinceFed < 24 { .okay } else { .hungry }
    }

    func feed() { pet.lastFed = .now }

    func add(_ memory: Memory) {
        memories.insert(memory, at: 0)
        feed()
    }

    func update(_ memory: Memory) {
        if let index = memories.firstIndex(where: { $0.id == memory.id }) {
            memories[index] = memory
        }
    }

    func delete(_ memory: Memory) {
        memories.removeAll { $0.id == memory.id }
        if let file = memory.audioFileName {
            try? FileManager.default.removeItem(at: Self.recordingsDirectory.appendingPathComponent(file))
        }
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var memories: [Memory]
        var pet: PetState
        var profile: UserProfile
        var theme: ThemeChoice
        var reminders: ReminderSettings
    }

    private static var storeURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("petpet.json")
    }

    static var recordingsDirectory: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Recordings", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private var loading = false

    init() {
        loading = true
        defer { loading = false }
        guard let data = try? Data(contentsOf: Self.storeURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        memories = snapshot.memories
        pet = snapshot.pet
        profile = snapshot.profile
        theme = snapshot.theme
        reminders = snapshot.reminders
    }

    private func save() {
        guard !loading else { return }
        let snapshot = Snapshot(memories: memories, pet: pet, profile: profile, theme: theme, reminders: reminders)
        if let data = try? JSONEncoder().encode(snapshot) {
            try? data.write(to: Self.storeURL, options: .atomic)
        }
    }

    // MARK: - Reminders

    func syncNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard reminders.feedDaily || reminders.memoryReminder else { return }
        center.requestAuthorization(options: [.alert, .sound, .badge]) { [self] granted, _ in
            guard granted else { return }
            if reminders.feedDaily {
                schedule(center: center, id: "feed", hour: 18,
                         title: "It's time to feed me!",
                         body: "\(pet.name) is waiting for today's memory.")
            }
            if reminders.memoryReminder {
                schedule(center: center, id: "memory", hour: 9,
                         title: "Good morning! I have a new question for you today",
                         body: dailyPrompt)
            }
        }
    }

    private func schedule(center: UNUserNotificationCenter, id: String, hour: Int, title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        var components = DateComponents()
        components.hour = hour
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
