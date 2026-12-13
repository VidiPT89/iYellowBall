import SpriteKit
#if canImport(UIKit)
import UIKit
#endif

/// A tappable region tracked outside the node tree's hit-testing so touch
/// handling can stay a simple linear scan instead of juggling SKNode names.
struct GameButton {
    let node: SKNode
    let id: String
}

extension GameScene {

    // MARK: HUD

    func buildHUD() {
        for label in [hud.scoreValue, hud.levelValue, hud.bestValue] {
            label.fontSize = 15
            label.fontColor = SKColor(hex: "#ffe28a")
            label.horizontalAlignmentMode = .center
            label.verticalAlignmentMode = .center
            hud.container.addChild(label)
        }
        hud.langButton.fontSize = 16
        hud.langButton.fontColor = .white
        hud.langButton.verticalAlignmentMode = .center
        hud.langHit.fillColor = .clear
        hud.langHit.strokeColor = .clear
        hud.soundButton.fontSize = 16
        hud.soundButton.fontColor = .white
        hud.soundButton.verticalAlignmentMode = .center
        hud.soundHit.fillColor = .clear
        hud.soundHit.strokeColor = .clear
        hud.pauseButton.fillColor = SKColor(white: 1, alpha: 0.08)
        hud.pauseButton.strokeColor = SKColor(hex: "#3a4a7a")
        hud.pauseLabel.fontSize = 14
        hud.pauseLabel.fontColor = .white
        hud.pauseLabel.verticalAlignmentMode = .center
        hud.pauseLabel.horizontalAlignmentMode = .center
        hud.pauseLabel.text = "II"
        for n in [hud.langButton, hud.langHit, hud.soundButton, hud.soundHit, hud.pauseButton, hud.pauseLabel, hud.livesTrack] {
            hud.container.addChild(n)
        }
        addChild(hud.container)

        buttons.append(GameButton(node: hud.langHit, id: "btn-lang"))
        buttons.append(GameButton(node: hud.soundHit, id: "btn-sound"))
        buttons.append(GameButton(node: hud.pauseButton, id: "btn-pause"))
        buttons.append(GameButton(node: hud.pauseLabel, id: "btn-pause"))
    }

    func layoutHUD(size: CGSize) {
        let topBarY = size.height - topSafeInset - 24
        let statsY = size.height - topSafeInset - 54
        let livesY = size.height - topSafeInset - 94
        hud.langButton.position = CGPoint(x: 26, y: topBarY)
        hud.langHit.position = hud.langButton.position
        hud.soundButton.position = CGPoint(x: 62, y: topBarY)
        hud.soundHit.position = hud.soundButton.position
        hud.pauseButton.position = CGPoint(x: size.width - 34, y: topBarY)
        hud.pauseLabel.position = hud.pauseButton.position
        hud.scoreValue.position = CGPoint(x: size.width * 0.2, y: statsY)
        hud.levelValue.position = CGPoint(x: size.width * 0.5, y: statsY)
        hud.bestValue.position = CGPoint(x: size.width * 0.8, y: statsY)
        hud.livesTrack.position = CGPoint(x: size.width / 2, y: livesY)
        fitHUDLabels()
    }

    func fitHUDLabels() {
        for label in [hud.scoreValue, hud.levelValue, hud.bestValue] {
            label.setScale(1)
            label.setScale(min(1, max(1, size.width * 0.3 - 8) / max(1, label.frame.width)))
        }
    }

    func updateScoreLabel() { hud.scoreValue.text = "\(L.t("scoreLabel")): \(score)"; fitHUDLabels() }
    func updateLevelLabel() { hud.levelValue.text = "\(L.t("levelLabel")): \(level)" }
    func updateBestLabel() {
        let best = UserDefaults.standard.integer(forKey: bestKey)
        hud.bestValue.text = "\(L.t("bestLabel")): \(best)"
        fitHUDLabels()
    }
    func updateLivesHUD() {
        hud.livesTrack.removeAllChildren()
        for i in 0..<max(0, lives) {
            let dot = SKShapeNode(circleOfRadius: 6)
            dot.fillColor = SKColor(hex: "#ffd21f")
            dot.strokeColor = SKColor(hex: "#ffb300")
            dot.position = CGPoint(x: CGFloat(i) * 18 - CGFloat(max(0, lives - 1)) * 9, y: 0)
            hud.livesTrack.addChild(dot)
        }
    }

