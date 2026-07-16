//
//  SettingsView.swift
//  PetPet
//

import SwiftUI

struct SettingsView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            Form {
                Section("Profile") {
                    TextField("Your name", text: $store.profile.name)
                }

                Section {
                    Toggle("Feed \(store.pet.name) daily", isOn: $store.reminders.feedDaily)
                    Toggle("Memory reminder", isOn: $store.reminders.memoryReminder)
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("A gentle nudge from \(store.pet.name) — a feeding reminder in the evening and a new question each morning.")
                }

                Section("Theme") {
                    Picker("Appearance", selection: $store.theme) {
                        ForEach(ThemeChoice.allCases, id: \.self) { choice in
                            Text(choice.rawValue).tag(choice)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("About") {
                    LabeledContent("Memories", value: "\(store.memories.count)")
                    LabeledContent("Streak", value: "\(store.streak) days")
                    LabeledContent("Version", value: "0.1")
                }
            }
            .navigationTitle("Settings")
            .onChange(of: store.reminders.feedDaily) { store.syncNotifications() }
            .onChange(of: store.reminders.memoryReminder) { store.syncNotifications() }
        }
    }
}
