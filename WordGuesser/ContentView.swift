//
//  ContentView.swift
//  WordGuesser
//
//  Created by Gabriel Gardini on 04/10/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 14/255, green: 84/255, blue: 206/255)
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    wordCard
                    optionsGrid
//                    controls
                }
                .padding()
            }
            .navigationTitle("Guess the Language")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var wordCard: some View {
        ZStack {
            // Neo-brutalist offset layer (shadow)
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color.white)
                .offset(x: 4, y: 4)

            // Card face + white stroke
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color(red: 131/255, green: 172/255, blue: 246/255))
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .stroke(Color.white, lineWidth: 2)
                )

            VStack(spacing: 8) {
                Text("Score: \(viewModel.score)")
                    .font(.headline)
                    .foregroundColor(.white)
                Text(viewModel.currentWord?.word ?? "—")
                    .font(.system(size: 60, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .foregroundColor(.white)
                    .padding(.top, 4)
            }
            .padding()
        }
        .frame(height: 280)
    }

    private var optionsGrid: some View {
        VStack(spacing: 12) {
            ForEach(0..<2) { row in
                HStack(spacing: 12) {
                    ForEach(0..<2) { col in
                        let index = row * 2 + col
                        if viewModel.options.indices.contains(index) {
                            let lang = viewModel.options[index]
                            Button(action: { viewModel.answer(lang) }) {
                                Text(lang.displayName)
                                    .font(.headline)
                                    .foregroundStyle(Color.white)
                            }
                            .buttonStyle(AnimatedCardButtonStyle())
                        } else {
                            Color.clear
                        }
                    }
                }
            }
        }
    }

//    private var controls: some View {
//        HStack(spacing: 12) {
//            Button("Reiniciar") { viewModel.reset() }
//                .font(.headline)
//                .frame(maxWidth: .infinity)
//                .padding()
//                .foregroundColor(.blue)
//                .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
//                .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
//                .buttonStyle(.plain)
//
//            Button("Próxima") { viewModel.nextQuestion() }
//                .font(.headline)
//                .frame(maxWidth: .infinity)
//                .padding()
//                .foregroundColor(.blue)
//                .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
//                .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
//                .buttonStyle(.plain)
//        }
//    }
}

#Preview {
    ContentView()
}