    // MARK: Toast

    func showToast(_ text: String) {
        toastNode?.removeAllActions()
        toastNode?.removeFromParent()
        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.text = text
        label.fontSize = 16
        label.fontColor = SKColor(hex: "#ffd21f")
        label.position = CGPoint(x: size.width / 2, y: size.height - topSafeInset - 125)
        label.alpha = 0
        label.zPosition = 100
        addChild(label)
        toastNode = label
        label.run(.sequence([.fadeIn(withDuration: 0.15), .wait(forDuration: 1.1), .fadeOut(withDuration: 0.25), .removeFromParent()]))
    }

    // MARK: Overlays

    func buildOverlays() {
        // Start overlay
        let start = SKNode()
        start.zPosition = 50
        let startBg = SKShapeNode()
        startBg.name = "bg"
        startBg.fillColor = SKColor(white: 0, alpha: 0.8)
        startBg.strokeColor = .clear
        start.addChild(startBg)
        let title = SKLabelNode(fontNamed: "Menlo-Bold")
        title.fontSize = 30
        title.fontColor = SKColor(hex: "#ffd21f")
        start.addChild(title)
        startTitleLabel = title

        var diffButtons: [Difficulty: (bg: SKShapeNode, name: SKLabelNode, meta: SKLabelNode)] = [:]
        for diff in Difficulty.allCases {
            let bg = SKShapeNode(rectOf: CGSize(width: 150, height: 54), cornerRadius: 10)
            bg.fillColor = SKColor(hex: "#12162a")
            bg.strokeColor = SKColor(hex: "#3a4a7a")
            start.addChild(bg)
            let nameLabel = SKLabelNode(fontNamed: "Menlo-Bold")
            nameLabel.fontSize = 16
            nameLabel.fontColor = .white
            nameLabel.verticalAlignmentMode = .center
            nameLabel.position = CGPoint(x: 0, y: 8)
            bg.addChild(nameLabel)
            let metaLabel = SKLabelNode(fontNamed: "Menlo")
            metaLabel.fontSize = 12
            metaLabel.fontColor = SKColor(hex: "#a6b4d8")
            metaLabel.verticalAlignmentMode = .center
            metaLabel.position = CGPoint(x: 0, y: -12)
            bg.addChild(metaLabel)
            diffButtons[diff] = (bg, nameLabel, metaLabel)
            buttons.append(GameButton(node: bg, id: "diff-\(diff.rawValue)"))
        }
        self.diffButtons = diffButtons

        let dailyBg = SKShapeNode(rectOf: CGSize(width: 190, height: 54), cornerRadius: 10)
        dailyBg.fillColor = SKColor(hex: "#0f2a3a")
        dailyBg.strokeColor = SKColor(hex: "#5cc8ff")
        start.addChild(dailyBg)
        let dailyName = SKLabelNode(fontNamed: "Menlo-Bold")
        dailyName.fontSize = 16
        dailyName.fontColor = .white
        dailyName.verticalAlignmentMode = .center
        dailyName.position = CGPoint(x: 0, y: 8)
        dailyBg.addChild(dailyName)
        let dailyMeta = SKLabelNode(fontNamed: "Menlo")
        dailyMeta.fontSize = 12
        dailyMeta.fontColor = SKColor(hex: "#bfefff")
        dailyMeta.verticalAlignmentMode = .center
        dailyMeta.position = CGPoint(x: 0, y: -12)
        dailyBg.addChild(dailyMeta)
        dailyButton = (dailyBg, dailyName, dailyMeta)
        buttons.append(GameButton(node: dailyBg, id: "daily"))

        let hint = SKLabelNode(fontNamed: "Menlo-Bold")
        hint.fontSize = 14
        hint.fontColor = SKColor(white: 1, alpha: 0.8)
        start.addChild(hint)
        startHintLabel = hint

        let credit = SKLabelNode(fontNamed: "Menlo")
        credit.fontSize = 12
        credit.fontColor = SKColor(white: 1, alpha: 0.55)
        start.addChild(credit)
        creditLabel = credit

        let creditLink = SKLabelNode(fontNamed: "Menlo-Bold")
        creditLink.fontSize = 13
        creditLink.fontColor = SKColor(hex: "#33e0ff")
        creditLink.text = "ividi.dev"
        start.addChild(creditLink)
        creditLinkLabel = creditLink
        buttons.append(GameButton(node: creditLink, id: "open-website"))
        buttons.append(GameButton(node: startBg, id: "start-tap"))

        start.isHidden = true
        addChild(start)
        startOverlay = start

        // Pause overlay
        let pause = SKNode()
        pause.zPosition = 50
        let pauseBg = SKShapeNode()
        pauseBg.fillColor = SKColor(white: 0, alpha: 0.72)
        pauseBg.strokeColor = .clear
        pause.addChild(pauseBg)
        let pauseTitle = SKLabelNode(fontNamed: "Menlo-Bold")
        pauseTitle.fontSize = 28
        pauseTitle.fontColor = SKColor(hex: "#ffd21f")
        pause.addChild(pauseTitle)
        pauseTitleLabel = pauseTitle
        let pauseSub = SKLabelNode(fontNamed: "Menlo")
        pauseSub.fontSize = 14
        pauseSub.fontColor = .white
        pauseSub.position = CGPoint(x: 0, y: -30)
        pause.addChild(pauseSub)
        pauseSubLabel = pauseSub

        // Smaller buttons must be registered (and therefore hit-tested) before the
        // full-screen "tap anywhere to resume" background, since touchesBegan picks
        // the FIRST matching button by insertion order, not by visual z-order.
        let resumeBg = SKShapeNode(rectOf: CGSize(width: 170, height: 44), cornerRadius: 10)
        resumeBg.fillColor = SKColor(hex: "#ffd21f")
        resumeBg.strokeColor = .clear
        pause.addChild(resumeBg)
        let resumeLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        resumeLabel.fontSize = 15
        resumeLabel.fontColor = .black
        resumeLabel.verticalAlignmentMode = .center
        resumeBg.addChild(resumeLabel)
        pauseResumeLabel = resumeLabel
        pauseResumeBg = resumeBg
        buttons.append(GameButton(node: resumeBg, id: "btn-resume"))

        let pauseMenuBg = SKShapeNode(rectOf: CGSize(width: 170, height: 40), cornerRadius: 10)
        pauseMenuBg.fillColor = SKColor(hex: "#12162a")
        pauseMenuBg.strokeColor = SKColor(hex: "#3a4a7a")
        pause.addChild(pauseMenuBg)
        let pauseMenuLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        pauseMenuLabel.fontSize = 14
        pauseMenuLabel.fontColor = .white
        pauseMenuLabel.verticalAlignmentMode = .center
        pauseMenuBg.addChild(pauseMenuLabel)
        pauseMenuLabelNode = pauseMenuLabel
        pauseMenuBgNode = pauseMenuBg
        buttons.append(GameButton(node: pauseMenuBg, id: "btn-menu-pause"))
        buttons.append(GameButton(node: pauseBg, id: "pause-tap"))

        pause.isHidden = true
        addChild(pause)
        pauseOverlay = pause

        // Game over overlay
        let over = SKNode()
        over.zPosition = 50
        let overBg = SKShapeNode()
        overBg.fillColor = SKColor(white: 0, alpha: 0.78)
        overBg.strokeColor = .clear
        over.addChild(overBg)
        let overTitle = SKLabelNode(fontNamed: "Menlo-Bold")
        overTitle.fontSize = 26
        overTitle.fontColor = SKColor(hex: "#ff4d5e")
        overTitle.position = CGPoint(x: 0, y: 70)
        over.addChild(overTitle)
        gameOverTitleLabel = overTitle
        let statsLabel = SKLabelNode(fontNamed: "Menlo")
        statsLabel.fontSize = 15
        statsLabel.fontColor = .white
        statsLabel.numberOfLines = 0
        statsLabel.position = CGPoint(x: 0, y: 10)
        over.addChild(statsLabel)
        gameOverStatsLabel = statsLabel

        let replayBg = SKShapeNode(rectOf: CGSize(width: 170, height: 44), cornerRadius: 10)
        replayBg.fillColor = SKColor(hex: "#ffd21f")
        replayBg.strokeColor = .clear
        replayBg.position = CGPoint(x: 0, y: -50)
        over.addChild(replayBg)
        let replayLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        replayLabel.fontSize = 15
        replayLabel.fontColor = .black
        replayLabel.verticalAlignmentMode = .center
        replayBg.addChild(replayLabel)
        gameOverReplayLabel = replayLabel
        gameOverReplayBg = replayBg
        buttons.append(GameButton(node: replayBg, id: "btn-replay"))

        let closeBg = SKShapeNode(rectOf: CGSize(width: 170, height: 40), cornerRadius: 10)
        closeBg.fillColor = SKColor(hex: "#12162a")
        closeBg.strokeColor = SKColor(hex: "#3a4a7a")
        closeBg.position = CGPoint(x: 0, y: -102)
        over.addChild(closeBg)
        let closeLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        closeLabel.fontSize = 14
        closeLabel.fontColor = .white
        closeLabel.verticalAlignmentMode = .center
        closeBg.addChild(closeLabel)
        gameOverCloseLabel = closeLabel
        gameOverCloseBg = closeBg
        buttons.append(GameButton(node: closeBg, id: "btn-close"))

        over.isHidden = true
        addChild(over)
        gameOverOverlay = over
    }

