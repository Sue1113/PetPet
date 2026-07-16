//
//  OnboardingView.swift
//  PetPet
//

import SwiftUI

struct OnboardingView: View {
    @Environment(AppStore.self) private var store
    @State private var step = 0
    @State private var name = ""
    @State private var petName = ""
    @State private var companion: Companion = .dino

    var body: some View {
        ZStack {
            Color.cream.ignoresSafeArea()
            VStack(spacing: 0) {
                switch step {
                case 0: welcome
                case 1: askName
                case 2: choosePet
                default: allSet
                }
            }
            .padding(24)
        }
        .animation(.snappy, value: step)
    }

    private var welcome: some View {
        VStack(spacing: 18) {
            Spacer()
            Image("companion-dino")
                .resizable()
                .scaledToFit()
                .frame(height: 220)
            Text("Welcome to PetPet")
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                .foregroundStyle(Color.ink)
            Text("Your companion for memories & joy every day. Answer one little question, feed your pet, watch your garden grow.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            primaryButton("Get Started") { step = 1 }
        }
    }

    private var askName: some View {
        VStack(spacing: 18) {
            Spacer()
            Text("What should we call you?")
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(Color.ink)
            TextField("Margaret", text: $name)
                .font(.title3)
                .multilineTextAlignment(.center)
                .padding(16)
                .background(Color.card, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 20)
            Spacer()
            primaryButton("Next", disabled: name.trimmingCharacters(in: .whitespaces).isEmpty) {
                step = 2
            }
        }
    }

    private var choosePet: some View {
        VStack(spacing: 14) {
            Text("Choose your companion")
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(Color.ink)
                .padding(.top, 20)
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 95), spacing: 12)], spacing: 12) {
                    ForEach(Companion.allCases) { candidate in
                        Button {
                            companion = candidate
                        } label: {
                            VStack(spacing: 6) {
                                Image(candidate.imageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 70)
                                Text(candidate.displayName)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(Color.ink)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(candidate == companion ? Color.brand.opacity(0.15) : Color.card))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(candidate == companion ? Color.brand : .clear, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            TextField("Name your pet (Peppy)", text: $petName)
                .multilineTextAlignment(.center)
                .padding(14)
                .background(Color.card, in: RoundedRectangle(cornerRadius: 14))
            primaryButton("Next") { step = 3 }
        }
    }

    private var allSet: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(companion.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 200)
            Text("You're all set!")
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                .foregroundStyle(Color.ink)
            VStack(alignment: .leading, spacing: 12) {
                Label("Record memories with your voice", systemImage: "mic.fill")
                Label("Feed & care for your companion", systemImage: "heart.fill")
                Label("Look back — memories stay safe in the archive", systemImage: "books.vertical.fill")
            }
            .font(.subheadline)
            .foregroundStyle(Color.ink)
            Spacer()
            primaryButton("Go to Home") {
                store.profile.name = name.trimmingCharacters(in: .whitespaces)
                let trimmedPet = petName.trimmingCharacters(in: .whitespaces)
                store.pet.companion = companion
                if !trimmedPet.isEmpty { store.pet.name = trimmedPet }
                store.profile.hasOnboarded = true
            }
        }
    }

    private func primaryButton(_ title: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(disabled ? Color.brandLight.opacity(0.5) : Color.brand,
                            in: RoundedRectangle(cornerRadius: 16))
        }
        .disabled(disabled)
        .padding(.bottom, 12)
    }
}
