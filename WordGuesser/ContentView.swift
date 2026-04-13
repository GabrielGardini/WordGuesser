import SwiftUI
import Foundation
import AVFoundation

struct QuizItem: Codable, Identifiable {
    let id: UUID
    let word: String
    let hint: String
    let language: String

    // CodingKeys excludes `id` so JSON doesn't need to provide it
    private enum CodingKeys: String, CodingKey {
        case word
        case hint
        case language
    }

    init(id: UUID = UUID(), word: String, hint: String, language: String) {
        self.id = id
        self.word = word
        self.hint = hint
        self.language = language
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.word = try container.decode(String.self, forKey: .word)
        self.hint = try container.decode(String.self, forKey: .hint)
        self.language = try container.decode(String.self, forKey: .language)
        // Generate a fresh UUID when JSON doesn't include an id
        self.id = UUID()
    }
}

enum QuizLoader {
    static func load(from fileName: String = "words", withExtension: String = "json") -> [QuizItem] {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: withExtension) else {
            print("QuizLoader: words.json not found in bundle")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            let items = try JSONDecoder().decode([QuizItem].self, from: data)
            return items
        } catch {
            print("QuizLoader decode error: \(error)")
            return []
        }
    }
}

struct ContentView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var score: Int = 0
    @State private var questionIndex: Int = 0
    @State private var progress: Double = 0

    @State private var quizItems: [QuizItem] = []
    @State private var currentItem: QuizItem? = nil
    @State private var currentOptions: [String] = [] // exactly 4 options
    @State private var correctOption: String? = nil

    @State private var pressedOption: String? = nil
    @State private var justPressedOption: String? = nil
    @State private var selectedOption: String? = nil
    
    @State private var showResultBadge: Bool = false
    @State private var isLastAnswerCorrect: Bool? = nil
    @State private var isAnswerLocked: Bool = false
    @State private var showGameOver: Bool = false
    @State private var lives: Int = 3

    @State private var correctPlayer: AVAudioPlayer? = nil
    @State private var wrongPlayer: AVAudioPlayer? = nil

    @AppStorage("maxScore") private var maxScore: Int = 0
    @AppStorage("isSoundEnabled") private var isSoundEnabled: Bool = true
    @AppStorage("isHapticsEnabled") private var isHapticsEnabled: Bool = false

    let teste = false

    // Sound file configuration — change only these names/extensions
    private let correctSoundName: String = "som-acerto"
    private let correctSoundExtension: String = "m4a"
    private let wrongSoundName: String = "som-erro"
    private let wrongSoundExtension: String = "m4a"

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#748DFF"), Color(hex: "#DCC3FC")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
                    // Top bar
                    HStack {
                        Button { dismiss() } label: {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(.white)
                                .overlay {
                                    Image(systemName: "house")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundStyle(.black)
                                }
                                .background(
                                    ZStack(alignment: .topLeading) {
                                        // Shadow block (black plate) shifted down-right
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(Color.black)
                                            .stroke(Color.black, lineWidth: 2)
                                            .offset(x: 5, y: 5)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                    .stroke(.black, lineWidth: 3)
                                            )
                                            

//                                        // Main yellow square
//                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
//                                            .fill(Color.yellow)

                                        // Thin black stroke around the yellow
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    }
                                )
                                .frame(width: 48, height: 40)
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            Text("Pontos:")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundStyle(.black)
                            Text("\(score)")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundStyle(.black)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 40)
                        .background(
                            ZStack(alignment: .topLeading) {
                                // Shadow block (black plate) shifted down-right
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.black)
                                    .offset(x: 6, y: 6)

                                // Main yellow square
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.yellow)

                                // Thin black stroke around the yellow
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.black, lineWidth: 2)
                            }
                        )
                    }
                    .padding(.horizontal)

                    // Progress bar and title