    func layoutOverlays(size: CGSize) {
        let full = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        for overlay in [startOverlay, pauseOverlay, gameOverOverlay] {
            guard let bg = overlay?.children.first as? SKShapeNode else { continue }
            bg.path = CGPath(rect: full, transform: nil)
        }
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        startTitleLabel?.position = CGPoint(x: center.x, y: center.y + 150)
        startHintLabel?.position = CGPoint(x: center.x, y: center.y - 196)
        creditLabel?.position = CGPoint(x: center.x, y: center.y - 236)
        creditLinkLabel?.position = CGPoint(x: center.x, y: center.y - 258)
        let order: [Difficulty] = [.easy, .normal, .hard]
        for (i, diff) in order.enumerated() {
            diffButtons[diff]?.bg.position = CGPoint(x: center.x, y: center.y + 70 - CGFloat(i) * 62)
        }
        dailyButton?.bg.position = CGPoint(x: center.x, y: center.y - 126)
        pauseTitleLabel?.position = center
        pauseSubLabel?.position = CGPoint(x: center.x, y: center.y - 30)
        pauseResumeBg?.position = CGPoint(x: center.x, y: center.y - 70)
        pauseMenuBgNode?.position = CGPoint(x: center.x, y: center.y - 122)
        gameOverTitleLabel?.position = CGPoint(x: center.x, y: center.y + 90)
        gameOverStatsLabel?.position = CGPoint(x: center.x, y: center.y + 20)
        gameOverReplayBg?.position = CGPoint(x: center.x, y: center.y - 50)
        gameOverCloseBg?.position = CGPoint(x: center.x, y: center.y - 102)
    }

