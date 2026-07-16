//
//  ContentView.swift
//  PetPet
//
//  Created by Yuan Q on 16/7/2026.
//

import SwiftUI

struct ContentView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        if store.profile.hasOnboarded {
            TabView {
                Tab("Home", systemImage: "house.fill") { HomeView() }
                Tab("Archive", systemImage: "books.vertical.fill") { ArchiveView() }
                Tab("Pet", systemImage: "pawprint.fill") { PetView() }
                Tab("Settings", systemImage: "gearshape.fill") { SettingsView() }
            }
        } else {
            OnboardingView()
        }
    }
}

#Preview {
    ContentView()
        .environment(AppStore())
}
