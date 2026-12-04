// PowerMenu — overlay d'alimentation pour SketchyBar
//
// Remplace le popup natif de SketchyBar, qui ne sait afficher qu'une liste
// linéaire ancrée sous son item. Ici : fenêtre centrée sur l'écran actif,
// grille 3×2, blur macOS natif, navigation clavier.
//
// La palette n'est pas codée en dur : elle arrive par variables
// d'environnement depuis plugins/powermenu.sh, qui source colors.sh.

import AppKit

// ── Palette ──────────────────────────────────────────────────────────

/// Parse une couleur au format sketchybar 0xAARRGGBB.
func color(_ env: String, _ fallback: UInt32) -> NSColor {
    var v = fallback
    if let s = ProcessInfo.processInfo.environment[env] {
        let hex = s.hasPrefix("0x") || s.hasPrefix("0X") ? String(s.dropFirst(2)) : s
        if let parsed = UInt32(hex, radix: 16) { v = parsed }
    }
    return NSColor(
        srgbRed: CGFloat((v >> 16) & 0xff) / 255,
        green:   CGFloat((v >> 8) & 0xff) / 255,
        blue:    CGFloat(v & 0xff) / 255,
        alpha:   CGFloat((v >> 24) & 0xff) / 255)
}

enum Palette {
    static let panel  = color("PM_BG",     0xf0272e33)
    static let card   = color("PM_CARD",   0xff2e383c)
    static let fg     = color("PM_FG",     0xffd3c6aa)
    static let dim    = color("PM_DIM",    0xff859289)
    static let accent = color("PM_ACCENT", 0xffa7c080)
    static let crit   = color("PM_CRIT",   0xffe67e80)
    static let border = color("PM_BORDER", 0x33d3c6aa)
}

// ── Actions ──────────────────────────────────────────────────────────

struct Entry {
    let icon: String
    let title: String
    /// Les actions qui ferment la session demandent une seconde validation :
    /// dans un menu piloté au clavier, un ⏎ mal placé est vite arrivé.
    let destructive: Bool
    let run: () -> Void
}

/// PM_DRY_RUN=1 journalise l'action au lieu de l'exécuter : permet de tester
/// la navigation et le garde-fou sans éteindre la machine.
let dryRun = ProcessInfo.processInfo.environment["PM_DRY_RUN"] == "1"

func log(_ s: String) {
    FileHandle.standardError.write(Data("powermenu: \(s)\n".utf8))
}

func shell(_ cmd: String, _ args: [String]) {
    if dryRun { log("[dry-run] \(cmd) \(args.joined(separator: " "))"); return }
    let p = Process()
    p.executableURL = URL(fileURLWithPath: cmd)
    p.arguments = args
    try? p.run()
}

func osascript(_ script: String) {
    shell("/usr/bin/osascript", ["-e", script])
}

/// Verrouillage immédiat réel.
///
/// `CGSession -suspend` n'existe plus sur macOS 26, et `pmset displaysleepnow`
/// ne verrouille pas : il respecte le délai « exiger le mot de passe après… »
/// (300 s sur cette machine). On appelle donc directement le symbole exporté
/// par login.framework — possible depuis un binaire natif, pas depuis un
/// script shell. Le framework n'est plus un fichier sur disque : il est servi
/// par le dyld shared cache, où dlopen sait le trouver.
func lockScreen() {
    if dryRun { log("[dry-run] SACLockScreenImmediate"); return }
    typealias LockFn = @convention(c) () -> Int32
    let paths = [
        "/System/Library/PrivateFrameworks/login.framework/Versions/Current/login",
        "/System/Library/PrivateFrameworks/login.framework/login",
    ]
    for path in paths {
        guard let handle = dlopen(path, RTLD_LAZY) else { continue }
        if let sym = dlsym(handle, "SACLockScreenImmediate") {
            _ = unsafeBitCast(sym, to: LockFn.self)()
            return
        }
    }
    // Repli : éteint l'écran sans garantir le verrouillage.
    FileHandle.standardError.write(Data(
        "powermenu: SACLockScreenImmediate introuvable, repli sur displaysleepnow.\n".utf8))
    FileHandle.standardError.write(Data(
        "  Pour un verrouillage immédiat : sudo sysadminctl -screenLock immediate\n".utf8))
    shell("/usr/bin/pmset", ["displaysleepnow"])
}