    func refreshTexts() {
        hud.langButton.text = L.current == .pt ? "PT" : "EN"
        hud.soundButton.text = SoundEngine.shared.isOn ? "\u{1F50A}" : "\u{1F507}"
        updateScoreLabel(); updateLevelLabel(); updateBestLabel()
        startTitleLabel?.text = L.t("title")
        startHintLabel?.text = L.t("pressStart")
        if let e = diffButtons[.easy] { e.name.text = L.t("diffEasy"); e.meta.text = L.t("diffEasyMeta") }
        if let n = diffButtons[.normal] { n.name.text = L.t("diffNormal"); n.meta.text = L.t("diffNormalMeta") }
        if let h = diffButtons[.hard] { h.name.text = L.t("diffHard"); h.meta.text = L.t("diffHardMeta") }
        dailyButton?.name.text = L.t("dailyBtn")
        dailyButton?.meta.text = L.t("dailyMeta")
        creditLabel?.text = L.t("credit")
        if over, lastResult != nil { showGameOverOverlay() }
        pauseTitleLabel?.text = L.t("pausedTitle")
        pauseSubLabel?.text = L.t("pausedSub")
        pauseResumeLabel?.text = L.t("resumeBtn")
        pauseMenuLabelNode?.text = L.t("menuBtn")
        gameOverReplayLabel?.text = L.t("playAgainBtn")
        gameOverCloseLabel?.text = L.t("closeBtn")
    }

