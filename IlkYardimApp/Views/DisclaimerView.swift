import SwiftUI

struct DisclaimerView: View {
    @Binding var hasSeenDisclaimer: Bool

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "cross.case.fill")
                .font(.system(size: 60))
                .foregroundStyle(.red)

            Text("İlk Yardım\nEğitim Uygulaması")
                .font(.title.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 16) {
                disclaimerItem(
                    icon: "info.circle.fill",
                    color: .yellow,
                    text: "Bu uygulama eğitim amaçlı hazırlanmıştır. İçerikleri profesyonel tıbbi tavsiye yerine geçmez."
                )
                disclaimerItem(
                    icon: "exclamationmark.triangle.fill",
                    color: .orange,
                    text: "Gerçek bir acil durumda 112'yi arayın ve sertifikalı ilk yardım eğitimi almış kişilerin yönlendirmelerine uyun."
                )
                disclaimerItem(
                    icon: "doc.text.fill",
                    color: .blue,
                    text: "Tüm içerikler özgün olarak hazırlanmış olup 5846 sayılı FSEK kapsamında korunmaktadır."
                )
                disclaimerItem(
                    icon: "lock.shield.fill",
                    color: .green,
                    text: "© 2026 İlk Yardım App. Tüm hakları saklıdır."
                )
            }
            .padding()
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Spacer()

            Button {
                withAnimation {
                    hasSeenDisclaimer = true
                }
            } label: {
                Text("Kabul Ediyorum")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding()
        .appBackground()
    }

    private func disclaimerItem(icon: String, color: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 20)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
        }
    }
}