let entries: [Entry] = [
    Entry(icon: "\u{f023}", title: "Verrouiller",     destructive: false, run: lockScreen),
    Entry(icon: "\u{f186}", title: "Veille",          destructive: false,
          run: { shell("/usr/bin/pmset", ["sleepnow"]) }),
    Entry(icon: "\u{f108}", title: "Écran de veille", destructive: false,
          run: { shell("/usr/bin/pmset", ["displaysleepnow"]) }),
    Entry(icon: "\u{f08b}", title: "Déconnexion",     destructive: true,
          run: { osascript("tell application \"System Events\" to log out") }),
    Entry(icon: "\u{f021}", title: "Redémarrer",      destructive: true,
          run: { osascript("tell application \"System Events\" to restart") }),
    Entry(icon: "\u{f011}", title: "Éteindre",        destructive: true,
          run: { osascript("tell application \"System Events\" to shut down") }),
]

// ── Géométrie ────────────────────────────────────────────────────────

enum Layout {
    static let cols = 3, rows = 2
    static let cardW: CGFloat = 150, cardH: CGFloat = 130, gap: CGFloat = 16
    static let pad: CGFloat = 28, hintH: CGFloat = 34

    static var gridW: CGFloat { CGFloat(cols) * cardW + CGFloat(cols - 1) * gap }
    static var gridH: CGFloat { CGFloat(rows) * cardH + CGFloat(rows - 1) * gap }
    static var panelW: CGFloat { gridW + 2 * pad }
    static var panelH: CGFloat { gridH + 2 * pad + hintH }
}

// ── Card ─────────────────────────────────────────────────────────────

final class CardView: NSView {
    let entry: Entry
    let index: Int
    var selected = false { didSet { needsDisplay = true } }
    var armed = false    { didSet { needsDisplay = true } }
    var onHover: ((Int) -> Void)?
    var onClick: ((Int) -> Void)?

    init(entry: Entry, index: Int) {
        self.entry = entry
        self.index = index
        super.init(frame: .zero)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways],
            owner: self))
    }

    override func mouseEntered(with event: NSEvent) { onHover?(index) }
    override func mouseUp(with event: NSEvent)      { onClick?(index) }

    override func draw(_ dirtyRect: NSRect) {
        let r = bounds.insetBy(dx: 1, dy: 1)
        let path = NSBezierPath(roundedRect: r, xRadius: 14, yRadius: 14)

        let tint = armed ? Palette.crit : Palette.accent

        if selected {
            tint.withAlphaComponent(0.16).setFill()
        } else {
            Palette.card.setFill()
        }
        path.fill()

        if selected {
            tint.setStroke()
            path.lineWidth = 2
            path.stroke()
        }

        let iconColor = selected ? tint : Palette.fg
        let textColor = selected ? tint : Palette.dim
        let title = armed ? "Confirmer ?" : entry.title

        draw(entry.icon, font: nerdFont(34), color: iconColor, centerY: r.midY + 20)
        draw(title, font: uiFont(13, bold: selected), color: textColor, centerY: r.midY - 34)
    }

    private func draw(_ s: String, font: NSFont, color: NSColor, centerY: CGFloat) {
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
        let size = s.size(withAttributes: attrs)
        s.draw(at: NSPoint(x: bounds.midX - size.width / 2,
                           y: centerY - size.height / 2),
               withAttributes: attrs)
    }
}

func nerdFont(_ size: CGFloat) -> NSFont {
    NSFont(name: "JetBrainsMono Nerd Font", size: size)
        ?? NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
}

func uiFont(_ size: CGFloat, bold: Bool = false) -> NSFont {
    NSFont.systemFont(ofSize: size, weight: bold ? .semibold : .medium)
}

// ── Panneau ──────────────────────────────────────────────────────────