//                    VStack(spacing: 6) {
//                        ZStack(alignment: .leading) {
//                            RoundedRectangle(cornerRadius: 4)
//                                .fill(.black)
//                                .frame(height: 10)
//                                .padding(.horizontal)
//
//                            GeometryReader { proxy in
//                                let usable = proxy.size.width - 32 // match padding
//                                RoundedRectangle(cornerRadius: 4)
//                                    .fill(Color.green)
//                                    .frame(width: max(0, CGFloat(progress) * (usable - 8)), height: 8)
//                                    .padding(.leading, 16) // align with outer padding
//                                    .padding(.vertical, 1)
//                            }
//                            .frame(height: 10)
//                        }
//
//                        Text("Pergunta \(questionIndex + 1) de \(totalQuestions)")
//                            .font(.system(.subheadline, design: .rounded))
//                            .foregroundStyle(.white.opacity(0.95))
//                    }

                    // Lives (hearts)
                    HStack(alignment: .top, spacing: 8) {
                        ForEach(0..<3, id: \.self) { index in
                            if index < lives {
                                ZStack {
                                    // Filled heart with black outline
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundStyle(Color.red)
                                    Image(systemName: "heart")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundStyle(Color.black)
                                }
                                .transition(
                                    .modifier(
                                        active: HeartExplodeRemoval(scale: 1.4, opacity: 0.0),
                                        identity: HeartExplodeRemoval(scale: 1.0, opacity: 1.0)
                                    )
                                )
                            } else {
                                // Empty heart with black outline only
                                Image(systemName: "heart")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundStyle(Color.black)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 20)
                    .padding(.horizontal, 25)
                    .animation(.bouncy(duration: 0.35), value: lives)

                    // Word card
                    ZStack(alignment: .topTrailing) {
                        VStack(spacing: 6) {
                            Text(currentItem?.word ?? "-")
                                .font(.system(size: 42, weight: .black, design: .rounded))
                                .foregroundStyle(Color(.sRGB, white: 0.12, opacity: 1))

                            Text(currentItem?.hint ?? "")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                        .background(
                            ZStack(alignment: .topLeading) {
                                // Shadow block (black plate) shifted down-right
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.black)
                                    .offset(x: 6, y: 6)

                                // Main yellow square
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.white)

                                // Thin black stroke around the yellow
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.black, lineWidth: 2)
                            }
                        )
                        .padding(.horizontal, 20)

                        // NOVO: badge de feedback
                        if showResultBadge, let isCorrect = isLastAnswerCorrect {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(Color.black, lineWidth: 8)
                                .fill(isCorrect ? Color.green : Color.red)
                                .frame(width: 60, height: 60)
                                .overlay {
                                    Image(systemName: isCorrect ? "checkmark" : "xmark")
                                        .font(.system(size: 35, weight: .bold))
                                        .foregroundStyle(.black)
                                }
                                .padding(.top, -18)
                                .padding(.trailing, 10)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }.padding(.top, 2)

                    

                    // Options grid 2x3
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
                        ForEach(currentOptions, id: \.self) { option in
                            Button {
                                if isHapticsEnabled {
                                    let tapGenerator = UIImpactFeedbackGenerator(style: .light)
                                    tapGenerator.prepare()
                                    tapGenerator.impactOccurred()
                                }
                                selectedOption = option
                                handleAnswer(option)
                            } label: {
                                let isHighlighted = (pressedOption == option) || (justPressedOption == option)
                                let showGlobalFeedback = isAnswerLocked
                                // Main fill: default orange, no feedback colors on lock
                                Text(option)
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.black)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 64)
                                    .background(
                                        ZStack(alignment: .topLeading) {
                                            // Shadow block (black plate) shifted down-right
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .fill(Color.black)
                                                .offset(x: 6, y: 6)

                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .fill({
                                                    if showGlobalFeedback {
                                                        let wasCorrect = (isLastAnswerCorrect ?? false)
                                                        if wasCorrect {
                                                            // Only the selected (which is the correct one) should be green
                                                            if selectedOption == option {
                                                                return Color.green
                                                            } else {
                                                                return Color.orange.opacity(0.95)
                                                            }
                                                        } else {
                                                            // Wrong: selected turns red, correct option turns green
                                                            if selectedOption == option {
                                                                return Color.red
                                                            } else if let correct = correctOption, correct == option {
                                                                return Color.green
                                                            } else {
                                                                return Color.orange.opacity(0.95)
                                                            }
                                                        }
                                                    } else {
                                                        return Color.orange.opacity(0.95)
                                                    }
                                                }())

                                            // Animated black stroke
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(Color.black, lineWidth: isHighlighted ? 5 : 2)
                                                .animation(.easeInOut(duration: 0.15), value: isHighlighted)
                                        }
                                    )
                            }
                            .buttonStyle(.plain)
                            
                        }
                    }
                    .allowsHitTesting(!isAnswerLocked)
                    .padding(.horizontal, 20)

                    Spacer()
                }
                .padding(.top, 8)
                .padding(.bottom, 16)
                .onAppear {
                    startQuiz()
                    loadSounds()
                }
            }
            .overlay(
                Group {
                    if showGameOver {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                            .transition(.opacity)
                            .zIndex(1)
                        VStack(spacing: 16) {
                            Text("Fim de jogo")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundStyle(.black)
                            Text("Pontos: \(score)")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(.black)
                            Button {
                                // Fecha modal e volta para StartView
                                dismiss()
                            } label: {
                                Text("Sair")
                                    .font(.system(size: 18, weight: .black, design: .rounded))
                                    .foregroundStyle(.black)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .background(
                                        ZStack(alignment: .topLeading) {
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .fill(Color.black)
                                                .offset(x: 4, y: 4)
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .fill(Color.white)
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(Color.black, lineWidth: 2)
                                        }
                                    )
                                    .padding(.horizontal, 12)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(20)
                        .frame(maxWidth: 300)
                        .background(
                            ZStack(alignment: .topLeading) {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.black)
                                    .offset(x: 6, y: 6)
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.yellow)
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(Color.black, lineWidth: 2)
                            }
                        )
                        .transition(.scale.combined(with: .opacity))
                        .zIndex(2)
                    }
                }
            )
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func loadSounds() {
        func makePlayer(name: String, ext: String) -> AVAudioPlayer? {
            guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
                print("Sound not found in bundle: \(name).\(ext)")
                return nil
            }
            do {
                let player = try AVAudioPlayer(contentsOf: url)
                player.prepareToPlay()
                return player
            } catch {
                print("AVAudioPlayer error for \(name).\(ext): \(error)")
                return nil
            }
        }

        // Assign to our players
        self.correctPlayer = makePlayer(name: correctSoundName, ext: correctSoundExtension)
        self.correctPlayer?.volume = 0.5
        self.wrongPlayer = makePlayer(name: wrongSoundName, ext: wrongSoundExtension)
        self.wrongPlayer?.volume = 0.5
    }

    private func startQuiz() {
        quizItems = QuizLoader.load()
        if quizItems.isEmpty {
            // Fallback sample if JSON missing
            quizItems = [
                QuizItem(word: "Bonjour", hint: "(Bom dia)", language: "Francês"),
                QuizItem(word: "Gracias", hint: "(Obrigado)", language: "Espanhol"),
                QuizItem(word: "Good Morning", hint: "Bom dia", language: "Inglês")
            ]
        }
        quizItems.shuffle()
        questionIndex = 0
        score = 0
        lives = 3
        loadCurrentQuestion()
    }

    private func loadCurrentQuestion() {
        guard !quizItems.isEmpty else { return }
        let idx = questionIndex % quizItems.count
        currentItem = quizItems[idx]
        if let item = currentItem {
            currentOptions = ["Inglês", "Espanhol", "Italiano", "Francês"]
            correctOption = languageName(language: item.language)
        } else {
            currentOptions = []
            correctOption = nil
        }
        // Progress disabled for endless mode
        progress = 0

        // limpar feedback da pergunta anterior
        isLastAnswerCorrect = nil
        showResultBadge = false
        isAnswerLocked = false
        selectedOption = nil
    }

    private func handleAnswer(_ option: String) {
        // se já respondemos e o feedback está visível, ignora novos toques
        guard !isAnswerLocked, let item = currentItem else { return }

        let isCorrect = (option == languageName(language: item.language))
        
        // Play feedback sound only if sound effects are enabled
        if isSoundEnabled {
            if isCorrect {
                correctPlayer?.currentTime = 0
                correctPlayer?.play()
            } else {
                wrongPlayer?.currentTime = 0
                wrongPlayer?.play()
            }
        }

        // guarda resultado e mostra badge
        isLastAnswerCorrect = isCorrect
        isAnswerLocked = true
        // Clear pressed/highlight states to avoid further highlights while locked
        pressedOption = nil
        justPressedOption = nil

        if isCorrect {
            score += 1
            if score > maxScore {
                maxScore = score
            }
        }

//        if !isCorrect {
//            // Mostra modal imediatamente ao errar
//            showGameOver = true
//            return
//        }

        withAnimation(.bouncy(duration: 0.40)) {
            showResultBadge = true
        }

        // espera 2 segundos com o quadrado visível
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.bouncy(duration: 0.1)) {
                showResultBadge = false
            }

            // Se a resposta foi errada, decrementa vida e decide se finaliza
            if isLastAnswerCorrect == false {
                lives = max(0, lives - 1)
                if lives == 0 {
                    showGameOver = true
                    return
                }
            }

            // Avança para a próxima pergunta enquanto houver vidas
            questionIndex += 1
            loadCurrentQuestion()
        }
    }

}