    func showStartOverlay() { startOverlay?.isHidden = false; pauseOverlay?.isHidden = true }
    func hideStartOverlayNode() { startOverlay?.isHidden = true }

    func showGameOverOverlay() {
        guard let result = lastResult else { return }
        gameOverTitleLabel?.text = L.t("loseTitle")
        let bestText = result.isNewBest ? L.t("newBest") : "\(result.best)"
        gameOverStatsLabel?.text = "\(L.t("statScore")): \(score)    \(L.t("statLevel")): \(level)\n\(L.t("statBest")): \(bestText)"
        updateBestLabel()
        gameOverOverlay?.isHidden = false
    }
    func hideGameOverOverlay() { gameOverOverlay?.isHidden = true }

    // MARK: Controls (on-screen D-pad)

    static let dpadButtonRadius: CGFloat = 30
    static let dpadGap: CGFloat = 58
    /// The whole pad is one touch zone read by angle, so a thumb that lands
    /// between two arrows, or slides from one to another, still steers.
    static let dpadReach: CGFloat = 104

    func buildControls() {
        let names = ["up": "\u{25B2}", "down": "\u{25BC}", "left": "\u{25C0}", "right": "\u{25B6}"]
        for (key, glyph) in names {
            let btn = SKShapeNode(circleOfRadius: Self.dpadButtonRadius)
            btn.fillColor = Self.dpadIdle
            btn.strokeColor = SKColor(hex: "#3a4a7a")
            btn.lineWidth = 1.5
            let label = SKLabelNode(fontNamed: "Menlo-Bold")
            label.text = glyph
            label.fontSize = 20
            label.fontColor = .white
            label.verticalAlignmentMode = .center
            btn.addChild(label)
            addChild(btn)
            dpadNodes[key] = btn
        }
    }

    static let dpadIdle = SKColor(white: 1, alpha: 0.08)
    static let dpadLit = SKColor(hex: "#ffd21f").withAlphaComponent(0.45)

    func layoutControls(size: CGSize) {
        if dpadNodes.isEmpty { buildControls() }
        dpadCenter = CGPoint(x: size.width / 2, y: 96 + bottomSafeInset)
        let gap = Self.dpadGap
        for (key, dir) in Self.dpadDirs {
            dpadNodes[key]?.position = CGPoint(x: dpadCenter.x + CGFloat(dir.x) * gap, y: dpadCenter.y - CGFloat(dir.y) * gap)
        }
    }

    static let dpadDirs: [String: Dir] = [
        "up": Dir(x: 0, y: -1), "down": Dir(x: 0, y: 1), "left": Dir(x: -1, y: 0), "right": Dir(x: 1, y: 0),
    ]

    /// Direction for a touch on the pad. `bounded: false` keeps reading a
    /// finger that started on the pad even after it drifts outside it.
    func dpadDir(at p: CGPoint, bounded: Bool = true) -> Dir? {
        let overlays = [splashOverlay, startOverlay, pauseOverlay, gameOverOverlay]
        guard overlays.allSatisfy({ $0?.isHidden != false }) else { return nil }
        let dx = p.x - dpadCenter.x, dy = p.y - dpadCenter.y
        let dist = hypot(dx, dy)
        guard dist >= 10, !bounded || dist <= Self.dpadReach else { return nil }
        // Screen y is up; grid y is down.
        return abs(dx) > abs(dy) ? Dir(x: dx > 0 ? 1 : -1, y: 0) : Dir(x: 0, y: dy > 0 ? -1 : 1)
    }

