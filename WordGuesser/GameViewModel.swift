//
//  GameViewModel.swift
//  WordGuesser
//
//  Created by Assistant on 04/10/25.
//

import Foundation
import Combine
import SwiftUI

enum Language: String, Codable, CaseIterable, Identifiable {
    case english = "en"
    case spanish = "es"
    case italian = "it"
    case french = "fr"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "Inglês"
        case .spanish: return "Espanhol"
        case .italian: return "Italiano"
        case .french: return "Francês"
        }
    }
}

struct WordEntry: Codable {
    let word: String
    let language: Language
}

// A lenient decodable that matches JSON with or without extra fields like `id`
private struct DecodableWordEntry: Decodable {
    let word: String
    let language: Language
}

@MainActor
final class GameViewModel: ObservableObject {
    @Published private(set) var score: Int = 0
    @Published private(set) var currentWord: WordEntry?
    @Published private(set) var options: [Language] = []
    @Published private(set) var loadedFromJSON: Bool = false

    private var allWords: [WordEntry] = []
    private let jsonFileName = "words"

    init() {
        loadWords()
        nextQuestion()
    }

    func reset() {
        score = 0
        nextQuestion()
    }

    func answer(_ language: Language) {
        guard let current = currentWord else { return }
        if language == current.language {
            score += 10
        } else {
            score = 0
        }
        nextQuestion()
    }

    func nextQuestion() {
        guard let word = pickRandomWord() else {
            currentWord = nil
            options = []
            return
        }
        currentWord = word

        var otherLanguages = Array(Language.allCases)
        if let index = otherLanguages.firstIndex(of: word.language) {
            otherLanguages.remove(at: index)
        }
        let distractors = otherLanguages.shuffled().prefix(3)
        var allOptions = Array(distractors) + [word.language]
        allOptions.shuffle()
        options = allOptions
    }

    private func pickRandomWord() -> WordEntry? {
        guard !allWords.isEmpty else { return nil }
        return allWords.randomElement()
    }

    private func loadWords() {
        do {
            guard let url = Bundle.main.url(forResource: jsonFileName, withExtension: "json") else {
                print("[Game] words.json not found in app bundle. Falling back to embedded words.")
                allWords = Self.fallbackWords
                loadedFromJSON = false
                return
            }
            let data = try Data(contentsOf: url)
            let decodedLenient = try JSONDecoder().decode([DecodableWordEntry].self, from: data)
            let mapped = decodedLenient.map { WordEntry(word: $0.word, language: $0.language) }
            allWords = mapped
            loadedFromJSON = true
            print("[Game] Loaded \(mapped.count) words from JSON (lenient decode).")
        } catch {
            loadedFromJSON = false
            allWords = Self.fallbackWords
            print("[Game] Failed to load or decode words.json: \(error)")
        }
    }

    private static let fallbackWords: [WordEntry] = [
//        .init(word: "apple", language: .english),
        .init(word: "house", language: .english),
//        .init(word: "book", language: .english),
//        .init(word: "cachorro", language: .portuguese),
//        .init(word: "janela", language: .portuguese),
//        .init(word: "amizade", language: .portuguese),
//        .init(word: "perro", language: .spanish),
//        .init(word: "ventana", language: .spanish),
//        .init(word: "amistad", language: .spanish),
//        .init(word: "cane", language: .italian),
//        .init(word: "finestra", language: .italian),
//        .init(word: "amicizia", language: .italian),
//        .init(word: "chien", language: .french),
//        .init(word: "fenêtre", language: .french),
//        .init(word: "amitié", language: .french)
    ]
}
