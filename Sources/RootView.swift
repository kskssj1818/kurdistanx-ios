import SwiftUI
import WebKit

struct RootView: View {
    @StateObject private var model = WebViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            Color(red: 0.031, green: 0.031, blue: 0.039)
                .ignoresSafeArea()

            WebContainer(model: model)
                .ignoresSafeArea(.container, edges: .bottom)

            if model.isLoading {
                SplashView()
                    .transition(.opacity)
            }

            if model.isOffline {
                OfflineView { model.reload() }
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.28), value: model.isLoading)
        .animation(.easeOut(duration: 0.2), value: model.isOffline)
        .onChange(of: scenePhase) { phase in
            if phase == .active && model.isOffline {
                model.reload()
            }
        }
    }
}

struct WebContainer: UIViewRepresentable {
    @ObservedObject var model: WebViewModel

    func makeUIView(context: Context) -> WKWebView {
        model.webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct SplashView: View {
    var body: some View {
        ZStack {
            Color(red: 0.031, green: 0.031, blue: 0.039)
                .ignoresSafeArea()

            VStack(spacing: 26) {
                if let logo = UIImage(named: "LaunchLogo") {
                    Image(uiImage: logo)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                } else {
                    Text("KX")
                        .font(.system(size: 46, weight: .heavy))
                        .foregroundColor(Color(red: 0.909, green: 0.737, blue: 0.376))
                }

                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: Color(red: 0.909, green: 0.737, blue: 0.376)))
                    .scaleEffect(1.05)

                Text("چاوەڕوان بە…")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(red: 0.66, green: 0.62, blue: 0.55))
            }
        }
    }
}

struct OfflineView: View {
    let retry: () -> Void

    var body: some View {
        ZStack {
            Color(red: 0.031, green: 0.031, blue: 0.039)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 0.909, green: 0.737, blue: 0.376).opacity(0.18), .clear],
                                center: .top,
                                startRadius: 4,
                                endRadius: 90
                            )
                        )
                        .frame(width: 130, height: 130)
                    Circle()
                        .stroke(Color(red: 0.909, green: 0.737, blue: 0.376).opacity(0.35), lineWidth: 2)
                        .frame(width: 92, height: 92)
                    Text("KX")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(Color(red: 0.909, green: 0.737, blue: 0.376))
                }

                Text("هێڵی ئینتەرنێت نییە")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(red: 0.95, green: 0.93, blue: 0.87))

                Text("تکایە پەیوەندی ئینتەرنێتەکەت بپشکنە و دووبارە هەوڵبدە.")
                    .font(.system(size: 14.5))
                    .foregroundColor(Color(red: 0.66, green: 0.62, blue: 0.55))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 34)

                Button(action: retry) {
                    Text("دووبارە هەوڵبدە")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(Color(red: 0.10, green: 0.08, blue: 0.03))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0.96, green: 0.82, blue: 0.49),
                                         Color(red: 0.776, green: 0.549, blue: 0.125)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal, 44)
                .padding(.top, 6)
            }
        }
    }
}