    func refreshDpadHighlight() {
        let lit = Set(dpadTouches.values.map { "\($0.x),\($0.y)" })
        for (key, dir) in Self.dpadDirs {
            dpadNodes[key]?.fillColor = lit.contains("\(dir.x),\(dir.y)") ? Self.dpadLit : Self.dpadIdle
        }
    }

    // MARK: Direction press tracking

    func pressDir(_ id: AnyHashable, _ dir: Dir) {
        guard !over, splashOverlay?.isHidden != false else { return }
        heldDirs.removeAll { $0.id == id }
        heldDirs.append((id: id, dir: dir))
        ball.queuedDir = dir
        ball.queuedUsed = false
        // Between lives or levels the turn is remembered for when play resumes.
        guard !transitioning else { return }
        tryStart()
        if dir == ball.dir.reversed {
            ball.dir = dir
            ball.lastDir = dir
        } else {
            cornerBack(dir)
        }
    }

    /// A turn pressed just after the ball rolled past an opening still takes
    /// it: the ball steps back to that junction and the queued turn fires there.
    func cornerBack(_ dir: Dir) {
        guard !ball.dir.isZero, dir.x != 0 ? ball.dir.x == 0 : ball.dir.y == 0,
              !maze.isWall(ball.col + dir.x, ball.row + dir.y) else { return }
        let cell = GameConfig.cell
        let width = Double(GameConfig.cols) * cell
        var dx = ball.x - Double(ball.col) * cell
        if dx > width / 2 { dx -= width } else if dx < -width / 2 { dx += width }
        let past = abs(dx) + abs(ball.y - Double(ball.row) * cell)
        guard past > 0.05, past <= GameConfig.cornerGrace else { return }
        ball.x = Double(ball.col) * cell
        ball.y = Double(ball.row) * cell
    }

    func releaseDir(_ id: AnyHashable) {
        guard heldDirs.contains(where: { $0.id == id }) else { return }
        heldDirs.removeAll { $0.id == id }
        if let last = heldDirs.last {
            ball.queuedDir = last.dir
            ball.queuedUsed = false
        } else if ball.queuedUsed {
            // Already taken while held: don't let it fire again at a later opening.
            ball.queuedDir = .zero
            ball.queuedUsed = false
        }
        // A quick tap that hasn't been taken yet stays queued for the next opening.
    }

    func clearHeldInput() {
        heldDirs.removeAll()
        dpadTouches.removeAll()
        swipeStarts.removeAll()
        refreshDpadHighlight()
    }

    // MARK: Game flow helpers

    func tryStart() {
        if over || splashOverlay?.isHidden == false { return }
        if !running {
            running = true
            hideStartOverlayNode()
        } else if gamePaused {
            resumeGame()
        }
    }
    func pauseGame() {
        guard running, !over else { return }
        clearHeldInput()
        ball.queuedDir = .zero
        gamePaused = true
        pauseOverlay?.isHidden = false
    }
    func resumeGame() {
        gamePaused = false
        pauseOverlay?.isHidden = true
    }
    func togglePause() {
        guard running, !over else { return }
        if gamePaused { resumeGame() } else { pauseGame() }
    }

    func handleButtonTap(_ id: String) {
        switch id {
        case "btn-lang": L.toggle(); refreshTexts()
        case "btn-sound": _ = SoundEngine.shared.toggleSound(); refreshTexts()
        case "btn-pause": togglePause()
        case "start-tap": tryStart()
        case "pause-tap": resumeGame()
        case "btn-resume": resumeGame()
        case "btn-menu-pause", "btn-close": newGame(difficulty: difficulty)
        case "btn-replay": newGame(difficulty: difficulty, mode: mode); tryStart()
        case "diff-easy": newGame(difficulty: .easy); tryStart()
        case "diff-normal": newGame(difficulty: .normal); tryStart()
        case "diff-hard": newGame(difficulty: .hard); tryStart()
        case "daily": newGame(difficulty: .normal, mode: Self.dailyMode()); tryStart()
        case "open-website":
            if let url = URL(string: "https://ividi.dev/") { UIApplication.shared.open(url) }
        case "splash-tap": closeSplash()
        default: break
        }
    }

