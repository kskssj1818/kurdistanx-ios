import SwiftUI
import WebKit
import UIKit

final class WebViewModel: NSObject, ObservableObject {
    static let startURL = URL(string: "https://kurdistanx-r5k2.web.zaka.live")!

    @Published var isLoading = true
    @Published var isOffline = false

    let webView: WKWebView
    private var observations: [NSKeyValueObservation] = []

    override init() {
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        cfg.defaultWebpagePreferences.allowsContentJavaScript = true

        webView = WKWebView(frame: .zero, configuration: cfg)
        super.init()

        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        let bg = UIColor(red: 0.031, green: 0.031, blue: 0.039, alpha: 1)
        webView.backgroundColor = bg
        webView.scrollView.backgroundColor = bg

        observations.append(webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            guard let self = self else { return }
            if webView.estimatedProgress >= 0.99 && self.isLoading {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    self.isLoading = false
                }
            }
        })

        reload()
    }

    func reload() {
        isOffline = false
        isLoading = true
        var req = URLRequest(url: Self.startURL)
        req.cachePolicy = .reloadRevalidatingCacheData
        webView.load(req)
    }

    func goBackIfPossible() -> Bool {
        if webView.canGoBack {
            webView.goBack()
            return true
        }
        return false
    }
}

extension WebViewModel: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        isLoading = true
        isOffline = false
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { self.isLoading = false }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handle(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handle(error)
    }

    private func handle(_ error: Error) {
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain && ns.code == NSURLErrorCancelled { return }
        DispatchQueue.main.async {
            self.isLoading = false
            self.isOffline = true
        }
    }

    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }
        let scheme = (url.scheme ?? "").lowercased()

        if scheme == "http" || scheme == "https" {
            let host = (url.host ?? "").lowercased()
            let internalHost = Self.startURL.host?.lowercased() ?? ""
            if host == internalHost || host.hasSuffix(".web.zaka.live") {
                decisionHandler(.allow)
                return
            }
            if host == "t.me" || host.hasSuffix(".telegram.me") || host == "telegram.me" {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
                decisionHandler(.cancel)
                return
            }
            if navigationAction.targetFrame == nil {
                webView.load(URLRequest(url: url))
                decisionHandler(.cancel)
                return
            }
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            decisionHandler(.cancel)
            return
        }

        if scheme == "about" || scheme == "data" || scheme == "blob" || scheme == "javascript" {
            decisionHandler(.allow)
            return
        }

        UIApplication.shared.open(url, options: [:], completionHandler: nil)
        decisionHandler(.cancel)
    }
}

extension WebViewModel: WKUIDelegate {
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            let host = (url.host ?? "").lowercased()
            if host == (Self.startURL.host?.lowercased() ?? "") || host.hasSuffix(".web.zaka.live") {
                webView.load(URLRequest(url: url))
            } else {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
        return nil
    }

    func webView(_ webView: WKWebView,
                 runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping () -> Void) {
        present(title: nil, message: message, completion: { _ in completionHandler() })
    }

    func webView(_ webView: WKWebView,
                 runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping (Bool) -> Void) {
        present(title: nil, message: message, confirm: true) { ok in completionHandler(ok) }
    }

    private func present(title: String?, message: String, confirm: Bool = false,
                         completion: @escaping (Bool) -> Void = { _ in }) {
        guard let root = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?.rootViewController else {
            completion(false)
            return
        }
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "باشە", style: .default) { _ in completion(true) })
        if confirm {
            alert.addAction(UIAlertAction(title: "پاشگەزبوونەوە", style: .cancel) { _ in completion(false) })
        }
        var top = root
        while let presented = top.presentedViewController { top = presented }
        top.present(alert, animated: true)
    }
}
