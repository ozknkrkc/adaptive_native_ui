import Flutter
import UIKit

/// Factory for creating iOS 26 native search bar platform views
class iOS26SearchBarViewFactory: NSObject, FlutterPlatformViewFactory {
    private var messenger: FlutterBinaryMessenger

    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }

    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        return iOS26SearchBarPlatformView(
            frame: frame,
            viewIdentifier: viewId,
            arguments: args,
            binaryMessenger: messenger
        )
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}

/// Native iOS search bar implementation with UISearchBar.
///
/// Embedded as a regular platform view inside the Flutter view hierarchy —
/// it never touches the root view controller, so Flutter navigation,
/// lifecycle and hot reload keep working normally.
class iOS26SearchBarPlatformView: NSObject, FlutterPlatformView, UISearchBarDelegate {
    private var _view: UIView
    private var searchBar: UISearchBar!
    private var channel: FlutterMethodChannel
    private var isDark: Bool = false

    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger
    ) {
        _view = UIView(frame: frame)

        channel = FlutterMethodChannel(
            name: "adaptive_native_ui/ios26_search_bar_\(viewId)",
            binaryMessenger: messenger
        )

        super.init()

        createNativeSearchBar(with: args)

        if let config = args as? [String: Any] {
            isDark = config["isDark"] as? Bool ?? false
        }
        _view.overrideUserInterfaceStyle = isDark ? .dark : .light

        channel.setMethodCallHandler { [weak self] (call, result) in
            self?.handleMethodCall(call, result: result)
        }
    }

    func view() -> UIView {
        return _view
    }

    private func createNativeSearchBar(with args: Any?) {
        searchBar = UISearchBar()
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal

        if let config = args as? [String: Any] {
            if let placeholder = config["placeholder"] as? String {
                searchBar.placeholder = placeholder
            }
            if let text = config["text"] as? String, !text.isEmpty {
                searchBar.text = text
            }
            if let argb = config["tint"] as? Int {
                searchBar.tintColor = UIColor(argb: argb)
            }
            if let enabled = config["enabled"] as? Bool {
                searchBar.isUserInteractionEnabled = enabled
                searchBar.alpha = enabled ? 1.0 : 0.5
            }
        }

        _view.addSubview(searchBar)
        NSLayoutConstraint.activate([
            searchBar.leadingAnchor.constraint(equalTo: _view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: _view.trailingAnchor),
            searchBar.centerYAnchor.constraint(equalTo: _view.centerYAnchor),
        ])
    }

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setText":
            if let args = call.arguments as? [String: Any],
               let text = args["text"] as? String {
                searchBar.text = text
            }
            result(nil)

        case "setPlaceholder":
            if let args = call.arguments as? [String: Any],
               let placeholder = args["placeholder"] as? String {
                searchBar.placeholder = placeholder
            }
            result(nil)

        case "setTint":
            if let args = call.arguments as? [String: Any],
               let argb = args["color"] as? Int {
                searchBar.tintColor = UIColor(argb: argb)
            }
            result(nil)

        case "setEnabled":
            if let args = call.arguments as? [String: Any],
               let enabled = args["enabled"] as? Bool {
                searchBar.isUserInteractionEnabled = enabled
                searchBar.alpha = enabled ? 1.0 : 0.5
            }
            result(nil)

        case "setBrightness":
            if let args = call.arguments as? [String: Any],
               let dark = args["isDark"] as? Bool {
                isDark = dark
                _view.overrideUserInterfaceStyle = dark ? .dark : .light
            }
            result(nil)

        case "focus":
            searchBar.becomeFirstResponder()
            result(nil)

        case "unfocus":
            searchBar.resignFirstResponder()
            result(nil)

        case "getIntrinsicSize":
            let size = searchBar.intrinsicContentSize
            result(["width": Double(size.width), "height": Double(size.height)])

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - UISearchBarDelegate

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        channel.invokeMethod("onQueryChanged", arguments: ["query": searchText])
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        channel.invokeMethod("onSubmitted", arguments: ["query": searchBar.text ?? ""])
        searchBar.resignFirstResponder()
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        channel.invokeMethod("onCancelled", arguments: nil)
        searchBar.resignFirstResponder()
    }

    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(true, animated: true)
        channel.invokeMethod("onFocusChanged", arguments: ["focused": true])
    }

    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(false, animated: true)
        channel.invokeMethod("onFocusChanged", arguments: ["focused": false])
    }
}