    // MARK: Touch handling

    /// Hidden overlays keep their (often full-screen) hit-boxes in `buttons`
    /// forever, so a plain frame check would let a dismissed overlay's
    /// background keep swallowing every later touch. Walk the parent chain
    /// to make sure the whole ancestor chain is actually visible.
    func isEffectivelyVisible(_ node: SKNode) -> Bool {
        var n: SKNode? = node
        while let cur = n {
            if cur.isHidden || cur.alpha <= 0.01 { return false }
            n = cur.parent
        }
        return true
    }

    func button(at location: CGPoint) -> GameButton? {
        let overlay = [splashOverlay, gameOverOverlay, pauseOverlay, startOverlay]
            .compactMap { $0 }.first { !$0.isHidden }
        return buttons.first { button in
            guard isEffectivelyVisible(button.node) else { return false }
            if let overlay {
                var ancestor: SKNode? = button.node
                while ancestor != nil && ancestor !== overlay { ancestor = ancestor?.parent }
                if ancestor == nil { return false }
            }
            guard let parent = button.node.parent else { return false }
            return button.node.calculateAccumulatedFrame().contains(parent.convert(location, from: self))
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let id = ObjectIdentifier(touch)
            let p = touch.location(in: self)
            if let dir = dpadDir(at: p) {
                dpadTouches[id] = dir
                pressDir(id, dir)
                refreshDpadHighlight()
            } else if let hit = button(at: p) {
                handleButtonTap(hit.id)
            } else if running, !gamePaused, !over {
                // Anywhere else during play: swipe to steer, like a held D-pad direction.
                swipeStarts[id] = p
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let id = ObjectIdentifier(touch)
            let p = touch.location(in: self)
            if let current = dpadTouches[id] {
                guard let dir = dpadDir(at: p, bounded: false), dir != current else { continue }
                dpadTouches[id] = dir
                pressDir(id, dir)
                refreshDpadHighlight()
            } else if let start = swipeStarts[id] {
                let dx = p.x - start.x, dy = p.y - start.y
                guard max(abs(dx), abs(dy)) >= 14 else { continue }
                let dir = abs(dx) > abs(dy) ? Dir(x: dx > 0 ? 1 : -1, y: 0) : Dir(x: 0, y: dy > 0 ? -1 : 1)
                swipeStarts[id] = p
                if heldDirs.first(where: { $0.id == AnyHashable(id) })?.dir != dir { pressDir(id, dir) }
            }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let id = ObjectIdentifier(touch)
            swipeStarts.removeValue(forKey: id)
            if dpadTouches.removeValue(forKey: id) != nil { refreshDpadHighlight() }
            releaseDir(id)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }

    // MARK: Keyboard handling (see GameSKView for the UIPress forwarding)

    func handleKeyDown(_ key: String) {
        guard !heldDirs.contains(where: { $0.id == AnyHashable(key) }) else { return }
        if splashOverlay?.isHidden == false {
            if key == " " || key == "Escape" { closeSplash() }
            return
        }
        if over {
            if key == " " || key == "Escape" { newGame(difficulty: difficulty, mode: mode) }
            return
        }
        if let dir = Self.keyToDir(key) {
            pressDir(key, dir)
        } else if key == " " {
            tryStart()
        }
        if key == "p" || key == "P" || key == "Escape" { togglePause() }
    }

    func handleKeyUp(_ key: String) {
        if Self.keyToDir(key) != nil { releaseDir(key) }
    }

    static func keyToDir(_ key: String) -> Dir? {
        switch key {
        case "ArrowLeft", "a", "A": return Dir(x: -1, y: 0)
        case "ArrowRight", "d", "D": return Dir(x: 1, y: 0)
        case "ArrowUp", "w", "W": return Dir(x: 0, y: -1)
        case "ArrowDown", "s", "S": return Dir(x: 0, y: 1)
        default: return nil
        }
    }
}