final class PanelView: NSView {
    override func draw(_ dirtyRect: NSRect) {
        let r = bounds.insetBy(dx: 0.5, dy: 0.5)
        let path = NSBezierPath(roundedRect: r, xRadius: 22, yRadius: 22)
        // Teinte translucide seulement : le verre dépoli est fourni par le
        // NSVisualEffectView placé dessous. Un remplissage quasi opaque
        // masquerait complètement le blur.
        Palette.panel.setFill()
        path.fill()
        Palette.border.setStroke()
        path.lineWidth = 1
        path.stroke()

        let hint = "← → ↑ ↓ naviguer   ·   ⏎ valider   ·   échap fermer"
        let attrs: [NSAttributedString.Key: Any] = [
            .font: uiFont(11),
            .foregroundColor: Palette.dim.withAlphaComponent(0.7),
        ]
        let size = hint.size(withAttributes: attrs)
        hint.draw(at: NSPoint(x: bounds.midX - size.width / 2, y: Layout.pad * 0.55),
                  withAttributes: attrs)
    }
}

// ── Racine : clavier et clic extérieur ───────────────────────────────

final class RootView: NSView {
    var cards: [CardView] = []
    var panelFrame: NSRect = .zero
    private var selection = 0

    override var acceptsFirstResponder: Bool { true }

    func select(_ i: Int) {
        guard i >= 0, i < cards.count else { return }
        // Naviguer ailleurs désarme une confirmation en attente.
        if selection != i { cards[selection].armed = false }
        cards[selection].selected = false
        selection = i
        cards[i].selected = true
    }

    func activate(_ i: Int) {
        select(i)
        let card = cards[i]
        if card.entry.destructive && !card.armed {
            card.armed = true
            log("armé : \(card.entry.title) — seconde validation requise")
            return
        }
        let action = card.entry.run
        NSApp.hide(nil)
        action()
        // Laisse le temps au processus fils de démarrer avant de quitter.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { NSApp.terminate(nil) }
    }

    override func mouseUp(with event: NSEvent) {
        // La fenêtre couvre l'écran : tout clic hors du panneau ferme.
        if !panelFrame.contains(convert(event.locationInWindow, from: nil)) {
            NSApp.terminate(nil)
        }
    }

    override func keyDown(with event: NSEvent) {
        let col = selection % Layout.cols
        let row = selection / Layout.cols

        switch event.keyCode {
        case 53:  NSApp.terminate(nil)                                    // échap
        case 36, 76: activate(selection)                                  // ⏎
        case 123: select(row * Layout.cols + (col + Layout.cols - 1) % Layout.cols)  // ←
        case 124: select(row * Layout.cols + (col + 1) % Layout.cols)               // →
        case 126: select(((row + Layout.rows - 1) % Layout.rows) * Layout.cols + col) // ↑
        case 125: select(((row + 1) % Layout.rows) * Layout.cols + col)             // ↓
        case 48:  select((selection + 1) % cards.count)                   // tab
        default:
            // Chiffres 1–6 : accès direct, sans ambiguïté de langue.
            if let c = event.charactersIgnoringModifiers?.first,
               let n = Int(String(c)), n >= 1, n <= cards.count {
                activate(n - 1)
            }
        }
    }
}

// ── Fenêtre ──────────────────────────────────────────────────────────

/// Le niveau de fenêtre reste ajustable sans recompiler : c'est le réglage
/// dont dépend le bon fonctionnement du blur selon l'écran.
func level(from env: String) -> NSWindow.Level {
    switch ProcessInfo.processInfo.environment[env] {
    case "screensaver": return .screenSaver
    case "floating":    return .floating
    case "modal":       return .modalPanel
    default:            return .popUpMenu
    }
}

final class OverlayWindow: NSWindow {
    // Indispensable : une fenêtre borderless refuse le focus clavier par défaut.
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: OverlayWindow!
    /// L'activation est asynchrone : sans cette garde, le resignActive qui
    /// suit immédiatement le lancement fermerait le menu avant qu'il s'affiche.
    private var becameActive = false

