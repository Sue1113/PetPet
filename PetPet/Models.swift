//
//  Models.swift
//  PetPet
//

import Foundation

enum Companion: String, Codable, CaseIterable, Identifiable {
    case dino, penguin, pig, chicken, bee, snail, octopus, horse

    var id: String { rawValue }
    var imageName: String { "companion-\(rawValue)" }
    var displayName: String {
        switch self {
        case .dino: "Dinosaur"
        case .penguin: "Penguin"
        case .pig: "Piglet"
        case .chicken: "Chicken"
        case .bee: "Bee"
        case .snail: "Snail"
        case .octopus: "Octopus"
        case .horse: "Pony"
        }
    }
}

struct Memory: Codable, Identifiable, Equatable {
    var id = UUID()
    var date = Date()
    var title: String
    var transcript: String
    var prompt: String
    var duration: TimeInterval
    var audioFileName: String?
}

enum Mood: String {
    case happy = "Happy"
    case okay = "Okay"
    case hungry = "Hungry"

    var symbol: String {
        switch self {
        case .happy: "face.smiling"
        case .okay: "face.dashed"
        case .hungry: "fork.knife"
        }
    }
}

struct PetState: Codable {
    var name: String = "Peppy"
    var companion: Companion = .dino
    var lastFed: Date = .now
}

struct UserProfile: Codable {
    var name: String = ""
    var hasOnboarded: Bool = false
}

enum ThemeChoice: String, Codable, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case auto = "Auto"
}

struct ReminderSettings: Codable {
    var feedDaily = false
    var memoryReminder = false
}