// Local helper for clipping bottom overlays to rounded corners
fileprivate struct ContentViewRoundedCornerClip: Shape {
    var corners: UIRectCorner
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

extension Color {
    init(hex: String) {
        // Remove non-alphanumeric characters
        let hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
            .replacingOccurrences(of: "0x", with: "")
            .uppercased()

        var value: UInt64 = 0
        Scanner(string: hexString).scanHexInt64(&value)

        let a, r, g, b: UInt64
        switch hexString.count {
        case 8: // AARRGGBB
            a = (value & 0xFF00_0000) >> 24
            r = (value & 0x00FF_0000) >> 16
            g = (value & 0x0000_FF00) >> 8
            b = (value & 0x0000_00FF)
        case 6: // RRGGBB
            a = 0xFF
            r = (value & 0xFF00_00) >> 16
            g = (value & 0x00FF_00) >> 8
            b = (value & 0x0000_FF)
        default:
            // Fallback to white if format is unexpected
            a = 0xFF; r = 0xFF; g = 0xFF; b = 0xFF
        }

        self.init(.sRGB,
                  red: Double(r) / 255.0,
                  green: Double(g) / 255.0,
                  blue: Double(b) / 255.0,
                  opacity: Double(a) / 255.0)
    }
}

fileprivate struct HeartExplodeRemoval: ViewModifier {
    let scale: CGFloat
    let opacity: CGFloat

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .opacity(opacity)
    }
}
func languageName (language: String) -> String {
    
    switch language {
    case "en": return "Inglês"
    case "es": return "Espanhol"
    case "it": return "Italiano"
    case "fr": return "Francês"
    default:
        return "Inglês"
    }
}

#Preview {
    ContentView()
}
