//
//  PetPetApp.swift
//  PetPet
//
//  Created by Yuan Q on 16/7/2026.
//

import SwiftUI

@main
struct PetPetApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .tint(.brand)
                .preferredColorScheme(
                    store.theme == .auto ? nil : (store.theme == .dark ? .dark : .light))
        }
    }
}