    func applicationDidFinishLaunching(_ note: Notification) {
        // L'écran sous le curseur : la barre étant dupliquée sur les trois
        // écrans, le menu s'ouvre là où on vient de cliquer.
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) }
            ?? NSScreen.main ?? NSScreen.screens[0]

        window = OverlayWindow(contentRect: screen.frame,
                               styleMask: .borderless,
                               backing: .buffered,
                               defer: false)
        // Surtout pas .screenSaver : sur le Main Display (le seul écran portant
        // la zone menubar), une fenêtre borderless qui couvre tout l'écran à ce
        // niveau se voit refuser le backdrop par le WindowServer, et le
        // NSVisualEffectView retombe sur du noir opaque. .popUpMenu suffit
        // largement à passer au-dessus des fenêtres ordinaires.
        window.level = level(from: "PM_LEVEL")
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.alphaValue = 0

        let root = RootView(frame: NSRect(origin: .zero, size: screen.frame.size))

        // Flou du bureau entier, puis voile sombre pour le contraste.
        // PM_SCREEN_BLUR=0 le désactive : si un écran refuse le backdrop, cette
        // vue rend du noir opaque, et le panneau garde son propre verre dépoli.
        if ProcessInfo.processInfo.environment["PM_SCREEN_BLUR"] != "0" {
            let blur = NSVisualEffectView(frame: root.bounds)
            blur.material = .fullScreenUI
            blur.blendingMode = .behindWindow
            blur.state = .active
            blur.autoresizingMask = [.width, .height]
            root.addSubview(blur)
        }

        let scrim = NSView(frame: root.bounds)
        scrim.wantsLayer = true
        scrim.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.35).cgColor
        scrim.autoresizingMask = [.width, .height]
        root.addSubview(scrim)

        let panelFrame = NSRect(
            x: (root.bounds.width - Layout.panelW) / 2,
            y: (root.bounds.height - Layout.panelH) / 2,
            width: Layout.panelW, height: Layout.panelH)

        // Verre dépoli propre au panneau, en plus du flou de fond : une vue
        // de cette taille est un cas standard pour le WindowServer, là où un
        // blur plein écran dépend du niveau de fenêtre et de l'écran.
        let panelBlur = NSVisualEffectView(frame: panelFrame)
        panelBlur.material = .hudWindow
        panelBlur.blendingMode = .behindWindow
        panelBlur.state = .active
        panelBlur.wantsLayer = true
        panelBlur.layer?.cornerRadius = 22
        panelBlur.layer?.masksToBounds = true
        root.addSubview(panelBlur)

        let panel = PanelView(frame: NSRect(origin: .zero, size: panelFrame.size))
        panelBlur.addSubview(panel)
        root.panelFrame = panelFrame

        for (i, entry) in entries.enumerated() {
            let col = i % Layout.cols, row = i / Layout.cols
            let card = CardView(entry: entry, index: i)
            card.frame = NSRect(
                x: Layout.pad + CGFloat(col) * (Layout.cardW + Layout.gap),
                y: Layout.pad + Layout.hintH
                   + CGFloat(Layout.rows - 1 - row) * (Layout.cardH + Layout.gap),
                width: Layout.cardW, height: Layout.cardH)
            card.onHover = { [weak root] in root?.select($0) }
            card.onClick = { [weak root] in root?.activate($0) }
            panel.addSubview(card)
            root.cards.append(card)
        }

        window.contentView = root
        root.select(0)

        // macOS 26 refuse le focus clavier à une app .accessory : elle ne peut
        // pas devenir frontmost, et la fenêtre ne reçoit alors aucune touche.
        // On passe donc en .regular le temps de l'activation — une app qui
        // vient d'être lancée a le droit de s'activer.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(root)

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.12
            window.animator().alphaValue = 1
        }
    }

    func applicationDidBecomeActive(_ note: Notification) {
        becameActive = true
    }

    // Si l'utilisateur bascule ailleurs, le menu n'a plus de raison d'être.
    func applicationDidResignActive(_ note: Notification) {
        guard becameActive else { return }
        NSApp.terminate(nil)
    }
}

@main
struct PowerMenu {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        // La policy définitive est posée dans applicationDidFinishLaunching :
        // .accessory ici empêcherait l'app de prendre le focus clavier.
        app.run()
        _ = delegate  // retient le delegate pour toute la durée de vie
    }
}
