//
//  SettingsView.swift
//  WordGuesser
//
//  Created by Gabriel Gardini on 08/01/26.
//
import SwiftUI

struct SettingsView: View {
    @AppStorage("isSoundEnabled") private var isSoundEnabled: Bool = true
    @AppStorage("isMusicEnabled") private var isMusicEnabled: Bool = false
    @AppStorage("isHapticsEnabled") private var isHapticsEnabled: Bool = false

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            // Background gradient #667EEA -> #A259FF
            LinearGradient(
                colors: [Color(hex:"#667EEA"), Color(hex:"#A259FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header similar to StartView: back button + title
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .padding(10)
                            .background(
                                ZStack(alignment: .topLeading) {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(Color.black)
                                        .offset(x: 6, y: 6)
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(Color.white)
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(Color.black, lineWidth: 2)
                                }
                            )
                    }

                    Spacer()

                    Text("Configurações")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)

                    Spacer()

                    // Placeholder to balance layout
                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal)
                .padding(.top)

                // Card content
                VStack(alignment: .leading, spacing: 14) {
                    Text("Áudio")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)

                    AudioToggleRow(
                        icon: "speaker.wave.2.fill",
                        iconColor: Color(hex:"#4DA3FF"),
                        title: "Sons",
                        subtitle: "Efeitos sonoros",
                        isOn: $isSoundEnabled
                    )

//                    AudioToggleRow(
//                        icon: "music.note",
//                        iconColor: Color(hex:"#C06CFF"),
//                        title: "Música",
//                        subtitle: "Música de fundo",
//                        isOn: $isMusicEnabled
//                    )

                    AudioToggleRow(
                        icon: "waveform",
                        iconColor: Color(hex:"#FFA640"),
                        title: "Vibração",
                        subtitle: "Feedback tátil (depende das configurações do sistema)",
                        isOn: $isHapticsEnabled
                    )
                }
                .padding(16)
                .background(
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.black)
                            .offset(x: 6, y: 6)
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.white)
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.black, lineWidth: 2)
                    }
                )
                .padding()

                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

struct AudioToggleRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.black)
                    .frame(width: 44, height: 44)
                    .offset(x: 6, y: 6)
                
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(iconColor)
                    .frame(width: 44, height: 44)
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.black, lineWidth: 2)
                    .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .foregroundColor(.black)
            }

            

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)

                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(Color.black.opacity(0.6))
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .black))
                .labelsHidden()
        }
    }
}

#Preview {
    SettingsView()
}
