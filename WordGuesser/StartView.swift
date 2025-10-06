import SwiftUI

struct StartView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 14/255, green: 84/255, blue: 206/255)
                    .ignoresSafeArea()
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        Text("Guess the Language")
                            .font(.largeTitle)
                            .bold()
                            .foregroundStyle(.white)
                        Text("Guess the language of the word on the board to earn points! Tap Play to start.")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .padding(.horizontal)

                    NavigationLink {
                        ContentView()
                    } label: {
                        Text("Play")
                            .font(.headline)
                    }
//                    .frame(maxWidth: .infinity)
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.roundedRectangle(radius: 5))
                    .tint(.brandButton)
                    .padding(.horizontal)

                    Spacer(minLength: 0)
                }
                .padding(.top, 32)
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

#Preview {
    StartView()
}
