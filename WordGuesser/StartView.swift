import SwiftUI

struct StartView: View {
    @State private var score: Int = 0
    @State var showQuiz: Bool = false
    @State private var showSettings: Bool = false
    @AppStorage("maxScore") private var maxScore: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient background (blue -> purple)
                LinearGradient(
                    colors: [
                        Color(red: 0x66/255, green: 0x7E/255, blue: 0xEA/255), // #667EEA
                        Color(red: 0xA2/255, green: 0x59/255, blue: 0xFF/255)  // #A259FF
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 32) {
                    // Top bar buttons: settings and score
                    HStack {
                        Button {
                            showSettings = true
                        } label: {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(.white)
                                .overlay {
                                    Image(systemName: "gearshape")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundStyle(.black)
                                }
                                // Thin stroke for all sides
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .stroke(.black, lineWidth: 3)
                                )
                                // Thicker bottom edge
//                                .overlay(alignment: .bottom) {
//                                    Rectangle()
//                                        .fill(Color.black)
//                                        .frame(height: 3) // make bottom border thicker here
//                                        .clipShape(RoundedCornerClip(corners: [.bottomLeft, .bottomRight], radius: 6))
//                                }
                                .frame(width: 56, height: 44)
                        }
                        .background(
                            ZStack(alignment: .topLeading) {
                                // Shadow block (black plate) shifted down-right
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.black)
                                    .offset(x: 4, y: 4)

                                // Main yellow square
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.white)

                                // Thin black stroke around the yellow
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.black, lineWidth: 2)
                            }
                        )
                        
                        NavigationLink(destination: SettingsView(), isActive: $showSettings) {
                            EmptyView()
                        }
                        .hidden()

                        Spacer()

                        HStack(spacing: 8) {
                            Image(systemName: "trophy.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.black)
                            Text("Recorde: \(maxScore)")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.black)
                           
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 44)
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
                    .padding(.top, 8)

//                    Spacer(minLength: 0)

                    // App icon style mark
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.white)
                        .frame(width: 140, height: 140)
                        .overlay {
                            Image("globe")
                                .resizable()
                                .aspectRatio(contentMode: .fit) // ou .fill, dependendo do efeito desejado
                                .frame(width: 140, height: 140)
                                .padding(.bottom, 30)
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(.black, lineWidth: 6)
                        )
                        .padding(.top, 70)

                    VStack(spacing: 12) {
                        Text("Idiomota")
                            .font(.system(size: 56, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(radius: 0)

                        Text("Advinhe o idioma da palavra no quadro para ganhar pontos! Clique em Jogar para comecar")
                            .font(.system(.headline, design: .rounded))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.95))
                            .padding(.horizontal)
                    }
                    .padding(.top, 4)

                  

                    // Play button
                    Button {
                        showQuiz = true
                    } label: {
                        Text("Jogar")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 64)
                            .background(
                                ZStack(alignment: .topLeading) {
                                    // Shadow block (black plate) shifted down-right
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color.black)
                                        .offset(x: 6, y: 6)

                                    // Main yellow square
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color.orange.opacity(0.95))

                                    // Thin black stroke around the yellow
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(Color.black, lineWidth: 2)
                                }
                            )
                            .padding(.horizontal, 24)
                    }
                    .buttonStyle(.plain)
                    .background(
                        NavigationLink(destination: ContentView(), isActive: $showQuiz) {
                            EmptyView()
                        }
                        .hidden()
                    )

                    Spacer(minLength: 0)
                }
                .padding(.bottom, 24)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct RoundedCornerClip: Shape {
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

#Preview {
    StartView()
}
