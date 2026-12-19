//
//  ContentView.swift
//  SahraSeed
//
//  iOS 18.0+ · SwiftUI · RealityKit · Observation · UserNotifications
//  AVSpeechSynthesizer · Speech · Translation · AuthenticationServices
//

import SwiftUI
import RealityKit
import Observation
import AVFoundation
import Speech
import AuthenticationServices
import UserNotifications
import CoreLocation
import UIKit
#if canImport(Translation)
import Translation
#endif

// MARK: - Models

enum UserRole: String, Codable, CaseIterable, Identifiable {
    case visitor = "Visitor"
    case member = "Local Guide"
    var id: String { rawValue }

    var icon: String {
        switch self {
        case .visitor: return "figure.walk"
        case .member: return "map.fill"
        }
    }

    var blurb: String {
        switch self {
        case .visitor: return "Explore the oasis & learn"
        case .member: return "Guide others & share gear"
        }
    }
}

struct UserProfile: Identifiable, Codable, Hashable {
    var id: UUID
    var appleUserID: String? = nil
    var passwordHash: String? = nil
    var name: String
    var email: String
    var isEmailVerified: Bool
    var role: UserRole
    var area: String
    var bio: String
    var isOnline: Bool
    var itemsShared: [String]
    var stage: Int
    var seeds: Int
    var stageNotes: [Int: String]
}

struct PostComment: Identifiable, Codable, Hashable {
    var id: UUID
    var authorID: UUID
    var authorName: String
    var text: String
    var timestamp: Date
}

struct CommunityPost: Identifiable, Codable, Hashable {
    var id: UUID
    var authorID: UUID
    var authorName: String
    var authorRole: UserRole
    var tag: String
    var content: String
    var timestamp: Date
    var likedByIDs: [UUID]
    var comments: [PostComment]
}

struct AppNotification: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var body: String
    var timestamp: Date
    var isRead: Bool
}

struct ChatMessage: Identifiable, Codable, Hashable {
    var id: UUID
    var senderID: UUID
    var senderName: String
    var isMe: Bool
    var text: String
    var timestamp: Date
    var attachedItem: String?
}

struct AssistantTurn: Identifiable, Codable, Hashable {
    var id: UUID
    var isUser: Bool
    var text: String
    var timestamp: Date
}

struct CraftBlueprint: Identifiable, Codable, Hashable {
    var id = UUID()
    let title: String
    let difficulty: String
    let time: String
    let tools: String
    let steps: [String]
}

struct TargetLanguage: Identifiable, Hashable {
    let id: String
    let name: String
    let code: String
    let localeIdentifier: String
    let nativeName: String
    let samplePhrase: String
}

enum AppTab: String, CaseIterable, Identifiable {
    case map = "Map"
    case feed = "Feed"
    case online = "Online"
    case whispers = "Whispers"
    case ai = "AI"
    case satchel = "Satchel"
    case crafts = "Crafts"
    case voice = "Voice"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .map: return "map.fill"
        case .feed: return "square.text.square.fill"
        case .online: return "person.2.fill"
        case .whispers: return "bubble.left.and.bubble.right.fill"
        case .ai: return "sparkles"
        case .satchel: return "shippingbox.fill"
        case .crafts: return "scissors"
        case .voice: return "waveform"
        }
    }

    var pageIntroTitle: String {
        switch self {
        case .map: return "Liwa Sanctuary Map"
        case .feed: return "Field Dispatches"
        case .online: return "Oasis Roster"
        case .whispers: return "Direct Whispers"
        case .ai: return "Steward Counsel"
        case .satchel: return "Shared Satchel"
        case .crafts: return "Plastic Craft Studio"
        case .voice: return "Voice & Translation"
        }
    }

    var pageIntroLine: String {
        switch self {
        case .map: return "Follow the 5 stages from bare seed to living Ghaf canopy."
        case .feed: return "Verified cleanups, plantings, and field notes (+10 Seeds)."
        case .online: return "Real members and Local Guides active across Liwa."
        case .whispers: return "Coordinate routes and attach satchel gear to messages."
        case .ai: return "Plastic sorting, stage coaching, and stewardship rules."
        case .satchel: return "Tools, water gear, and supplies ready to share."
        case .crafts: return "Turn collected Liwa plastics into AI-guided arts & crafts (+15 Seeds)."
        case .voice: return "Dictate in English, translate, and speak aloud."
        }
    }

    var tutorialTitle: String {
        switch self {
        case .map: return "Interactive Sanctuary Map"
        case .feed: return "Community Feed (+10 Seeds)"
        case .online: return "Online Members Directory"
        case .whispers: return "Direct Whispers"
        case .ai: return "AI Steward Coach"
        case .satchel: return "Your Shareable Satchel"
        case .crafts: return "AI Arts & Crafts Studio"
        case .voice: return "English -> Voice Translator"
        }
    }

    var tutorialDetail: String {
        switch self {
        case .map: return "Your evolving 3D plant sits at the center. Tap the floating beacons for quick actions, or open Settings (gear) to edit your profile."
        case .feed: return "Share real cleanups, plantings, or water tips. AI validation keeps posts genuine. Earn +10 Seeds per post, +2 per like, and +5 per reply."
        case .online: return "Browse real signed-up members, filter by Online or Role, check what gear they carry, and start a Whisper directly."
        case .whispers: return "Send direct messages to other members and toggle the satchel box icon to attach your shareable items to any message."
        case .ai: return "Ask for Stage unlock hints, plastic sorting advice (PET vs HDPE), or ways to earn more Seeds."
        case .satchel: return "Add gear you have available to share (gloves, PET bottles, watering cans). It appears on your profile and in Whispers."
        case .crafts: return "Select or type the plastics you collected (PET bottles, HDPE caps, LDPE bags) and get a step-by-step upcycling blueprint (+15 Seeds)."
        case .voice: return "Speak in English with the microphone or type a phrase, translate it into your target language, and play it aloud."
        }
    }
}

struct StageGuideSpec: Identifiable {
    let stage: Int
    let name: String
    let subtitle: String
    let soilStatus: String
    let instructions: [String]
    let inputPlaceholder: String
    let rewardSeeds: Int
    var id: Int { stage }

    static let all: [Int: StageGuideSpec] = [
        1: StageGuideSpec(
            stage: 1,
            name: "Seed",
            subtitle: "Locked — Needs Soil",
            soilStatus: "No soil yet · Plastics unlock Stage 2",
            instructions: [
                "Pick up litter and plastics around Liwa dunes or trails.",
                "Type the polymer types or items you collected (PET, HDPE, LDPE, PP, bottles, caps, bags).",
                "Unlock soil to sprout Stage 2 and earn +15 Seeds."
            ],
            inputPlaceholder: "e.g. PET bottles, HDPE cap, LDPE bag...",
            rewardSeeds: 15
        ),
        2: StageGuideSpec(
            stage: 2,
            name: "Sprout",
            subtitle: "Liwa Culture & Hidden Gems",
            soilStatus: "Soil active · Cultural discovery",
            instructions: [
                "Explore Liwa's cultural identities, heritage forts, palm farms, and hidden gems.",
                "Write what you experienced in your own words (at least 2 words, 8+ chars).",
                "Advance to Stage 3 (Plant) and earn +15 Seeds."
            ],
            inputPlaceholder: "e.g. Visited Liwa date farms, old watchtower, sand ridges...",
            rewardSeeds: 15
        ),
        3: StageGuideSpec(
            stage: 3,
            name: "Plant",
            subtitle: "Community & Local Voices",
            soilStatus: "Rooted · Safe exchange only",
            instructions: [
                "Talk with other users and Liwa locals about what they experienced.",
                "Use Voice & Translation if they do not speak English.",
                "Log what you discussed without phone numbers, emails, or handles (+20 Seeds)."
            ],
            inputPlaceholder: "e.g. Spoke with locals about falaj irrigation & shade...",
            rewardSeeds: 20
        ),
        4: StageGuideSpec(
            stage: 4,
            name: "Little Tree",
            subtitle: "Plant & Identify Flora",
            soilStatus: "Canopy forming · Botanical ID",
            instructions: [
                "Head to a designated Liwa planting zone and plant a real tree.",
                "Describe plant traits: leaves, venation/reticulation, bark, roots, or blossoms.",
                "Unlock Stage 5 (Complete Tree) and earn +25 Seeds."
            ],
            inputPlaceholder: "e.g. Ghaf sapling, fine pinnate leaves, deep roots, pale blooms...",
            rewardSeeds: 25
        ),
        5: StageGuideSpec(
            stage: 5,
            name: "Complete Tree",
            subtitle: "Reflection & Final Rating",
            soilStatus: "Full canopy · Stewardship complete",
            instructions: [
                "Reflect on every cleanup, conversation, and tree you contributed to Liwa.",
                "Write your personal reflection and save it to your journey log.",
                "Rate how memorable the journey was from 1 to 5 (5 = most memorable)."
            ],
            inputPlaceholder: "Write your final reflection on your Liwa journey...",
            rewardSeeds: 0
        )
    ]
}

enum MapQuickAction: String, CaseIterable, Identifiable {
    case grove = "Grove"
    case quickPost = "Quick Post"
    case whoOnline = "Who's Online"
    case fastWhisper = "Fast Whisper"
    case aiCoach = "AI Coach"
    case tutorial = "Guide"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .grove: return "leaf.fill"
        case .quickPost: return "plus.bubble.fill"
        case .whoOnline: return "antenna.radiowaves.left.and.right"
        case .fastWhisper: return "paperplane.fill"
        case .aiCoach: return "wand.and.stars"
        case .tutorial: return "book.fill"
        }
    }

    var mapPoint: UnitPoint {
        switch self {
        case .grove: return UnitPoint(x: 0.50, y: 0.43)
        case .quickPost: return UnitPoint(x: 0.19, y: 0.27)
        case .whoOnline: return UnitPoint(x: 0.81, y: 0.27)
        case .fastWhisper: return UnitPoint(x: 0.83, y: 0.61)
        case .aiCoach: return UnitPoint(x: 0.17, y: 0.61)
        case .tutorial: return UnitPoint(x: 0.50, y: 0.74)
        }
    }
}

// MARK: - Palette

private enum OasisPalette {
    static let obsidian     = Color(red: 0.032, green: 0.042, blue: 0.044)
    static let deepCanopy   = Color(red: 0.048, green: 0.105, blue: 0.092)
    static let emerald      = Color(red: 0.10, green: 0.56, blue: 0.39)
    static let teal         = Color(red: 0.08, green: 0.42, blue: 0.48)
    static let goldenAmber  = Color(red: 0.88, green: 0.68, blue: 0.34)
    static let warmSand     = Color(red: 0.95, green: 0.88, blue: 0.70)
    static let glassDark    = Color(red: 0.045, green: 0.075, blue: 0.075).opacity(0.82)
    static let strokeGold   = Color(red: 0.88, green: 0.68, blue: 0.34).opacity(0.32)
    static let inkLight     = Color(red: 0.96, green: 0.97, blue: 0.96)
    static let inkMuted     = Color(red: 0.70, green: 0.77, blue: 0.74)
}

// MARK: - Helpers

private enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
}

private func relativeTime(_ date: Date) -> String {
    let s = max(0, Int(Date().timeIntervalSince(date)))
    if s < 60 { return "just now" }
    if s < 3600 { return "\(s / 60)m ago" }
    if s < 86400 { return "\(s / 3600)h ago" }
    return "\(s / 86400)d ago"
}

private func smoothstep(_ t: Float) -> Float {
    let c = max(0, min(1, t))
    return c * c * (3 - 2 * c)
}

private func lerpFloat(_ a: Float, _ b: Float, _ t: Float) -> Float {
    a + (b - a) * t
}

private func cubicCurve2D(
    _ p0: SIMD2<Float>, _ c1: SIMD2<Float>, _ c2: SIMD2<Float>, _ p1: SIMD2<Float>, steps: Int
) -> [SIMD2<Float>] {
    (0...steps).map { i in
        let t = Float(i) / Float(steps)
        let mt = 1 - t
        return (mt * mt * mt) * p0
            + (3 * mt * mt * t) * c1
            + (3 * mt * t * t) * c2
            + (t * t * t) * p1
    }
}

private func linear2D(_ a: SIMD2<Float>, _ b: SIMD2<Float>, steps: Int) -> [SIMD2<Float>] {
    (0...steps).map { i in
        let t = Float(i) / Float(steps)
        return a + (b - a) * t
    }
}

// MARK: - AI Validation, Steward Assistant & Craft Blueprint Generator

private enum AIValidator {
    static func validatePost(_ text: String, tag: String) -> (ok: Bool, reason: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let words = trimmed.split(whereSeparator: \.isWhitespace)
        if trimmed.count < 12 || words.count < 3 {
            return (false, "Write a meaningful update (at least 3 words) so the community can act on it.")
        }
        let lower = trimmed.lowercased()
        let vowels = lower.filter { "aeiou".contains($0) }.count
        let letters = lower.filter(\.isLetter).count
        if letters >= 10 && Double(vowels) / Double(letters) < 0.14 {
            return (false, "That looks like random characters. Share a real cleanup, planting, water tip, or question.")
        }
        let blocked = ["http://", "https://", "free crypto", "dm me for"]
        if blocked.contains(where: { lower.contains($0) }) {
            return (false, "Links and promotional spam are blocked in \(tag) posts.")
        }
        return (true, "")
    }

    static func validateSatchelItem(_ raw: String) -> (ok: Bool, reason: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if trimmed.count < 2 || trimmed.allSatisfy(\.isNumber) {
            return (false, "Enter a real item name (e.g., gloves, PET bottles, watering can).")
        }
        let looksReal = trimmed.count >= 3 && !trimmed.contains("asdf") && !trimmed.contains("qwerty")
        if !looksReal {
            return (false, "Add a specific, shareable item name rather than random text.")
        }
        return (true, "")
    }

    static func craftBlueprint(for rawInput: String) -> CraftBlueprint {
        let q = rawInput.lowercased()
        if q.contains("bottle") || q.contains("pet") {
            return CraftBlueprint(
                title: "Self-Watering Desert Planter",
                difficulty: "Easy",
                time: "15 min",
                tools: "Scissors, cotton string, small pebbles",
                steps: [
                    "Rinse and dry a clear PET bottle thoroughly.",
                    "Cut the bottle horizontally around the upper third.",
                    "Invert the top spout into the bottom base as a funnel.",
                    "Thread a cotton string through the cap hole to wick water up.",
                    "Fill the bottom with water, add soil and a sapling on top."
                ]
            )
        }
        if q.contains("cap") || q.contains("hdpe") {
            return CraftBlueprint(
                title: "Liwa Mosaic Dune Coaster",
                difficulty: "Easy",
                time: "20 min",
                tools: "Cardboard base, non-toxic glue, marker",
                steps: [
                    "Sort clean HDPE bottle caps by sand, amber, green, and blue tones.",
                    "Draw a circular dune or palm-frond outline on sturdy cardboard.",
                    "Arrange caps tightly inside the circle to form a geometric mosaic.",
                    "Glue each cap flat-side down and press firmly for 5 minutes.",
                    "Let dry completely before using as a cup coaster or wall art."
                ]
            )
        }
        if q.contains("bag") || q.contains("ldpe") || q.contains("wrapper") {
            return CraftBlueprint(
                title: "Woven Oasis Tote Strap / Cord",
                difficulty: "Medium",
                time: "25 min",
                tools: "Scissors, tape, crochet hook (optional)",
                steps: [
                    "Flatten and clean soft LDPE bags or wrappers.",
                    "Cut them into even 2 cm horizontal strips to make 'plarn' loops.",
                    "Loop the strips together end-to-end into a long plastic yarn ball.",
                    "Braid three strands tightly to craft a durable strap or keychain.",
                    "Tie both ends securely and share it in your Satchel!"
                ]
            )
        }
        return CraftBlueprint(
            title: "Solar Oasis Lantern Sleeve",
            difficulty: "Easy",
            time: "15 min",
            tools: "Scissors, hole punch, twine, LED tealight",
            steps: [
                "Clean any clear or translucent plastic cup or container.",
                "Cut small geometric star or diamond vents along the sides.",
                "Punch two opposite holes near the rim and tie a twine handle.",
                "Place a battery LED tealight inside (never use an open flame).",
                "Hang near your tent or camp for warm evening desert light."
            ]
        )
    }

    static func reply(for prompt: String, stage: Int, seeds: Int, items: [String]) -> String {
        let q = prompt.lowercased()
        if q.contains("stage") || q.contains("soil") || q.contains("grow") {
            switch stage {
            case 1: return "Stage 1 (Seed): Soil is locked. Log plastics like PET, HDPE, LDPE, PP, bottles, or bags to unlock soil (+15 Seeds)."
            case 2: return "Stage 2 (Sprout): Identify Liwa's cultural identities and hidden gems, then describe what you experienced (+15 Seeds)."
            case 3: return "Stage 3 (Plant): Communicate with users and locals (use TTS if needed), then log the discussion without personal info (+20 Seeds)."
            case 4: return "Stage 4 (Little Tree): Plant a tree in a designated Liwa spot and describe leaves, reticulation, bark, or blossoms (+25 Seeds)."
            default: return "Stage 5 (Complete Tree): Write your reflection, save it, and select a 1–5 rating."
            }
        }
        if q.contains("craft") || q.contains("art") || q.contains("upcycle") {
            return "Open the Crafts tab to turn collected PET bottles, HDPE caps, or LDPE bags into step-by-step upcycling blueprints (+15 Seeds)."
        }
        if q.contains("plastic") || q.contains("pet") || q.contains("hdpe") || q.contains("sort") {
            return "Sort PET (#1 clear bottles) and HDPE (#2 jugs) separately from soft films. Clean, dry items are easiest for Local Guides to accept."
        }
        if q.contains("satchel") || q.contains("share") || q.contains("item") {
            let summary = items.isEmpty ? "nothing listed yet" : items.joined(separator: ", ")
            return "Your satchel currently holds: \(summary). Toggle the box icon inside Whispers to attach those items directly to a message."
        }
        if q.contains("seed") || q.contains("earn") || q.contains("point") {
            return "You have \(seeds) Seeds. Earn +10 for meaningful posts, +2 for likes, +5 for replies, +15 for completed crafts, and +15 to +25 when unlocking Grove stages."
        }
        return "I can coach your Stage \(stage)/5 Grove unlock, check plastic sorting, suggest Crafts, review your \(items.count) satchel item(s), or help phrase a Whisper."
    }
}

// MARK: - Live Speech Recognizer (English Dictation)

@Observable
final class EnglishDictationEngine {
    var transcript = ""
    var isRecording = false
    var errorMessage = ""

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    func toggle(onFinal: @escaping (String) -> Void) {
        if isRecording {
            stop()
            if !transcript.isEmpty { onFinal(transcript) }
            return
        }
        Task { @MainActor in await start() }
    }

    @MainActor
    private func start() async {
        errorMessage = ""
        transcript = ""

        let speechStatus = await withCheckedContinuation { cont in
            SFSpeechRecognizer.requestAuthorization { status in cont.resume(returning: status) }
        }
        guard speechStatus == .authorized else {
            errorMessage = "Speech recognition permission is required. Enable it in Settings."
            return
        }

        let micAllowed: Bool
        if #available(iOS 17.0, *) {
            micAllowed = await AVAudioApplication.requestRecordPermission()
        } else {
            micAllowed = await withCheckedContinuation { cont in
                AVAudioSession.sharedInstance().requestRecordPermission { ok in cont.resume(returning: ok) }
            }
        }
        guard micAllowed else {
            errorMessage = "Microphone access is required to speak in English."
            return
        }

        guard let recognizer, recognizer.isAvailable else {
            errorMessage = "English speech recognizer is unavailable on this device right now."
            return
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let req = SFSpeechAudioBufferRecognitionRequest()
            req.shouldReportPartialResults = true
            request = req

            let input = audioEngine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                self?.request?.append(buffer)
            }

            audioEngine.prepare()
            try audioEngine.start()
            isRecording = true

            task = recognizer.recognitionTask(with: req) { [weak self] result, error in
                guard let self else { return }
                if let result {
                    DispatchQueue.main.async {
                        self.transcript = result.bestTranscription.formattedString
                    }
                }
                if error != nil || (result?.isFinal ?? false) {
                    DispatchQueue.main.async { self.stop() }
                }
            }
        } catch {
            errorMessage = "Could not start microphone capture: \(error.localizedDescription)"
            stop()
        }
    }

    func stop() {
        task?.cancel()
        task = nil
        request?.endAudio()
        request = nil
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        isRecording = false
    }
}

// MARK: - Per-Page Distinct Channel Awakening Driver

@Observable
final class ChannelAwakeningDriver {
    var progress: CGFloat = 0.0
    var activePage: AppTab = .map
    private var timer: Timer?

    func trigger(for page: AppTab) {
        activePage = page
        timer?.invalidate()
        progress = 0.0
        let start = Date()
        let duration: Double = 1.45
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] t in
            let elapsed = Date().timeIntervalSince(start)
            let p = CGFloat(elapsed / duration)
            self?.progress = min(1.25, p)
            if elapsed >= duration {
                self?.progress = 1.25
                t.invalidate()
            }
        }
    }

    var meshOpacity: Double {
        Double(smoothstep(Float((progress - 0.34) / 0.66)))
    }

    var uiOpacity: Double {
        Double(smoothstep(Float((progress - 0.44) / 0.56)))
    }

    var channelAlpha: Double {
        let drawIn = Double(smoothstep(Float(progress / 0.22)))
        let fadeOut = 1.0 - Double(smoothstep(Float((progress - 0.74) / 0.45)))
        let settled = 0.35 + 0.65 * fadeOut
        return max(0, min(1, drawIn * settled))
    }
}

private struct OasisMeshGradient: View {
    let t: Float
    let page: AppTab

    var body: some View {
        let s1: Float = sin(t * 0.42) * 0.10
        let c1: Float = cos(t * 0.36) * 0.10
        let s2: Float = sin(t * 0.30 + 1.3) * 0.08
        let c2: Float = cos(t * 0.40 + 0.9) * 0.08

        let points: [SIMD2<Float>] = [
            SIMD2(0.0, 0.0), SIMD2(0.5 + s1, 0.0), SIMD2(1.0, 0.0),
            SIMD2(0.0, 0.5 + c1), SIMD2(0.5 + s2, 0.5 + c2), SIMD2(1.0, 0.5 - c1),
            SIMD2(0.0, 1.0), SIMD2(0.5 - s1, 1.0), SIMD2(1.0, 1.0)
        ]

        let centerAccent: Color = {
            switch page {
            case .map: return Color(red: 0.07, green: 0.26, blue: 0.20)
            case .feed: return Color(red: 0.14, green: 0.24, blue: 0.14)
            case .online: return Color(red: 0.06, green: 0.22, blue: 0.26)
            case .whispers: return Color(red: 0.12, green: 0.19, blue: 0.24)
            case .ai: return Color(red: 0.18, green: 0.23, blue: 0.12)
            case .satchel: return Color(red: 0.22, green: 0.16, blue: 0.09)
            case .crafts: return Color(red: 0.20, green: 0.18, blue: 0.10)
            case .voice: return Color(red: 0.08, green: 0.24, blue: 0.25)
            }
        }()

        let colors: [Color] = [
            Color(red: 0.02, green: 0.03, blue: 0.035),
            Color(red: 0.04, green: 0.12, blue: 0.11),
            Color(red: 0.03, green: 0.08, blue: 0.10),
            Color(red: 0.04, green: 0.15, blue: 0.12),
            centerAccent,
            Color(red: 0.24, green: 0.17, blue: 0.07),
            Color(red: 0.02, green: 0.05, blue: 0.055),
            Color(red: 0.17, green: 0.12, blue: 0.05),
            Color(red: 0.36, green: 0.25, blue: 0.10)
        ]

        MeshGradient(width: 3, height: 3, points: points, colors: colors)
            .ignoresSafeArea()
    }
}

private struct ChannelAwakeningCanvas: View {
    let t: Float
    let progress: CGFloat
    let alpha: Double
    let page: AppTab

    var body: some View {
        Canvas { (context: inout GraphicsContext, size: CGSize) in
            let w = size.width
            let h = size.height
            let focal = CGPoint(x: w * 0.5, y: h * 0.43)
            let p = CGFloat(smoothstep(Float(progress)))

            switch page {
            case .map:
                for layer in 0..<5 {
                    let fl = CGFloat(layer)
                    let baseY = h * (0.64 + fl * 0.068)
                    let phase = CGFloat(t * 0.15) * (layer % 2 == 0 ? 1 : -1)
                    var path = Path()
                    for i in 0...48 {
                        let u = CGFloat(i) / 48.0
                        let y = baseY + sin(u * .pi * (1.6 + fl * 0.2) + phase) * (15 - fl * 1.5)
                        if i == 0 { path.move(to: CGPoint(x: u * w, y: y)) }
                        else { path.addLine(to: CGPoint(x: u * w, y: y)) }
                    }
                    context.stroke(path.trimmedPath(from: 0, to: min(1, p * 1.2)), with: .color(OasisPalette.goldenAmber.opacity(0.55 * alpha)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                }
                for qa in MapQuickAction.allCases where qa != .grove {
                    let target = CGPoint(x: qa.mapPoint.x * w, y: qa.mapPoint.y * h)
                    var line = Path()
                    line.move(to: focal)
                    line.addLine(to: target)
                    context.stroke(line.trimmedPath(from: 0, to: min(1, p * 1.25)), with: .color(OasisPalette.warmSand.opacity(0.50 * alpha)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                }

            case .feed:
                for i in 0..<7 {
                    let y = h * (0.16 + CGFloat(i) * 0.105)
                    var rule = Path()
                    rule.move(to: CGPoint(x: 20, y: y))
                    rule.addLine(to: CGPoint(x: w - 20, y: y))
                    context.stroke(rule.trimmedPath(from: 0, to: min(1, p * (1.35 - CGFloat(i) * 0.06))), with: .color(OasisPalette.goldenAmber.opacity(0.45 * alpha)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                }

            case .online:
                for i in 0..<4 {
                    let r = CGFloat(i + 1) * 74
                    var arc = Path()
                    arc.addArc(center: focal, radius: r, startAngle: .degrees(-160), endAngle: .degrees(20), clockwise: false)
                    context.stroke(arc.trimmedPath(from: 0, to: min(1, p * 1.25)), with: .color(Color(red: 0.42, green: 0.88, blue: 0.84).opacity(0.48 * alpha)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                }

            case .whispers:
                for i in 0..<5 {
                    let offset = CGFloat(i) * 44
                    var zig = Path()
                    zig.move(to: CGPoint(x: 18, y: 120 + offset))
                    zig.addLine(to: CGPoint(x: w * 0.5, y: 155 + offset))
                    zig.addLine(to: CGPoint(x: w - 18, y: 120 + offset))
                    context.stroke(zig.trimmedPath(from: 0, to: min(1, p * 1.3)), with: .color(OasisPalette.warmSand.opacity(0.48 * alpha)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                }

            case .ai:
                for i in 0..<4 {
                    let r = CGFloat(i + 1) * 58
                    var d = Path()
                    d.move(to: CGPoint(x: focal.x, y: focal.y - r))
                    d.addLine(to: CGPoint(x: focal.x + r, y: focal.y))
                    d.addLine(to: CGPoint(x: focal.x, y: focal.y + r))
                    d.addLine(to: CGPoint(x: focal.x - r, y: focal.y))
                    d.closeSubpath()
                    context.stroke(d.trimmedPath(from: 0, to: min(1, p * 1.25)), with: .color(OasisPalette.goldenAmber.opacity(0.50 * alpha)), style: StrokeStyle(lineWidth: 1.15, lineCap: .round))
                }

            case .satchel:
                for i in 0..<4 {
                    let inset = CGFloat(24 + i * 26)
                    let rect = Path(roundedRect: CGRect(x: inset, y: 110 + CGFloat(i) * 32, width: w - inset * 2, height: h * 0.52), cornerRadius: 20)
                    context.stroke(rect.trimmedPath(from: 0, to: min(1, p * 1.25)), with: .color(OasisPalette.goldenAmber.opacity(0.42 * alpha)), style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
                }

            case .crafts:
                for i in 0..<4 {
                    let r = CGFloat(i + 1) * 52
                    var hex = Path()
                    for s in 0..<6 {
                        let a = CGFloat(s) * .pi / 3.0 - .pi / 6.0
                        let pt = CGPoint(x: focal.x + cos(a) * r, y: focal.y + sin(a) * r)
                        if s == 0 { hex.move(to: pt) } else { hex.addLine(to: pt) }
                    }
                    hex.closeSubpath()
                    context.stroke(hex.trimmedPath(from: 0, to: min(1, p * 1.25)), with: .color(OasisPalette.goldenAmber.opacity(0.48 * alpha)), style: StrokeStyle(lineWidth: 1.15, lineCap: .round))
                }

            case .voice:
                for i in 0..<5 {
                    let midY = h * (0.28 + CGFloat(i) * 0.10)
                    var wave = Path()
                    for x in stride(from: CGFloat(16), through: w - 16, by: 6) {
                        let y = midY + sin((x / w) * .pi * 4 + CGFloat(t * 2.2) + CGFloat(i)) * 18
                        if x == 16 { wave.move(to: CGPoint(x: x, y: y)) }
                        else { wave.addLine(to: CGPoint(x: x, y: y)) }
                    }
                    context.stroke(wave.trimmedPath(from: 0, to: min(1, p * 1.3)), with: .color(Color(red: 0.44, green: 0.90, blue: 0.82).opacity(0.52 * alpha)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
                }
            }

            let hudPath = Path(roundedRect: CGRect(x: 16, y: 10, width: w - 32, height: 56), cornerRadius: 20)
            context.stroke(hudPath.trimmedPath(from: 0, to: min(1, p * 1.4)), with: .color(OasisPalette.goldenAmber.opacity(0.52 * alpha)), lineWidth: 1.3)

            let dockPath = Path(roundedRect: CGRect(x: 10, y: h - 78, width: w - 20, height: 56), cornerRadius: 22)
            context.stroke(dockPath.trimmedPath(from: 0, to: min(1, p * 1.4)), with: .color(OasisPalette.goldenAmber.opacity(0.52 * alpha)), lineWidth: 1.3)
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

struct LiveOasisBackgroundView: View {
    var page: AppTab = .map
    var transitionKey: AnyHashable = 0
    var driver: ChannelAwakeningDriver? = nil
    @State private var localDriver = ChannelAwakeningDriver()

    private var activeDriver: ChannelAwakeningDriver { driver ?? localDriver }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = Float(timeline.date.timeIntervalSinceReferenceDate)
            ZStack {
                OasisMeshGradient(t: t, page: page)
                    .opacity(activeDriver.meshOpacity)
                ChannelAwakeningCanvas(
                    t: t,
                    progress: activeDriver.progress,
                    alpha: activeDriver.channelAlpha,
                    page: page
                )
                RadialGradient(
                    colors: [Color.clear, Color.black.opacity(0.54)],
                    center: .center,
                    startRadius: 170,
                    endRadius: 620
                )
                .opacity(activeDriver.meshOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
        }
        .onAppear { activeDriver.trigger(for: page) }
        .onChange(of: transitionKey) { _, _ in activeDriver.trigger(for: page) }
    }
}

// MARK: - Notification Manager

final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func requestAuthorization() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func sendLocalNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}

// MARK: - Live Location Manager

@Observable
final class OasisLocationManager: NSObject, CLLocationManagerDelegate {
    var coordinateText: String = "Locating GPS…"
    var labelText: String = "SYNCING"

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func requestLocation() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
            manager.startUpdatingLocation()
        case .denied, .restricted:
            coordinateText = "Location Disabled"
            labelText = "ENABLE IN SETTINGS"
        @unknown default:
            break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            coordinateText = "Locating GPS…"
            labelText = "SYNCING"
            manager.requestLocation()
            manager.startUpdatingLocation()
        case .denied, .restricted:
            coordinateText = "Location Disabled"
            labelText = "ENABLE IN SETTINGS"
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        coordinateText = formatDMS(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude)
        labelText = "LIVE GPS"
        manager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        coordinateText = "GPS Unavailable"
        labelText = "RETRYING"
    }

    private func formatDMS(lat: Double, lon: Double) -> String {
        let latDir = lat >= 0 ? "N" : "S"
        let lonDir = lon >= 0 ? "E" : "W"
        let latAbs = abs(lat)
        let lonAbs = abs(lon)
        let latDeg = Int(latAbs)
        let latMin = Int((latAbs - Double(latDeg)) * 60)
        let lonDeg = Int(lonAbs)
        let lonMin = Int((lonAbs - Double(lonDeg)) * 60)
        return String(format: "%d°%02d'%@ · %d°%02d'%@", latDeg, latMin, latDir, lonDeg, lonMin, lonDir)
    }
}

// MARK: - 3D Botanical Plant Specimen (Enlarged Stage 1 Seed)

enum PlantSpecimenBuilder {
    static func build(stage: Int) -> Entity {
        let root = Entity()

        let pedestal = ModelEntity(
            mesh: .generateCylinder(height: 0.025, radius: 0.36),
            materials: [PhysicallyBasedMaterial.goldChannel()]
        )
        pedestal.position = [0, 0.0125, 0]
        root.addChild(pedestal)

        if stage >= 2 {
            let soil = ModelEntity(
                mesh: .generateCylinder(height: 0.045, radius: 0.31),
                materials: [SimpleMaterial(color: UIColor(red: 0.22, green: 0.14, blue: 0.09, alpha: 1), roughness: 0.96, isMetallic: false)]
            )
            soil.position = [0, 0.042, 0]
            root.addChild(soil)
        }

        if stage == 1 {
            // Enlarged Stage 1 Seed for stronger center-stage presence
            let seed = ModelEntity(
                mesh: .generateSphere(radius: 0.125),
                materials: [PhysicallyBasedMaterial.goldChannel()]
            )
            seed.scale = [1.45, 0.85, 1.05]
            seed.position = [0, 0.13, 0]
            root.addChild(seed)
            return root
        }

        let trunkHeight: Float = [2: 0.18, 3: 0.32, 4: 0.48, 5: 0.64][stage] ?? 0.24
        let trunkRadius: Float = [2: 0.018, 3: 0.028, 4: 0.040, 5: 0.054][stage] ?? 0.025

        let trunk = ModelEntity(
            mesh: .generateCylinder(height: trunkHeight, radius: trunkRadius),
            materials: [SimpleMaterial(color: UIColor(red: 0.34, green: 0.23, blue: 0.14, alpha: 1), roughness: 0.84, isMetallic: false)]
        )
        trunk.position = [0, 0.05 + trunkHeight * 0.5, 0]
        root.addChild(trunk)

        let leafMat = SimpleMaterial(color: UIColor(red: 0.16, green: 0.62, blue: 0.40, alpha: 1), roughness: 0.52, isMetallic: false)
        let sproutMat = SimpleMaterial(color: UIColor(red: 0.34, green: 0.78, blue: 0.49, alpha: 1), roughness: 0.46, isMetallic: false)
        let goldMat = PhysicallyBasedMaterial.goldChannel()

        let branchCount = stage == 2 ? 2 : (stage == 3 ? 4 : (stage == 4 ? 6 : 8))
        for i in 0..<branchCount {
            let angle = Float(i) / Float(branchCount) * Float.pi * 2.0
            let spread: Float = [2: 0.11, 3: 0.18, 4: 0.25, 5: 0.34][stage] ?? 0.16
            let yBase: Float = 0.05 + trunkHeight * (0.58 + 0.38 * Float(i % 3) / 2.0)

            let branch = Entity()
            branch.position = [0, yBase, 0]
            branch.orientation = simd_quatf(angle: angle, axis: [0, 1, 0])

            let limb = ModelEntity(
                mesh: .generateCylinder(height: spread, radius: trunkRadius * 0.42),
                materials: [SimpleMaterial(color: UIColor(red: 0.30, green: 0.21, blue: 0.13, alpha: 1), roughness: 0.82, isMetallic: false)]
            )
            limb.position = [spread * 0.42, spread * 0.22, 0]
            limb.orientation = simd_quatf(angle: -Float.pi * 0.36, axis: [0, 0, 1])
            branch.addChild(limb)

            let frond = ModelEntity(
                mesh: .generateSphere(radius: stage >= 4 ? 0.11 : 0.075),
                materials: [stage == 2 ? sproutMat : leafMat]
            )
            frond.scale = [1.45, 0.38, 0.82]
            frond.position = [spread * 0.86, spread * 0.45, 0]
            branch.addChild(frond)

            if stage >= 5 && i % 2 == 0 {
                let blossom = ModelEntity(mesh: .generateSphere(radius: 0.028), materials: [goldMat])
                blossom.position = [spread * 0.95, spread * 0.56, 0]
                branch.addChild(blossom)
            }

            root.addChild(branch)
        }

        let apex = ModelEntity(
            mesh: .generateSphere(radius: stage >= 4 ? 0.13 : 0.085),
            materials: [leafMat]
        )
        apex.scale = [1.1, 0.95, 1.1]
        apex.position = [0, 0.08 + trunkHeight + 0.06, 0]
        root.addChild(apex)

        return root
    }
}

private extension PhysicallyBasedMaterial {
    static func goldChannel() -> PhysicallyBasedMaterial {
        var mat = PhysicallyBasedMaterial()
        mat.baseColor = .init(tint: UIColor(red: 0.94, green: 0.76, blue: 0.38, alpha: 1))
        mat.metallic = .init(floatLiteral: 0.96)
        mat.roughness = .init(floatLiteral: 0.18)
        mat.emissiveColor = .init(color: UIColor(red: 0.22, green: 0.15, blue: 0.05, alpha: 1))
        return mat
    }
}

// MARK: - Grove Specimen Scene

final class StageSpecimenScene {
    let anchor = AnchorEntity()
    let holder = Entity()
    private(set) var stage = 0
    private var configured = false
    var userYaw: Float = 0
    var userPitch: Float = 0
    var isDragging: Bool = false

    func configure(stage: Int) {
        guard !configured else { return }
        configured = true
        anchor.position = [0, -0.88, -1.02]
        anchor.scale = [2.15, 2.15, 2.15]

        let key = DirectionalLight()
        key.light.intensity = 5400
        key.light.color = UIColor(red: 1.0, green: 0.91, blue: 0.72, alpha: 1.0)
        key.look(at: [0, 0.35, 0], from: [2.0, 3.0, 2.4], relativeTo: anchor)
        anchor.addChild(key)

        let rim = DirectionalLight()
        rim.light.intensity = 2500
        rim.light.color = UIColor(red: 0.65, green: 0.94, blue: 0.80, alpha: 1.0)
        rim.look(at: [0, 0.3, 0], from: [-2.0, 1.6, -1.8], relativeTo: anchor)
        anchor.addChild(rim)

        anchor.addChild(holder)
        apply(stage: stage)
    }

    func apply(stage: Int) {
        self.stage = stage
        for child in Array(holder.children) { child.removeFromParent() }
        holder.addChild(PlantSpecimenBuilder.build(stage: stage))
    }

    func applyOrientation() {
        let yawQ = simd_quatf(angle: userYaw, axis: [0, 1, 0])
        let pitchQ = simd_quatf(angle: userPitch, axis: [1, 0, 0])
        holder.orientation = yawQ * pitchQ
    }

    func sway() async {
        while !Task.isCancelled {
            if !isDragging {
                userYaw += 0.008
            }
            applyOrientation()
            try? await Task.sleep(nanoseconds: 33_000_000)
        }
    }
}

struct StageSpecimen3DView: View {
    let stage: Int
    @State private var scene = StageSpecimenScene()
    @State private var dragStartYaw: Float = 0
    @State private var dragStartPitch: Float = 0

    var body: some View {
        RealityView { content in
            content.add(scene.anchor)
            scene.configure(stage: stage)
        } update: { _ in
            if scene.stage != stage {
                scene.apply(stage: stage)
            }
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 2)
                .onChanged { value in
                    if !scene.isDragging {
                        scene.isDragging = true
                        dragStartYaw = scene.userYaw
                        dragStartPitch = scene.userPitch
                    }
                    scene.userYaw = dragStartYaw + Float(value.translation.width) * 0.012
                    let nextPitch = dragStartPitch + Float(value.translation.height) * 0.006
                    scene.userPitch = max(-0.45, min(0.65, nextPitch))
                    scene.applyOrientation()
                }
                .onEnded { _ in
                    scene.isDragging = false
                }
        )
        .task { await scene.sway() }
    }
}

// MARK: - Smooth Flowing Gold Channel Intro

final class CinematicIntroScene {
    let backdropAnchor = AnchorEntity()
    let anchor = AnchorEntity()
    let lightRig = AnchorEntity()

    let titleRig = Entity()
    let emblemRig = Entity()

    private struct AnimatedSegment {
        let holder: Entity
        let startT: Float
        let endT: Float
    }

    private struct StrokeTip {
        let core: ModelEntity
        let halo: ModelEntity
        let points: [SIMD3<Float>]
        let startT: Float
        let endT: Float
    }

    private var segments: [AnimatedSegment] = []
    private var tips: [StrokeTip] = []
    private var floatingLines: [(entity: ModelEntity, base: SIMD3<Float>, phase: Float)] = []
    private var bokehOrbs: [ModelEntity] = []

    private let keyLight = DirectionalLight()
    private let rimLight = DirectionalLight()
    private let glintLight = PointLight()
    private(set) var configured = false

    private struct ShotCamera {
        let t0: Float; let t1: Float
        let fx0: Float; let fx1: Float
        let fy0: Float; let fy1: Float
        let wv0: Float; let wv1: Float
        let z0: Float; let z1: Float
    }

    private let shots: [ShotCamera] = [
        ShotCamera(t0: 0.0, t1: 2.0, fx0: 0, fx1: 0, fy0: 0.14, fy1: 0.14, wv0: 1.80, wv1: 1.56, z0: -3.25, z1: -3.00),
        ShotCamera(t0: 2.0, t1: 4.8, fx0: -0.26, fx1: 0.12, fy0: 0.16, fy1: 0.16, wv0: 0.96, wv1: 0.84, z0: -2.30, z1: -2.18),
        ShotCamera(t0: 4.8, t1: 7.2, fx0: 0.20, fx1: -0.14, fy0: -0.18, fy1: -0.18, wv0: 0.92, wv1: 1.04, z0: -2.20, z1: -2.36),
        ShotCamera(t0: 7.2, t1: 10.0, fx0: 0, fx1: 0, fy0: 0.22, fy1: 0.22, wv0: 1.55, wv1: 1.72, z0: -2.95, z1: -3.28)
    ]

    func configure() {
        guard !configured else { return }
        configured = true

        anchor.addChild(titleRig)
        anchor.addChild(emblemRig)

        keyLight.light.intensity = 7800
        keyLight.light.color = UIColor(red: 1.0, green: 0.87, blue: 0.64, alpha: 1.0)
        keyLight.look(at: [0, 0.2, 0], from: [1.8, 2.5, 2.2], relativeTo: lightRig)
        lightRig.addChild(keyLight)

        rimLight.light.intensity = 3400
        rimLight.light.color = UIColor(red: 0.80, green: 0.72, blue: 0.48, alpha: 1.0)
        rimLight.look(at: [0, 0.2, 0], from: [-2.4, 1.1, -1.7], relativeTo: lightRig)
        lightRig.addChild(rimLight)

        glintLight.light.intensity = 0
        glintLight.light.color = UIColor(red: 1.0, green: 0.93, blue: 0.74, alpha: 1.0)
        anchor.addChild(glintLight)

        buildAmbientBackdrop()
        buildWordChannels()
        buildSteadyEmblemChannel()
        tick(time: 0)
    }

    private func buildAmbientBackdrop() {
        let mat = PhysicallyBasedMaterial.goldChannel()
        for i in 0..<28 {
            let fi = Float(i)
            let p0 = SIMD3<Float>(sin(fi * 1.9) * 2.3, cos(fi * 1.5) * 2.0, -2.5 - Float(i % 4) * 0.55)
            let p1 = p0 + SIMD3<Float>(0.34, 0.16, 0)
            let entity = makeTubeSegment(from: p0, to: p1, radius: 0.0022, material: mat)
            backdropAnchor.addChild(entity)
            floatingLines.append((entity, p0, fi * 0.7))
        }

        let bokehMat = UnlitMaterial(color: UIColor(red: 1.0, green: 0.78, blue: 0.42, alpha: 0.22))
        for i in 0..<12 {
            let fi = Float(i)
            let orb = ModelEntity(mesh: .generateSphere(radius: i % 3 == 0 ? 0.18 : 0.10), materials: [bokehMat])
            orb.position = [sin(fi * 2.1) * 2.4, cos(fi * 1.4) * 2.4, -3.2 - Float(i % 3) * 0.5]
            backdropAnchor.addChild(orb)
            bokehOrbs.append(orb)
        }
    }

    private func buildWordChannels() {
        let mat = PhysicallyBasedMaterial.goldChannel()
        let rows: [(String, Float, Float, Float)] = [
            ("SAHRA", 0.16, 1.30, 2.55),
            ("SEED", -0.22, 3.85, 2.15)
        ]
        let capH: Float = 0.39
        let gap: Float = 0.16

        for (word, yRow, s0, dur) in rows {
            let chars = Array(word)
            let strokesPerChar = chars.map { strokes(for: $0) }
            let widths = strokesPerChar.map { st -> Float in
                var minX = Float.greatestFiniteMagnitude
                var maxX = -Float.greatestFiniteMagnitude
                for s in st { for p in s { minX = min(minX, p.x); maxX = max(maxX, p.x) } }
                return max(0.28, (maxX - minX) * capH)
            }
            let totalW = widths.reduce(0, +) + gap * Float(max(chars.count - 1, 0))
            var cursor = -totalW * 0.5
            let totalStrokes = max(1, strokesPerChar.reduce(0) { $0 + $1.count })
            var index = 0

            for (cIdx, stList) in strokesPerChar.enumerated() {
                let w = widths[cIdx]
                for stroke in stList {
                    let u0 = Float(index) / Float(totalStrokes)
                    let tStart = s0 + u0 * dur * 0.80
                    let tEnd = tStart + (dur / Float(totalStrokes)) * 1.85
                    let pts3 = stroke.map { SIMD3<Float>(cursor + ($0.x + 0.25) * capH, yRow + $0.y * capH, 0.05) }
                    addAnimatedPath(pts3, startT: tStart, endT: tEnd, radius: 0.0056, mat: mat, parent: titleRig, showTip: true)
                    index += 1
                }
                cursor += w + gap
            }
        }
    }

    private func buildSteadyEmblemChannel() {
        let mat = PhysicallyBasedMaterial.goldChannel()
        emblemRig.position = [0, 0.68, 0.05]

        let outer = (0...56).map { i -> SIMD3<Float> in
            let a = Float(i) / 56.0 * Float.pi * 2.0
            return [cos(a) * 0.175, sin(a) * 0.175, 0]
        }
        addAnimatedPath(outer, startT: 6.10, endT: 7.40, radius: 0.0050, mat: mat, parent: emblemRig, showTip: true)

        let leafCurve = cubicCurve2D(SIMD2(0, -0.095), SIMD2(-0.088, 0.01), SIMD2(-0.04, 0.11), SIMD2(0, 0.125), steps: 16)
            + cubicCurve2D(SIMD2(0, 0.125), SIMD2(0.04, 0.11), SIMD2(0.088, 0.01), SIMD2(0, -0.095), steps: 16)
        addAnimatedPath(leafCurve.map { SIMD3($0.x, $0.y, 0.01) }, startT: 7.15, endT: 8.25, radius: 0.0044, mat: mat, parent: emblemRig, showTip: true)

        let vein = ModelEntity(mesh: .generateCylinder(height: 0.17, radius: 0.0032), materials: [mat])
        vein.position = [0, 0.01, 0.012]
        emblemRig.addChild(vein)
    }

    private func addAnimatedPath(
        _ points: [SIMD3<Float>],
        startT: Float,
        endT: Float,
        radius: Float,
        mat: PhysicallyBasedMaterial,
        parent: Entity,
        showTip: Bool
    ) {
        guard points.count >= 2 else { return }

        var cum: [Float] = [0]
        for i in 1..<points.count {
            cum.append(cum[i - 1] + simd_distance(points[i - 1], points[i]))
        }
        let total = max(cum.last ?? 0.0001, 0.0001)

        for i in 0..<(points.count - 1) {
            let p0 = points[i]
            let p1 = points[i + 1]
            let d = p1 - p0
            let len = simd_length(d)
            guard len > 0.0005 else { continue }

            let segStart = startT + (cum[i] / total) * (endT - startT)
            let segEnd = startT + (cum[i + 1] / total) * (endT - startT)

            let holder = Entity()
            holder.position = p0
            holder.orientation = simd_quatf(from: [0, 1, 0], to: simd_normalize(d))
            holder.scale = [1, 0.001, 1]

            let cyl = ModelEntity(mesh: .generateCylinder(height: len, radius: radius), materials: [mat])
            cyl.position = [0, len * 0.5, 0]
            holder.addChild(cyl)

            parent.addChild(holder)
            segments.append(AnimatedSegment(holder: holder, startT: segStart, endT: segEnd))
        }

        if showTip {
            let core = ModelEntity(
                mesh: .generateSphere(radius: 0.009),
                materials: [UnlitMaterial(color: UIColor(red: 1.0, green: 0.94, blue: 0.72, alpha: 1.0))]
            )
            let halo = ModelEntity(
                mesh: .generateSphere(radius: 0.020),
                materials: [UnlitMaterial(color: UIColor(red: 1.0, green: 0.84, blue: 0.44, alpha: 0.28))]
            )
            core.isEnabled = false
            halo.isEnabled = false
            parent.addChild(core)
            parent.addChild(halo)
            tips.append(StrokeTip(core: core, halo: halo, points: points, startT: startT, endT: endT))
        }
    }

    private func makeTubeSegment(from p0: SIMD3<Float>, to p1: SIMD3<Float>, radius: Float, material: PhysicallyBasedMaterial) -> ModelEntity {
        let d = p1 - p0
        let len = max(0.001, simd_length(d))
        let entity = ModelEntity(mesh: .generateCylinder(height: len, radius: radius), materials: [material])
        entity.position = (p0 + p1) * 0.5
        entity.orientation = simd_quatf(from: [0, 1, 0], to: simd_normalize(d))
        return entity
    }

    private func strokes(for ch: Character) -> [[SIMD2<Float>]] {
        switch ch {
        case "S":
            return [
                cubicCurve2D(SIMD2(0.22, 0.30), SIMD2(0.18, 0.50), SIMD2(-0.22, 0.50), SIMD2(-0.20, 0.22), steps: 14)
                    + cubicCurve2D(SIMD2(-0.20, 0.22), SIMD2(-0.18, 0.04), SIMD2(0.22, -0.02), SIMD2(0.20, -0.24), steps: 14)
                    + cubicCurve2D(SIMD2(0.20, -0.24), SIMD2(0.18, -0.48), SIMD2(-0.18, -0.50), SIMD2(-0.22, -0.32), steps: 14)
            ]
        case "A":
            return [
                linear2D(SIMD2(-0.26, -0.46), SIMD2(0, 0.46), steps: 12),
                linear2D(SIMD2(0, 0.46), SIMD2(0.26, -0.46), steps: 12),
                linear2D(SIMD2(-0.15, -0.14), SIMD2(0.15, -0.14), steps: 6)
            ]
        case "H":
            return [
                linear2D(SIMD2(-0.22, 0.46), SIMD2(-0.22, -0.46), steps: 12),
                linear2D(SIMD2(0.22, 0.46), SIMD2(0.22, -0.46), steps: 12),
                linear2D(SIMD2(-0.22, 0), SIMD2(0.22, 0), steps: 6)
            ]
        case "R":
            return [
                linear2D(SIMD2(-0.22, 0.46), SIMD2(-0.22, -0.46), steps: 12),
                cubicCurve2D(SIMD2(-0.22, 0.46), SIMD2(0.24, 0.46), SIMD2(0.24, 0.02), SIMD2(-0.22, -0.04), steps: 12),
                linear2D(SIMD2(0.0, -0.04), SIMD2(0.26, -0.46), steps: 10)
            ]
        case "E":
            return [
                linear2D(SIMD2(-0.20, 0.46), SIMD2(-0.20, -0.46), steps: 12),
                linear2D(SIMD2(-0.20, 0.46), SIMD2(0.22, 0.46), steps: 6),
                linear2D(SIMD2(-0.20, 0), SIMD2(0.14, 0), steps: 6),
                linear2D(SIMD2(-0.20, -0.46), SIMD2(0.22, -0.46), steps: 6)
            ]
        case "D":
            return [
                linear2D(SIMD2(-0.22, 0.46), SIMD2(-0.22, -0.46), steps: 12),
                cubicCurve2D(SIMD2(-0.22, 0.46), SIMD2(0.28, 0.46), SIMD2(0.28, -0.46), SIMD2(-0.22, -0.46), steps: 14)
            ]
        default:
            return []
        }
    }

    func tick(time: Float) {
        for seg in segments {
            if time < seg.startT {
                seg.holder.scale = [1, 0.001, 1]
            } else if time >= seg.endT {
                seg.holder.scale = [1, 1, 1]
            } else {
                let p = smoothstep((time - seg.startT) / max(seg.endT - seg.startT, 0.001))
                seg.holder.scale = [1, max(0.001, p), 1]
            }
        }

        for tip in tips {
            if time < tip.startT || time > tip.endT + 0.03 {
                tip.core.isEnabled = false
                tip.halo.isEnabled = false
            } else {
                let u = max(0, min(1, (time - tip.startT) / max(tip.endT - tip.startT, 0.001)))
                let pos = pointAlong(tip.points, u)
                tip.core.isEnabled = true
                tip.halo.isEnabled = true
                tip.core.position = pos
                tip.halo.position = pos
            }
        }

        for fl in floatingLines {
            fl.entity.position.y = fl.base.y + sin(time * 0.55 + fl.phase) * 0.06
        }
        for (i, orb) in bokehOrbs.enumerated() {
            let s = 0.88 + 0.24 * abs(sin(time * 0.8 + Float(i)))
            orb.scale = [s, s, s]
        }

        let sweepU = (time * 0.25).truncatingRemainder(dividingBy: 1.0)
        glintLight.position = [lerpFloat(-1.1, 1.1, sweepU), 0.14, 0.65]
        glintLight.light.intensity = 4400 * sin(Float.pi * sweepU)

        let shot = shots.first { time >= $0.t0 && time <= $0.t1 } ?? shots[0]
        let u = smoothstep((time - shot.t0) / max(shot.t1 - shot.t0, 0.001))
        let fx = lerpFloat(shot.fx0, shot.fx1, u)
        let fy = lerpFloat(shot.fy0, shot.fy1, u)
        let wv = lerpFloat(shot.wv0, shot.wv1, u)
        let z = lerpFloat(shot.z0, shot.z1, u)
        let s = 0.536 * abs(z) / max(wv, 0.001)
        anchor.orientation = simd_quatf(angle: 0, axis: [0, 1, 0])
        anchor.position = SIMD3<Float>(0, 0, z) - SIMD3<Float>(fx, fy, 0) * s
    }

    private func pointAlong(_ pts: [SIMD3<Float>], _ p: Float) -> SIMD3<Float> {
        guard let first = pts.first else { return .zero }
        guard pts.count > 1 else { return first }
        var cum: [Float] = [0]
        for i in 1..<pts.count {
            cum.append(cum[i - 1] + simd_distance(pts[i - 1], pts[i]))
        }
        let total = max(cum.last ?? 0.0001, 0.0001)
        let target = max(0, min(1, p)) * total
        for i in 1..<pts.count {
            if cum[i] >= target {
                let segLen = cum[i] - cum[i - 1]
                let u = segLen > 0.00001 ? (target - cum[i - 1]) / segLen : 0
                return pts[i - 1] + (pts[i] - pts[i - 1]) * u
            }
        }
        return pts.last ?? first
    }
}

struct OasisIntroView: View {
    var onFinish: () -> Void
    @State private var scene = CinematicIntroScene()
    @State private var hasFinished = false
    @State private var fadeBlack: Double = 1.0
    @State private var fadingOut = false

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.028, blue: 0.032).ignoresSafeArea()

            RealityView { content in
                content.add(scene.backdropAnchor)
                content.add(scene.anchor)
                content.add(scene.lightRig)
                scene.configure()
            } update: { _ in }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack {
                HStack {
                    Spacer()
                    Button("Skip") { finish() }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(OasisPalette.warmSand)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.55), in: Capsule())
                        .overlay(Capsule().stroke(OasisPalette.strokeGold, lineWidth: 1))
                        .padding(.trailing, 18)
                        .padding(.top, 14)
                }
                Spacer()
            }

            Color.black.opacity(fadeBlack).ignoresSafeArea().allowsHitTesting(false)
        }
        .task { await runSequence() }
        .onAppear { withAnimation(.easeOut(duration: 0.8)) { fadeBlack = 0.0 } }
    }

    private func finish() {
        guard !hasFinished else { return }
        hasFinished = true
        onFinish()
    }

    private func runSequence() async {
        while !scene.configured && !Task.isCancelled { try? await Task.sleep(nanoseconds: 16_000_000) }
        let start = Date()
        while !hasFinished && !Task.isCancelled {
            let elapsed = Date().timeIntervalSince(start)
            scene.tick(time: Float(elapsed))
            if elapsed >= 9.35 && !fadingOut {
                fadingOut = true
                withAnimation(.easeIn(duration: 0.60)) { fadeBlack = 1.0 }
            }
            if elapsed >= 10.0 { finish(); break }
            try? await Task.sleep(nanoseconds: 16_000_000)
        }
    }
}

// MARK: - Speech Coordinator

final class SpeechCoordinator: NSObject, AVSpeechSynthesizerDelegate {
    var onStart: (() -> Void)?
    var onFinish: (() -> Void)?
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) { onStart?() }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) { onFinish?() }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) { onFinish?() }
}

// MARK: - Store

@Observable
final class SahraSeedStore {
    var currentUserID: UUID? = nil
    var registeredUsers: [UserProfile] = []
    var posts: [CommunityPost] = []
    var notifications: [AppNotification] = []
    var conversationsByPeerID: [UUID: [ChatMessage]] = [:]
    var assistantTurns: [AssistantTurn] = [
        AssistantTurn(id: UUID(), isUser: false, text: "Ask me how to unlock your next Grove stage, sort PET/HDPE plastics, or prepare a Whisper.", timestamp: Date())
    ]
    var readWatermarks: [String: Date] = [:]

    var showNotifications = false
    var showSettings = false
    var showTutorial = false
    var tutorialStepIndex = 0
    var activeTab: AppTab = .map
    var seedNotice: String? = nil
    var isSpeaking = false

    var stage: Int = 1
    var memorableRating: Int = 0
    var myItemsText: String = ""

    private let synthesizer = AVSpeechSynthesizer()
    private let speech = SpeechCoordinator()
    private let storageKey = "SahraSeed.LiveMesh.v15"

    private struct PersistedData: Codable {
        var currentUserID: UUID?
        var registeredUsers: [UserProfile]
        var posts: [CommunityPost]
        var notifications: [AppNotification]
        var conversationsByPeerID: [UUID: [ChatMessage]]
        var assistantTurns: [AssistantTurn]?
        var readWatermarks: [String: Date]
        var stage: Int
        var memorableRating: Int
        var myItemsText: String
    }

    let targetLanguages: [TargetLanguage] = [
        TargetLanguage(id: "ar", name: "Arabic",    code: "ar-SA", localeIdentifier: "ar",    nativeName: "العربية", samplePhrase: "مرحباً بك، كيف حالك؟"),
        TargetLanguage(id: "hi", name: "Hindi",     code: "hi-IN", localeIdentifier: "hi",    nativeName: "हिन्दी",   samplePhrase: "आपका स्वागत है, आप कैसे हैं?"),
        TargetLanguage(id: "ur", name: "Urdu",      code: "ur-PK", localeIdentifier: "ur",    nativeName: "اردو",     samplePhrase: "خوش آمدید، آپ کیسے ہیں؟"),
        TargetLanguage(id: "ml", name: "Malayalam", code: "ml-IN", localeIdentifier: "ml",    nativeName: "മലയാളം", samplePhrase: "സ്വാഗതം, സുഖമാണോ?"),
        TargetLanguage(id: "ja", name: "Japanese",  code: "ja-JP", localeIdentifier: "ja",    nativeName: "日本語",   samplePhrase: "ようこそ、お元気ですか？"),
        TargetLanguage(id: "zh", name: "Chinese",   code: "zh-CN", localeIdentifier: "zh-CN", nativeName: "中文",     samplePhrase: "欢迎，你好吗？"),
        TargetLanguage(id: "ko", name: "Korean",    code: "ko-KR", localeIdentifier: "ko",    nativeName: "한국어",   samplePhrase: "환영합니다, 잘 지내시나요?")
    ]

    init() {
        loadState()
        NotificationManager.shared.requestAuthorization()
        speech.onStart = { [weak self] in DispatchQueue.main.async { self?.isSpeaking = true } }
        speech.onFinish = { [weak self] in DispatchQueue.main.async { self?.isSpeaking = false } }
        synthesizer.delegate = speech

        for i in registeredUsers.indices { registeredUsers[i].isOnline = false }
        if let id = currentUserID, let idx = registeredUsers.firstIndex(where: { $0.id == id }) {
            registeredUsers[idx].isOnline = true
            stage = registeredUsers[idx].stage
            myItemsText = registeredUsers[idx].itemsShared.joined(separator: ", ")
        }
    }

    var currentUser: UserProfile? {
        guard let id = currentUserID else { return nil }
        return registeredUsers.first(where: { $0.id == id })
    }

    var otherUsers: [UserProfile] { registeredUsers.filter { $0.id != currentUserID } }
    var unreadCount: Int { notifications.filter { !$0.isRead }.count }

    func signUp(name: String, email: String, password: String, role: UserRole, area: String, bio: String, items: String) -> String? {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return "Please enter your display name." }
        guard cleanEmail.contains("@"), cleanEmail.contains(".") else { return "Enter a valid email address." }
        guard password.count >= 4 else { return "Password must be at least 4 characters." }
        if registeredUsers.contains(where: { $0.email.lowercased() == cleanEmail }) {
            return "An account with this email already exists. Switch to Sign In."
        }

        let parsed = parseItems(items)
        for i in registeredUsers.indices { registeredUsers[i].isOnline = false }

        let user = UserProfile(
            id: UUID(), appleUserID: nil, passwordHash: password, name: cleanName, email: cleanEmail,
            isEmailVerified: true, role: role,
            area: area.trimmingCharacters(in: .whitespaces).isEmpty ? "Liwa Oasis" : area.trimmingCharacters(in: .whitespaces),
            bio: bio.trimmingCharacters(in: .whitespaces).isEmpty ? "Community member." : bio.trimmingCharacters(in: .whitespaces),
            isOnline: true, itemsShared: parsed, stage: 1, seeds: 20, stageNotes: [:]
        )
        registeredUsers.append(user)
        currentUserID = user.id
        stage = 1
        myItemsText = parsed.joined(separator: ", ")
        pushNotification(title: "Account Created", body: "Welcome \(user.name). You started with 20 Seeds.")
        startTutorial()
        persist()
        return nil
    }

    func signIn(email: String, password: String) -> String? {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let idx = registeredUsers.firstIndex(where: { $0.email.lowercased() == cleanEmail }) else {
            return "No account found for that email. Please create an account first."
        }
        if let savedPass = registeredUsers[idx].passwordHash, !savedPass.isEmpty, savedPass != password {
            return "Incorrect password for this account."
        }
        for i in registeredUsers.indices { registeredUsers[i].isOnline = false }
        registeredUsers[idx].isOnline = true
        stage = registeredUsers[idx].stage
        myItemsText = registeredUsers[idx].itemsShared.joined(separator: ", ")
        currentUserID = registeredUsers[idx].id
        activeTab = .map
        persist()
        return nil
    }

    func completeAppleSignIn(userID: String, fullName: String?, email: String?, role: UserRole) {
        let resolvedEmail = (email?.isEmpty == false ? email! : "apple-\(userID.prefix(6))@sahraseed.app").lowercased()
        for i in registeredUsers.indices { registeredUsers[i].isOnline = false }

        if let idx = registeredUsers.firstIndex(where: { $0.appleUserID == userID || $0.email.lowercased() == resolvedEmail }) {
            registeredUsers[idx].appleUserID = userID
            if let incomingName = fullName, !incomingName.trimmingCharacters(in: .whitespaces).isEmpty {
                registeredUsers[idx].name = incomingName
            }
            if let incomingEmail = email, !incomingEmail.isEmpty {
                registeredUsers[idx].email = incomingEmail.lowercased()
            }
            registeredUsers[idx].isOnline = true
            stage = registeredUsers[idx].stage
            myItemsText = registeredUsers[idx].itemsShared.joined(separator: ", ")
            currentUserID = registeredUsers[idx].id
        } else {
            let cleanName = fullName?.trimmingCharacters(in: .whitespaces)
            let displayName = (cleanName?.isEmpty == false) ? cleanName! : "Apple Member"
            let user = UserProfile(
                id: UUID(), appleUserID: userID, passwordHash: nil, name: displayName, email: resolvedEmail,
                isEmailVerified: true, role: role, area: "Liwa Oasis", bio: "Signed in with Apple.",
                isOnline: true, itemsShared: [], stage: 1, seeds: 20, stageNotes: [:]
            )
            stage = 1; myItemsText = ""
            registeredUsers.append(user)
            currentUserID = user.id
            pushNotification(title: "Welcome \(displayName)", body: "You started with 20 Seeds.")
            startTutorial()
        }
        persist()
    }

    var visibleTabs: [AppTab] {
        if currentUser?.role == .member {
            return AppTab.allCases
        }
        return AppTab.allCases.filter { $0 != .crafts }
    }

    func updateProfile(name: String, role: UserRole, area: String, bio: String, items: String) {
        guard let id = currentUserID, let idx = registeredUsers.firstIndex(where: { $0.id == id }) else { return }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty { registeredUsers[idx].name = trimmedName }
        registeredUsers[idx].role = role
        registeredUsers[idx].area = area.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Liwa Oasis" : area.trimmingCharacters(in: .whitespacesAndNewlines)
        registeredUsers[idx].bio = bio.trimmingCharacters(in: .whitespacesAndNewlines)
        myItemsText = items
        registeredUsers[idx].itemsShared = parseItems(items)
        if role == .visitor && activeTab == .crafts {
            activeTab = .map
        }
        pushNotification(title: "Settings Saved", body: "Updated profile for \(registeredUsers[idx].name).")
        persist()
    }

    func signOut() {
        stopSpeaking()
        if let id = currentUserID, let idx = registeredUsers.firstIndex(where: { $0.id == id }) {
            registeredUsers[idx].isOnline = false
        }
        currentUserID = nil; showNotifications = false; showSettings = false; showTutorial = false
        persist()
    }

    func startTutorial() {
        tutorialStepIndex = 0
        activeTab = visibleTabs[0]
        showTutorial = true
    }

    func advanceTutorial() {
        let all = visibleTabs
        if tutorialStepIndex + 1 < all.count {
            tutorialStepIndex += 1
            activeTab = all[tutorialStepIndex]
        } else {
            showTutorial = false
            activeTab = .map
        }
    }

    func previousTutorialStep() {
        let all = visibleTabs
        if tutorialStepIndex > 0 {
            tutorialStepIndex -= 1
            activeTab = all[tutorialStepIndex]
        }
    }

    func awardSeeds(_ amount: Int, reason: String) {
        guard let id = currentUserID, let idx = registeredUsers.firstIndex(where: { $0.id == id }) else { return }
        registeredUsers[idx].seeds += amount
        pushNotification(title: "+\(amount) Seeds", body: reason)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { seedNotice = "+\(amount) Seeds" }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            withAnimation(.easeOut(duration: 0.30)) { self?.seedNotice = nil }
        }
        persist()
    }

    func pushNotification(title: String, body: String) {
        notifications.insert(AppNotification(id: UUID(), title: title, body: body, timestamp: Date(), isRead: false), at: 0)
        NotificationManager.shared.sendLocalNotification(title: title, body: body)
        persist()
    }

    func markAllRead() {
        for i in notifications.indices { notifications[i].isRead = true }
        persist()
    }

    func askAssistant(_ prompt: String) {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        assistantTurns.append(AssistantTurn(id: UUID(), isUser: true, text: trimmed, timestamp: Date()))
        let answer = AIValidator.reply(for: trimmed, stage: stage, seeds: currentUser?.seeds ?? 0, items: satchelItems())
        assistantTurns.append(AssistantTurn(id: UUID(), isUser: false, text: answer, timestamp: Date()))
        persist()
    }

    func completeCraft(_ craft: CraftBlueprint, materials: String) {
        guard let me = currentUser else { return }
        let content = "Made a \"\(craft.title)\" using \(materials) in the AI Craft Studio!"
        posts.insert(CommunityPost(id: UUID(), authorID: me.id, authorName: me.name, authorRole: me.role, tag: "Craft", content: content, timestamp: Date(), likedByIDs: [], comments: []), at: 0)
        awardSeeds(15, reason: "Completed craft: \(craft.title).")
        persist()
    }

    func createPost(content: String, tag: String) -> String? {
        guard let me = currentUser else { return nil }
        let check = AIValidator.validatePost(content, tag: tag)
        guard check.ok else { return check.reason }
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        posts.insert(CommunityPost(id: UUID(), authorID: me.id, authorName: me.name, authorRole: me.role, tag: tag, content: trimmed, timestamp: Date(), likedByIDs: [], comments: []), at: 0)
        awardSeeds(10, reason: "Published a \(tag) post.")
        persist()
        return nil
    }

    func toggleLike(on postID: UUID) {
        guard let me = currentUser, let idx = posts.firstIndex(where: { $0.id == postID }) else { return }
        if let existing = posts[idx].likedByIDs.firstIndex(of: me.id) {
            posts[idx].likedByIDs.remove(at: existing)
        } else {
            posts[idx].likedByIDs.append(me.id)
            awardSeeds(2, reason: "Liked a post.")
        }
        persist()
    }

    func addComment(to postID: UUID, text: String) -> String? {
        guard let me = currentUser, let idx = posts.firstIndex(where: { $0.id == postID }) else { return nil }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 3 else { return "Enter a short reply (3+ characters)." }
        posts[idx].comments.append(PostComment(id: UUID(), authorID: me.id, authorName: me.name, text: trimmed, timestamp: Date()))
        awardSeeds(5, reason: "Commented on a post.")
        persist()
        return nil
    }

    private func syncUser() {
        guard let id = currentUserID, let idx = registeredUsers.firstIndex(where: { $0.id == id }) else { return }
        registeredUsers[idx].stage = stage
        registeredUsers[idx].itemsShared = parseItems(myItemsText)
    }

    private func parseItems(_ raw: String) -> [String] {
        raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    func satchelItems() -> [String] { parseItems(myItemsText) }

    func addSatchelItems(_ raw: String) -> String? {
        let parts = parseItems(raw)
        guard !parts.isEmpty else { return "Enter an item name first." }
        for part in parts {
            let v = AIValidator.validateSatchelItem(part)
            if !v.ok { return v.reason }
        }
        var current = satchelItems()
        for item in parts where !current.contains(item) { current.append(item) }
        myItemsText = current.joined(separator: ", ")
        syncUser(); persist()
        return nil
    }

    func removeSatchelItem(_ item: String) {
        var current = satchelItems()
        current.removeAll { $0 == item }
        myItemsText = current.joined(separator: ", ")
        syncUser(); persist()
    }

    private func watermarkKey(_ me: UUID, _ peer: UUID) -> String { "\(me.uuidString)|\(peer.uuidString)" }
    func messages(for peerID: UUID) -> [ChatMessage] { conversationsByPeerID[peerID] ?? [] }
    func lastMessage(for peerID: UUID) -> ChatMessage? { conversationsByPeerID[peerID]?.last }

    func unreadCount(for peerID: UUID) -> Int {
        guard let me = currentUserID else { return 0 }
        let wm = readWatermarks[watermarkKey(me, peerID)] ?? .distantPast
        return (conversationsByPeerID[peerID] ?? []).filter { !$0.isMe && $0.timestamp > wm }.count
    }

    var totalUnreadWhispers: Int {
        guard currentUserID != nil else { return 0 }
        return otherUsers.reduce(0) { $0 + unreadCount(for: $1.id) }
    }

    func markRead(peerID: UUID) {
        guard let me = currentUserID else { return }
        readWatermarks[watermarkKey(me, peerID)] = Date()
        persist()
    }

    func sendMessage(to peer: UserProfile, text: String, attachMyItems: Bool) {
        guard let me = currentUser else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let attached = (attachMyItems && !myItemsText.trimmingCharacters(in: .whitespaces).isEmpty) ? myItemsText.trimmingCharacters(in: .whitespaces) : nil
        let msg = ChatMessage(id: UUID(), senderID: me.id, senderName: me.name, isMe: true, text: trimmed, timestamp: Date(), attachedItem: attached)
        var out = conversationsByPeerID[peer.id] ?? []; out.append(msg); conversationsByPeerID[peer.id] = out
        var inbox = conversationsByPeerID[me.id] ?? []
        inbox.append(ChatMessage(id: msg.id, senderID: me.id, senderName: me.name, isMe: false, text: trimmed, timestamp: msg.timestamp, attachedItem: attached))
        conversationsByPeerID[me.id] = inbox
        readWatermarks[watermarkKey(me.id, peer.id)] = Date()
        pushNotification(title: "Whisper to \(peer.name)", body: trimmed)
        persist()
    }

    func unlockStage(input: String) -> (Bool, String) {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        let lower = trimmed.lowercased()
        switch stage {
        case 1:
            let plastics = ["pet", "hdpe", "ldpe", "pp", "pvc", "ps", "bottle", "bag", "wrapper", "cap", "plastic", "cup", "straw", "container"]
            guard plastics.contains(where: { lower.contains($0) }) else {
                return (false, "AI check: list a valid polymer or item (PET, HDPE, bottle, bag) to unlock soil.")
            }
            storeStageNote(1, trimmed); stage = 2; syncUser()
            awardSeeds(15, reason: "Unlocked Stage 2: Sprout.")
            return (true, "Unlocked Stage 2 (+15 Seeds).")
        case 2:
            guard trimmed.count >= 8, trimmed.split(separator: " ").count >= 2 else {
                return (false, "Describe the Liwa cultural identities and hidden gems you experienced.")
            }
            storeStageNote(2, trimmed); stage = 3; syncUser()
            awardSeeds(15, reason: "Unlocked Stage 3: Plant.")
            return (true, "Unlocked Stage 3 (+15 Seeds).")
        case 3:
            let blocked = ["@", "phone", "number", "whatsapp", "+971", "05"]
            if blocked.contains(where: { lower.contains($0) }) { return (false, "Keep personal contact info out of this log.") }
            guard trimmed.count >= 8 else { return (false, "AI check: summarize what you coordinated with the community.") }
            storeStageNote(3, trimmed); stage = 4; syncUser()
            awardSeeds(20, reason: "Unlocked Stage 4: Young Tree.")
            return (true, "Unlocked Stage 4 (+20 Seeds).")
        case 4:
            let floraHints = ["leaf", "leaves", "flower", "bloom", "bark", "root", "ghaf", "palm", "shade", "vein", "branch", "plant"]
            guard trimmed.count >= 8, floraHints.contains(where: { lower.contains($0) }) else {
                return (false, "AI check: mention botanical traits like leaves, reticulation, bark, roots, or blossoms.")
            }
            storeStageNote(4, trimmed); stage = 5; syncUser()
            awardSeeds(25, reason: "Unlocked Stage 5: Complete Tree.")
            return (true, "Unlocked Stage 5 (+25 Seeds).")
        default:
            return (true, "All 5 stages complete.")
        }
    }

    func saveReflection(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        storeStageNote(5, trimmed)
        pushNotification(title: "Reflection Saved", body: "Your Liwa stewardship reflection has been recorded.")
        persist()
    }

    private func storeStageNote(_ stageIndex: Int, _ note: String) {
        guard let id = currentUserID, let idx = registeredUsers.firstIndex(where: { $0.id == id }) else { return }
        registeredUsers[idx].stageNotes[stageIndex] = note
    }

    func stageNote(for stageIndex: Int) -> String? { currentUser?.stageNotes[stageIndex] }

    func setRating(_ value: Int) { memorableRating = min(max(value, 0), 5); persist() }

    func speak(_ text: String, langCode: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: langCode) ?? AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.45
        utterance.volume = 1.0
        synthesizer.stopSpeaking(at: .immediate)
        synthesizer.speak(utterance)
    }

    func fallbackTranslation(englishText: String, target: TargetLanguage) -> String {
        let lower = englishText.lowercased()
        switch target.id {
        case "ar":
            if lower.contains("hello") || lower.contains("welcome") { return "مرحباً بك، كيف يمكنني مساعدتك؟" }
            if lower.contains("thank") { return "شكراً جزيلاً لك على مساعدتك." }
            return "ترجمة: \(englishText)"
        case "hi": return "अनुवाद: \(englishText)"
        case "ur": return "ترجمہ: \(englishText)"
        case "ml": return "വിവർത്തനം: \(englishText)"
        case "ja": return "翻訳: \(englishText)"
        case "zh": return "翻译：\(englishText)"
        case "ko": return "번역: \(englishText)"
        default: return englishText
        }
    }

    func stopSpeaking() { synthesizer.stopSpeaking(at: .immediate); isSpeaking = false }

    private func persist() {
        let p = PersistedData(
            currentUserID: currentUserID, registeredUsers: registeredUsers, posts: posts,
            notifications: notifications, conversationsByPeerID: conversationsByPeerID,
            assistantTurns: assistantTurns, readWatermarks: readWatermarks,
            stage: stage, memorableRating: memorableRating, myItemsText: myItemsText
        )
        if let encoded = try? JSONEncoder().encode(p) { UserDefaults.standard.set(encoded, forKey: storageKey) }
    }

    private func loadState() {
        guard let raw = UserDefaults.standard.data(forKey: storageKey),
              let p = try? JSONDecoder().decode(PersistedData.self, from: raw) else { return }
        currentUserID = p.currentUserID; registeredUsers = p.registeredUsers; posts = p.posts
        notifications = p.notifications; conversationsByPeerID = p.conversationsByPeerID
        if let turns = p.assistantTurns, !turns.isEmpty { assistantTurns = turns }
        readWatermarks = p.readWatermarks; stage = p.stage; memorableRating = p.memorableRating
        myItemsText = p.myItemsText
    }
}

// MARK: - Reusable UI Components

private struct OasisGlassCard: ViewModifier {
    var radius: CGFloat = 22
    func body(content: Content) -> some View {
        content
            .background(OasisPalette.glassDark, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(LinearGradient(colors: [OasisPalette.strokeGold, Color.white.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
    }
}

private struct OasisIconField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboard: UIKeyboardType = .default
    var autocap: TextInputAutocapitalization = .sentences

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(OasisPalette.goldenAmber).frame(width: 20)
            if isSecure {
                SecureField(placeholder, text: $text).textFieldStyle(.plain).foregroundStyle(OasisPalette.inkLight)
            } else {
                TextField(placeholder, text: $text).textFieldStyle(.plain).keyboardType(keyboard).textInputAutocapitalization(autocap).foregroundStyle(OasisPalette.inkLight)
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(OasisPalette.strokeGold, lineWidth: 1))
    }
}

private struct OasisTextArea: View {
    let placeholder: String
    @Binding var text: String
    var minLines: Int = 1
    var maxLines: Int = 4

    var body: some View {
        TextField(placeholder, text: $text, axis: .vertical)
            .textFieldStyle(.plain).lineLimit(minLines...maxLines).foregroundStyle(OasisPalette.inkLight)
            .padding(.horizontal, 14).padding(.vertical, 12)
            .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(OasisPalette.strokeGold, lineWidth: 1))
    }
}

private struct GoldCTAButton: View {
    let title: String
    var icon: String? = nil
    var busy: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if busy { ProgressView().tint(OasisPalette.obsidian) }
                else if let icon { Image(systemName: icon).font(.system(size: 14, weight: .bold)) }
                Text(busy ? "Please wait…" : title).font(.subheadline.bold())
            }
            .foregroundStyle(OasisPalette.obsidian).frame(maxWidth: .infinity).padding(.vertical, 13)
            .background(LinearGradient(colors: [OasisPalette.warmSand, OasisPalette.goldenAmber], startPoint: .topLeading, endPoint: .bottomTrailing), in: Capsule())
            .shadow(color: OasisPalette.goldenAmber.opacity(0.35), radius: 12, y: 4)
        }
        .disabled(busy)
    }
}

private struct AvatarBadge: View {
    let name: String
    var size: CGFloat = 36
    var online: Bool? = nil

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Circle()
                .fill(LinearGradient(colors: [OasisPalette.emerald, OasisPalette.goldenAmber], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size, height: size)
                .overlay(Circle().stroke(OasisPalette.warmSand.opacity(0.5), lineWidth: 1.2))
            Text(String(name.trimmingCharacters(in: .whitespaces).prefix(1)).uppercased())
                .font(.system(size: size * 0.42, weight: .heavy, design: .rounded))
                .foregroundStyle(OasisPalette.obsidian)
            if let online {
                Circle()
                    .fill(online ? Color(red: 0.25, green: 0.92, blue: 0.58) : Color.white.opacity(0.35))
                    .frame(width: size * 0.28, height: size * 0.28)
                    .overlay(Circle().stroke(OasisPalette.obsidian, lineWidth: 1.5))
            }
        }
    }
}

private struct TagChipView: View {
    let text: String
    let selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text).font(.caption2.bold())
                .foregroundStyle(selected ? OasisPalette.obsidian : OasisPalette.warmSand)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(selected ? OasisPalette.warmSand : Color.white.opacity(0.08), in: Capsule())
                .overlay(Capsule().stroke(OasisPalette.strokeGold, lineWidth: selected ? 0 : 0.8))
        }
        .buttonStyle(.plain)
    }
}

private struct ScreenHeader: View {
    let title: String
    let subtitle: String
    var trailingText: String? = nil

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 26, weight: .regular, design: .serif)).foregroundStyle(OasisPalette.warmSand)
                Text(subtitle).font(.caption).foregroundStyle(OasisPalette.inkMuted)
            }
            Spacer()
            if let trailingText {
                Text(trailingText).font(.caption2.bold()).foregroundStyle(OasisPalette.warmSand)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Color.black.opacity(0.35), in: Capsule())
                    .overlay(Capsule().stroke(OasisPalette.strokeGold, lineWidth: 1))
            }
        }
        .padding(.horizontal, 20).padding(.top, 10)
    }
}

// MARK: - Root Views

struct ContentView: View {
    @State private var store = SahraSeedStore()
    var body: some View { SahraSeedView(store: store) }
}

struct SahraSeedView: View {
    @Bindable var store: SahraSeedStore
    @State private var showIntro = true
    @State private var awakening = ChannelAwakeningDriver()

    var body: some View {
        ZStack {
            LiveOasisBackgroundView(
                page: store.activeTab,
                transitionKey: "\(store.currentUserID?.uuidString ?? "anon")-\(store.activeTab.rawValue)",
                driver: awakening
            )

            if showIntro {
                OasisIntroView {
                    awakening.trigger(for: store.activeTab)
                    withAnimation(.easeOut(duration: 0.35)) { showIntro = false }
                }
                .transition(.opacity).zIndex(20)
            } else {
                Group {
                    if store.currentUser != nil {
                        MainShell(store: store, awakening: awakening) {
                            withAnimation(.easeInOut(duration: 0.35)) { showIntro = true }
                        }
                    } else {
                        OasisAuthView(store: store)
                            .opacity(awakening.uiOpacity)
                    }
                }
                .zIndex(5)

                if let notice = store.seedNotice {
                    VStack {
                        HStack(spacing: 6) { Image(systemName: "sparkles"); Text(notice) }
                            .font(.caption.bold()).foregroundStyle(OasisPalette.obsidian)
                            .padding(.horizontal, 18).padding(.vertical, 9)
                            .background(LinearGradient(colors: [OasisPalette.warmSand, OasisPalette.goldenAmber], startPoint: .leading, endPoint: .trailing), in: Capsule())
                            .padding(.top, 72)
                        Spacer()
                    }
                    .allowsHitTesting(false).zIndex(12)
                }

                if store.showNotifications {
                    OasisNotificationsDrawer(store: store).zIndex(15)
                }

                if store.showSettings {
                    UserSettingsSheetView(store: store).zIndex(16)
                }

                if store.showTutorial {
                    GuidedPageTutorialBanner(store: store).zIndex(18)
                }
            }
        }
    }
}

// MARK: - Auto-Guided Multi-Page Tutorial Banner

private struct GuidedPageTutorialBanner: View {
    @Bindable var store: SahraSeedStore

    var body: some View {
        let all = store.visibleTabs
        let currentTab = all[min(store.tutorialStepIndex, all.count - 1)]

        VStack {
            Spacer()
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("GUIDE · \(store.tutorialStepIndex + 1)/\(all.count)")
                        .font(.caption2.bold()).tracking(1.6).foregroundStyle(OasisPalette.goldenAmber)
                    Spacer()
                    Button("Skip") { withAnimation { store.showTutorial = false } }
                        .font(.caption.bold()).foregroundStyle(OasisPalette.inkMuted)
                }

                HStack(spacing: 10) {
                    Image(systemName: currentTab.icon).font(.title3).foregroundStyle(OasisPalette.warmSand)
                    Text(currentTab.tutorialTitle).font(.headline).foregroundStyle(OasisPalette.warmSand)
                }

                Text(currentTab.tutorialDetail).font(.caption).foregroundStyle(OasisPalette.inkLight).lineSpacing(2)

                HStack(spacing: 10) {
                    if store.tutorialStepIndex > 0 {
                        Button("Back") { store.previousTutorialStep() }
                            .font(.caption.bold()).foregroundStyle(OasisPalette.warmSand)
                            .padding(.horizontal, 14).padding(.vertical, 9).background(Color.white.opacity(0.08), in: Capsule())
                    }
                    GoldCTAButton(title: store.tutorialStepIndex == all.count - 1 ? "Finish Tour" : "Next Page", icon: "arrow.right") {
                        store.advanceTutorial()
                    }
                }
            }
            .padding(18).modifier(OasisGlassCard(radius: 24)).padding(.horizontal, 14).padding(.bottom, 76)
        }
    }
}

// MARK: - User Settings Sheet

private struct UserSettingsSheetView: View {
    @Bindable var store: SahraSeedStore
    @State private var name = ""; @State private var role: UserRole = .visitor
    @State private var area = ""; @State private var bio = ""; @State private var items = ""; @State private var savedBanner = ""

    var body: some View {
        ZStack {
            Color.black.opacity(0.62).ignoresSafeArea().onTapGesture { store.showSettings = false }
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("User Settings").font(.system(size: 24, weight: .regular, design: .serif)).foregroundStyle(OasisPalette.warmSand)
                        Spacer()
                        Button("Close") { store.showSettings = false }.font(.caption.bold()).foregroundStyle(OasisPalette.inkMuted)
                    }
                    OasisIconField(icon: "person.fill", placeholder: "Display name", text: $name)
                    HStack(spacing: 10) {
                        ForEach(UserRole.allCases) { r in
                            Button { role = r } label: {
                                Text(r.rawValue).font(.caption.bold()).foregroundStyle(role == r ? OasisPalette.obsidian : OasisPalette.warmSand)
                                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                                    .background(role == r ? OasisPalette.warmSand : Color.white.opacity(0.08), in: Capsule())
                            }.buttonStyle(.plain)
                        }
                    }
                    OasisIconField(icon: "mappin.and.ellipse", placeholder: "Area", text: $area)
                    OasisTextArea(placeholder: "Short bio", text: $bio)
                    OasisIconField(icon: "shippingbox.fill", placeholder: "Satchel items (comma-separated)", text: $items)
                    if !savedBanner.isEmpty { Text(savedBanner).font(.caption.bold()).foregroundStyle(OasisPalette.warmSand) }
                    GoldCTAButton(title: "Save Settings", icon: "checkmark.circle.fill") {
                        store.updateProfile(name: name, role: role, area: area, bio: bio, items: items)
                        savedBanner = "Profile settings updated."; Haptics.success()
                    }
                    HStack(spacing: 10) {
                        Button("Start Guided Tour") { store.showSettings = false; store.startTutorial() }
                            .font(.caption.bold()).foregroundStyle(OasisPalette.warmSand).frame(maxWidth: .infinity).padding(.vertical, 11).background(Color.white.opacity(0.08), in: Capsule())
                        Button("Sign Out") { store.signOut() }
                            .font(.caption.bold()).foregroundStyle(Color(red: 1, green: 0.55, blue: 0.45)).frame(maxWidth: .infinity).padding(.vertical, 11).background(Color.red.opacity(0.18), in: Capsule())
                    }
                }
                .padding(20).modifier(OasisGlassCard(radius: 26)).padding(18).padding(.top, 50)
            }
        }
        .onAppear {
            if let me = store.currentUser {
                name = me.name; role = me.role; area = me.area; bio = me.bio; items = me.itemsShared.joined(separator: ", ")
            }
        }
    }
}

// MARK: - Auth

struct OasisAuthView: View {
    @Bindable var store: SahraSeedStore
    @State private var isSignUp = true; @State private var role: UserRole = .visitor
    @State private var name = ""; @State private var email = ""; @State private var password = ""
    @State private var area = ""; @State private var bio = ""; @State private var items = ""; @State private var errorText = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                VStack(spacing: 8) {
                    Image(systemName: "leaf.fill").font(.system(size: 32)).foregroundStyle(OasisPalette.warmSand)
                    Text("SahraSeed").font(.system(size: 30, weight: .regular, design: .serif)).foregroundStyle(OasisPalette.warmSand)
                    Text("Desert-to-oasis sustainability sanctuary").font(.caption).foregroundStyle(OasisPalette.inkMuted)
                }.padding(.top, 24)

                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 6) {
                        Button("Create Account") { isSignUp = true; errorText = "" }.buttonStyle(.plain)
                            .font(.caption.bold()).foregroundStyle(isSignUp ? OasisPalette.obsidian : OasisPalette.warmSand)
                            .frame(maxWidth: .infinity).padding(.vertical, 9).background(isSignUp ? OasisPalette.warmSand : Color.clear, in: Capsule())
                        Button("Sign In") { isSignUp = false; errorText = "" }.buttonStyle(.plain)
                            .font(.caption.bold()).foregroundStyle(!isSignUp ? OasisPalette.obsidian : OasisPalette.warmSand)
                            .frame(maxWidth: .infinity).padding(.vertical, 9).background(!isSignUp ? OasisPalette.warmSand : Color.clear, in: Capsule())
                    }.padding(4).background(Color.black.opacity(0.30), in: Capsule())

                    if isSignUp {
                        HStack(spacing: 10) {
                            ForEach(UserRole.allCases) { r in
                                Button { role = r } label: {
                                    VStack(spacing: 4) { Image(systemName: r.icon); Text(r.rawValue).font(.caption.bold()) }
                                        .foregroundStyle(role == r ? OasisPalette.obsidian : OasisPalette.warmSand)
                                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                                        .background(role == r ? OasisPalette.warmSand : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
                                }.buttonStyle(.plain)
                            }
                        }
                        OasisIconField(icon: "person.fill", placeholder: "Your display name", text: $name)
                    }

                    OasisIconField(icon: "envelope.fill", placeholder: "Email address", text: $email, keyboard: .emailAddress, autocap: .never)
                    OasisIconField(icon: "lock.fill", placeholder: "Password (4+ chars)", text: $password, isSecure: true)

                    if isSignUp {
                        OasisIconField(icon: "mappin.and.ellipse", placeholder: "Area (e.g. Liwa)", text: $area)
                        OasisIconField(icon: "text.quote", placeholder: "Short bio", text: $bio)
                        OasisIconField(icon: "shippingbox.fill", placeholder: "Items to share (comma-separated)", text: $items)
                    }

                    if !errorText.isEmpty { Text(errorText).font(.caption).foregroundStyle(Color(red: 1.0, green: 0.72, blue: 0.45)) }

                    GoldCTAButton(title: isSignUp ? "Create Account & Enter" : "Sign In", icon: "sparkles") {
                        errorText = (isSignUp
                            ? store.signUp(name: name, email: email, password: password, role: role, area: area, bio: bio, items: items)
                            : store.signIn(email: email, password: password)) ?? ""
                        if errorText.isEmpty { Haptics.success() } else { Haptics.warning() }
                    }

                    SignInWithAppleButton(.signIn) { req in req.requestedScopes = [.fullName, .email] } onCompletion: { result in
                        if case .success(let auth) = result, let cred = auth.credential as? ASAuthorizationAppleIDCredential {
                            let full = [cred.fullName?.givenName, cred.fullName?.familyName].compactMap { $0 }.joined(separator: " ")
                            store.completeAppleSignIn(userID: cred.user, fullName: full.isEmpty ? nil : full, email: cred.email, role: role)
                        } else if case .failure(let err) = result { errorText = err.localizedDescription }
                    }
                    .signInWithAppleButtonStyle(.white).frame(height: 46).clipShape(Capsule())
                }.padding(20).modifier(OasisGlassCard(radius: 28))
            }.padding(20)
        }
    }
}

// MARK: - Main Shell

struct MainShell: View {
    @Bindable var store: SahraSeedStore
    var awakening: ChannelAwakeningDriver
    var onReplayIntro: () -> Void

    @State private var quickAction: MapQuickAction? = nil
    @State private var chatPeer: UserProfile? = nil

    var body: some View {
        ZStack {
            tabContent.id(store.activeTab)

            if let action = quickAction {
                QuickActionOverlay(
                    store: store, action: action,
                    onClose: { quickAction = nil },
                    onOpenChat: { person in quickAction = nil; chatPeer = person },
                    onReplayIntro: { quickAction = nil; onReplayIntro() }
                ).zIndex(6)
            }

            if let peer = chatPeer {
                WhisperChatView(store: store, peer: peer, onClose: { chatPeer = nil }).zIndex(7)
            }

            VStack {
                Spacer()
                OasisDock(tabs: store.visibleTabs, activeTab: store.activeTab, whisperUnread: store.totalUnreadWhispers) { newTab in
                    Haptics.select()
                    store.activeTab = newTab
                }.padding(.bottom, 8)
            }.opacity(awakening.uiOpacity).zIndex(4)
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch store.activeTab {
        case .map: MapHubView(store: store, awakening: awakening) { qa in Haptics.tap(); quickAction = qa }
        case .feed: FeedView(store: store).opacity(awakening.uiOpacity)
        case .online: OnlineView(store: store) { chatPeer = $0 }.opacity(awakening.uiOpacity)
        case .whispers: WhispersView(store: store) { chatPeer = $0 }.opacity(awakening.uiOpacity)
        case .ai: AICoachView(store: store).opacity(awakening.uiOpacity)
        case .satchel: SatchelView(store: store).opacity(awakening.uiOpacity)
        case .crafts:
            if store.currentUser?.role == .member {
                CraftsView(store: store).opacity(awakening.uiOpacity)
            } else {
                MapHubView(store: store, awakening: awakening) { qa in Haptics.tap(); quickAction = qa }
            }
        case .voice: VoiceView(store: store).opacity(awakening.uiOpacity)
        }
    }
}

private struct OasisDock: View {
    let tabs: [AppTab]
    let activeTab: AppTab
    let whisperUnread: Int
    var onSelect: (AppTab) -> Void

    var body: some View {
        HStack(spacing: 2) {
            ForEach(tabs) { t in
                Button { onSelect(t) } label: {
                    VStack(spacing: 2) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: t.icon).font(.system(size: 13, weight: .semibold)).frame(height: 16)
                            if t == .whispers && whisperUnread > 0 {
                                Text("\(min(whisperUnread, 9))").font(.system(size: 8, weight: .heavy)).foregroundStyle(OasisPalette.obsidian)
                                    .frame(width: 13, height: 13).background(OasisPalette.goldenAmber, in: Circle()).offset(x: 6, y: -5)
                            }
                        }
                        Text(t.rawValue).font(.system(size: 8, weight: .semibold)).lineLimit(1)
                    }
                    .foregroundStyle(activeTab == t ? OasisPalette.obsidian : OasisPalette.warmSand)
                    .frame(maxWidth: .infinity).padding(.vertical, 8)
                    .background(activeTab == t ? OasisPalette.warmSand : Color.clear, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                }.buttonStyle(.plain)
            }
        }
        .padding(4).modifier(OasisGlassCard(radius: 22)).padding(.horizontal, 8)
    }
}

// MARK: - Center-Stage Map Hub

struct MapHubView: View {
    @Bindable var store: SahraSeedStore
    var awakening: ChannelAwakeningDriver
    var onQuickAction: (MapQuickAction) -> Void

    @State private var dragOffset: CGSize = .zero
    @State private var locationManager = OasisLocationManager()

    var body: some View {
        let spec = StageGuideSpec.all[store.stage] ?? StageGuideSpec.all[1]!
        return TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = Float(timeline.date.timeIntervalSinceReferenceDate)
            GeometryReader { geo in
                let size = geo.size
                let treeCenter = CGPoint(x: size.width * 0.5, y: size.height * 0.44)

                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [OasisPalette.goldenAmber.opacity(0.24), OasisPalette.emerald.opacity(0.11), Color.clear], center: .center, startRadius: 12, endRadius: 185))
                        .frame(width: 370, height: 370).position(treeCenter)

                    StageSpecimen3DView(stage: store.stage)
                        .frame(width: min(size.width * 0.90, 360), height: min(size.height * 0.52, 400))
                        .scaleEffect(1.15).opacity(awakening.uiOpacity).position(treeCenter)
                        .offset(x: dragOffset.width * 0.04, y: dragOffset.height * 0.04)

                    ForEach(Array(MapQuickAction.allCases.enumerated()), id: \.element) { idx, qa in
                        let bob = CGFloat(sin(t * 1.15 + Float(idx) * 1.1)) * 4.5
                        Button { Haptics.tap(); onQuickAction(qa) } label: {
                            VStack(spacing: 5) {
                                ZStack {
                                    Circle().fill(OasisPalette.glassDark).frame(width: 56, height: 56)
                                    Circle().stroke(OasisPalette.strokeGold, lineWidth: 1.2).frame(width: 56, height: 56)
                                    Image(systemName: qa.icon).font(.system(size: 19, weight: .semibold)).foregroundStyle(OasisPalette.warmSand)
                                }
                                Text(qa.rawValue).font(.system(size: 10.5, weight: .semibold)).foregroundStyle(OasisPalette.inkLight)
                                    .padding(.horizontal, 10).padding(.vertical, 3.5).background(OasisPalette.glassDark, in: Capsule())
                                    .overlay(Capsule().stroke(OasisPalette.strokeGold, lineWidth: 0.8))
                            }
                        }
                        .buttonStyle(.plain).opacity(awakening.uiOpacity)
                        .position(x: qa.mapPoint.x * size.width + dragOffset.width * 0.05, y: qa.mapPoint.y * size.height + bob + dragOffset.height * 0.05)
                    }

                    VStack(spacing: 6) {
                        HStack(spacing: 10) {
                            AvatarBadge(name: store.currentUser?.name ?? "M", size: 36, online: true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.currentUser?.name ?? "Member").font(.subheadline.bold()).foregroundStyle(OasisPalette.inkLight)
                                Text("Stage \(store.stage)/5 · \(store.currentUser?.seeds ?? 0) Seeds").font(.caption2).foregroundStyle(OasisPalette.warmSand)
                            }
                            Spacer()
                            Button { store.startTutorial() } label: { Image(systemName: "questionmark.circle").foregroundStyle(OasisPalette.warmSand) }
                            Button { store.showNotifications = true } label: { Image(systemName: store.unreadCount > 0 ? "bell.badge.fill" : "bell").foregroundStyle(OasisPalette.goldenAmber) }
                            Button { store.showSettings = true } label: { Image(systemName: "gearshape.fill").foregroundStyle(OasisPalette.warmSand) }
                        }
                        .padding(.horizontal, 14).padding(.vertical, 10).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16).padding(.top, 10)

                        HStack(spacing: 8) {
                            Circle().fill(locationManager.labelText == "LIVE GPS" ? Color(red: 0.30, green: 0.90, blue: 0.62) : OasisPalette.goldenAmber).frame(width: 6, height: 6)
                            Text(locationManager.coordinateText).font(.system(size: 9.5, weight: .medium, design: .monospaced)).foregroundStyle(OasisPalette.warmSand.opacity(0.9))
                            Text(locationManager.labelText).font(.system(size: 8.5, weight: .bold)).tracking(1.4).foregroundStyle(OasisPalette.inkMuted)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 5).background(Color.black.opacity(0.32), in: Capsule()).overlay(Capsule().stroke(OasisPalette.strokeGold, lineWidth: 0.7))
                        .onTapGesture { locationManager.requestLocation() }

                        Spacer()

                        Button { onQuickAction(.grove) } label: {
                            HStack(spacing: 6) {
                                Image(systemName: store.stage == 1 ? "lock.fill" : "leaf.fill").font(.caption2.bold())
                                Text("Stage \(store.stage) · \(spec.name) — \(spec.subtitle)").font(.caption2.bold())
                            }
                            .foregroundStyle(OasisPalette.warmSand).padding(.horizontal, 14).padding(.vertical, 8).background(OasisPalette.glassDark, in: Capsule())
                            .overlay(Capsule().stroke(OasisPalette.strokeGold, lineWidth: 1))
                        }.buttonStyle(.plain).padding(.bottom, 86)
                    }.opacity(awakening.uiOpacity)
                }
                .gesture(
                    DragGesture(minimumDistance: 12)
                        .onChanged { v in dragOffset = CGSize(width: max(-45, min(45, v.translation.width)), height: max(-45, min(45, v.translation.height))) }
                        .onEnded { _ in withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) { dragOffset = .zero } }
                )
                .onAppear { locationManager.requestLocation() }
            }
        }
    }
}

// MARK: - Quick Action Overlays (Full Stage Instructions + Stage 5 Reflection TextField)

private struct QuickActionOverlay: View {
    @Bindable var store: SahraSeedStore
    let action: MapQuickAction
    var onClose: () -> Void
    var onOpenChat: (UserProfile) -> Void
    var onReplayIntro: () -> Void

    @State private var stageInput = ""
    @State private var stageStatus = ""
    @State private var reflectionText = ""
    @State private var quickPostText = ""
    @State private var whisperText = ""
    @State private var aiQuestion = ""

    var body: some View {
        let spec = StageGuideSpec.all[store.stage] ?? StageGuideSpec.all[1]!
        return ZStack {
            Color.black.opacity(0.62).ignoresSafeArea().onTapGesture { onClose() }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: action.icon).foregroundStyle(OasisPalette.goldenAmber)
                        Text(action.rawValue).font(.system(size: 22, weight: .regular, design: .serif)).foregroundStyle(OasisPalette.warmSand)
                        Spacer()
                        Button("Close") { onClose() }.font(.caption.bold()).foregroundStyle(OasisPalette.inkMuted)
                    }

                    switch action {
                    case .grove:
                        StageSpecimen3DView(stage: store.stage).frame(height: 195)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Stage \(spec.stage) · \(spec.name) — \(spec.subtitle)")
                                .font(.subheadline.bold()).foregroundStyle(OasisPalette.warmSand)
                            Text(spec.soilStatus).font(.caption2).foregroundStyle(OasisPalette.inkMuted)
                            ForEach(Array(spec.instructions.enumerated()), id: \.offset) { idx, line in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("\(idx + 1).").font(.caption2.bold()).foregroundStyle(OasisPalette.goldenAmber)
                                    Text(line).font(.caption).foregroundStyle(OasisPalette.inkLight)
                                }
                            }
                        }
                        .padding(12).background(Color.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 14))

                        if store.stage < 5 {
                            OasisTextArea(placeholder: spec.inputPlaceholder, text: $stageInput)
                            GoldCTAButton(title: "Unlock Stage \(store.stage + 1) (+\(spec.rewardSeeds) Seeds)", icon: "sparkles") {
                                let (ok, msg) = store.unlockStage(input: stageInput)
                                stageStatus = msg
                                if ok { stageInput = ""; Haptics.success() } else { Haptics.warning() }
                            }
                        } else {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Your Reflection")
                                    .font(.caption.bold()).foregroundStyle(OasisPalette.warmSand)
                                OasisTextArea(
                                    placeholder: spec.inputPlaceholder,
                                    text: $reflectionText,
                                    minLines: 3,
                                    maxLines: 6
                                )
                                GoldCTAButton(title: "Save Reflection", icon: "checkmark.circle.fill") {
                                    store.saveReflection(reflectionText)
                                    stageStatus = "Reflection saved."
                                    Haptics.success()
                                }

                                Text("Rate how memorable your Liwa experience was (1–5):")
                                    .font(.caption.bold()).foregroundStyle(OasisPalette.warmSand)
                                HStack(spacing: 10) {
                                    ForEach(1...5, id: \.self) { star in
                                        Button { store.setRating(star); Haptics.select() } label: {
                                            Image(systemName: star <= store.memorableRating ? "star.fill" : "star")
                                                .font(.title2).foregroundStyle(star <= store.memorableRating ? OasisPalette.goldenAmber : OasisPalette.inkMuted)
                                        }
                                    }
                                }
                                ForEach(1...5, id: \.self) { s in
                                    if let note = store.stageNote(for: s), !note.isEmpty {
                                        Text(s == 5 ? "Reflection: \(note)" : "Stage \(s) note: \(note)")
                                            .font(.caption2).foregroundStyle(OasisPalette.inkMuted)
                                    }
                                }
                            }
                        }

                        if !stageStatus.isEmpty { Text(stageStatus).font(.caption).foregroundStyle(OasisPalette.warmSand) }
                        Button("Replay Channel Intro") { onReplayIntro() }.font(.caption.bold()).foregroundStyle(OasisPalette.goldenAmber)

                    case .quickPost:
                        OasisTextArea(placeholder: "Share a real cleanup, planting, or water tip (+10 Seeds)...", text: $quickPostText)
                        GoldCTAButton(title: "Publish Post", icon: "paperplane.fill") {
                            if let err = store.createPost(content: quickPostText, tag: "Cleanup") { stageStatus = err; Haptics.warning() }
                            else { quickPostText = ""; stageStatus = "Published (+10 Seeds)."; Haptics.success() }
                        }
                        if !stageStatus.isEmpty { Text(stageStatus).font(.caption).foregroundStyle(OasisPalette.warmSand) }
                    case .whoOnline:
                        let online = store.otherUsers.filter { $0.isOnline }
                        if online.isEmpty { Text("No other members are online yet.").font(.caption).foregroundStyle(OasisPalette.inkMuted) }
                        else {
                            ForEach(online) { u in
                                HStack {
                                    VStack(alignment: .leading) { Text(u.name).font(.subheadline.bold()).foregroundStyle(OasisPalette.inkLight); Text(u.area).font(.caption2).foregroundStyle(OasisPalette.inkMuted) }
                                    Spacer()
                                    Button("Whisper") { onOpenChat(u) }.font(.caption.bold()).foregroundStyle(OasisPalette.goldenAmber)
                                }
                            }
                        }
                    case .fastWhisper:
                        if let peer = store.otherUsers.first {
                            Text("To: \(peer.name)").font(.caption.bold()).foregroundStyle(OasisPalette.warmSand)
                            OasisIconField(icon: "bubble.left.fill", placeholder: "Write a quick whisper...", text: $whisperText)
                            GoldCTAButton(title: "Send Whisper", icon: "paperplane.fill") { store.sendMessage(to: peer, text: whisperText, attachMyItems: true); whisperText = ""; onOpenChat(peer) }
                        } else { Text("Sign up a second member account to send whispers.").font(.caption).foregroundStyle(OasisPalette.inkMuted) }
                    case .aiCoach:
                        OasisIconField(icon: "sparkles", placeholder: "Ask about Stage \(store.stage), PET sorting, or Seeds...", text: $aiQuestion)
                        GoldCTAButton(title: "Ask Steward AI", icon: "wand.and.stars") { store.askAssistant(aiQuestion); aiQuestion = "" }
                        if let last = store.assistantTurns.last(where: { !$0.isUser }) { Text(last.text).font(.caption).foregroundStyle(OasisPalette.inkLight) }
                    case .tutorial:
                        Button("Start Auto-Guided Tour") { onClose(); store.startTutorial() }.font(.subheadline.bold()).foregroundStyle(OasisPalette.goldenAmber)
                    }
                }.padding(20).modifier(OasisGlassCard(radius: 26)).padding(18).padding(.bottom, 84)
            }
        }
        .onAppear {
            reflectionText = store.stageNote(for: 5) ?? ""
        }
    }
}

// MARK: - Feed, Online, Whispers, AI, Satchel, Crafts, Voice

struct FeedView: View {
    @Bindable var store: SahraSeedStore
    @State private var postText = ""; @State private var postTag = "Cleanup"; @State private var errorText = ""; @State private var commentDrafts: [UUID: String] = [:]
    private let tags = ["Cleanup", "Planting", "Water", "Culture", "Craft", "Tip"]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenHeader(title: AppTab.feed.pageIntroTitle, subtitle: AppTab.feed.pageIntroLine, trailingText: "\(store.currentUser?.seeds ?? 0) Seeds")
                VStack(alignment: .leading, spacing: 10) {
                    OasisTextArea(placeholder: "Share a real cleanup, planting, or water tip…", text: $postText)
                    ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 8) { ForEach(tags, id: \.self) { t in TagChipView(text: t, selected: postTag == t) { postTag = t } } } }
                    if !errorText.isEmpty { Text(errorText).font(.caption).foregroundStyle(Color(red: 1, green: 0.72, blue: 0.45)) }
                    GoldCTAButton(title: "Publish (+10 Seeds)", icon: "paperplane.fill") {
                        if let err = store.createPost(content: postText, tag: postTag) { errorText = err; Haptics.warning() }
                        else { postText = ""; errorText = ""; Haptics.success() }
                    }
                }.padding(14).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16)

                ForEach(store.posts) { post in
                    let liked = store.currentUser.map { post.likedByIDs.contains($0.id) } ?? false
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(post.authorName).font(.caption.bold()).foregroundStyle(OasisPalette.inkLight)
                            Text("· \(post.tag)").font(.caption2).foregroundStyle(OasisPalette.warmSand)
                            Spacer()
                            Text(relativeTime(post.timestamp)).font(.system(size: 9)).foregroundStyle(OasisPalette.inkMuted)
                        }
                        Text(post.content).font(.caption).foregroundStyle(OasisPalette.inkLight)
                        HStack(spacing: 14) {
                            Button { store.toggleLike(on: post.id) } label: { Label("\(post.likedByIDs.count)", systemImage: liked ? "heart.fill" : "heart").font(.caption2.bold()).foregroundStyle(liked ? OasisPalette.goldenAmber : OasisPalette.inkMuted) }
                            Text("\(post.comments.count) replies").font(.caption2).foregroundStyle(OasisPalette.inkMuted)
                        }
                        HStack(spacing: 8) {
                            OasisIconField(icon: "arrowshape.turn.up.left.fill", placeholder: "Reply (+5 Seeds)…", text: Binding(get: { commentDrafts[post.id] ?? "" }, set: { commentDrafts[post.id] = $0 }))
                            Button("Post") { _ = store.addComment(to: post.id, text: commentDrafts[post.id] ?? ""); commentDrafts[post.id] = "" }.font(.caption.bold()).foregroundStyle(OasisPalette.goldenAmber)
                        }
                    }.padding(12).modifier(OasisGlassCard(radius: 16)).padding(.horizontal, 16)
                }
                Spacer(minLength: 100)
            }
        }
    }
}

struct OnlineView: View {
    @Bindable var store: SahraSeedStore
    var onWhisper: (UserProfile) -> Void
    @State private var onlineOnly = false

    var body: some View {
        let filtered = onlineOnly ? store.otherUsers.filter { $0.isOnline } : store.otherUsers
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenHeader(title: AppTab.online.pageIntroTitle, subtitle: AppTab.online.pageIntroLine, trailingText: "\(store.otherUsers.filter { $0.isOnline }.count) online")
                if let me = store.currentUser {
                    HStack(spacing: 12) {
                        AvatarBadge(name: me.name, size: 42, online: true)
                        VStack(alignment: .leading, spacing: 2) { Text("\(me.name) (You)").font(.subheadline.bold()).foregroundStyle(OasisPalette.inkLight); Text("\(me.role.rawValue) · \(me.area)").font(.caption2).foregroundStyle(OasisPalette.warmSand) }
                        Spacer()
                        Button("Settings") { store.showSettings = true }.font(.caption.bold()).foregroundStyle(OasisPalette.goldenAmber)
                    }.padding(14).modifier(OasisGlassCard(radius: 18)).padding(.horizontal, 16)
                }
                Toggle("Show Online Only", isOn: $onlineOnly).font(.caption.bold()).foregroundStyle(OasisPalette.inkLight).tint(OasisPalette.emerald).padding(.horizontal, 20)
                if filtered.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "person.2.wave.2").font(.title).foregroundStyle(OasisPalette.goldenAmber)
                        Text("Waiting for Other Members").font(.subheadline.bold()).foregroundStyle(OasisPalette.inkLight)
                        Text("Only real signed-up accounts appear here.").font(.caption).foregroundStyle(OasisPalette.inkMuted)
                    }.padding(22).frame(maxWidth: .infinity).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16)
                } else {
                    ForEach(filtered) { person in
                        HStack(spacing: 10) {
                            AvatarBadge(name: person.name, size: 38, online: person.isOnline)
                            VStack(alignment: .leading, spacing: 2) { Text(person.name).font(.subheadline.bold()).foregroundStyle(OasisPalette.inkLight); Text("\(person.role.rawValue) · \(person.area)").font(.caption2).foregroundStyle(OasisPalette.inkMuted) }
                            Spacer()
                            Button("Whisper") { onWhisper(person) }.font(.caption.bold()).foregroundStyle(OasisPalette.goldenAmber)
                        }.padding(12).modifier(OasisGlassCard(radius: 16)).padding(.horizontal, 16)
                    }
                }
                Spacer(minLength: 100)
            }
        }
    }
}

struct WhispersView: View {
    @Bindable var store: SahraSeedStore
    var onOpenChat: (UserProfile) -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenHeader(title: AppTab.whispers.pageIntroTitle, subtitle: AppTab.whispers.pageIntroLine, trailingText: "\(store.totalUnreadWhispers) unread")
                if store.otherUsers.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "bubble.left.and.bubble.right").font(.title).foregroundStyle(OasisPalette.goldenAmber)
                        Text("No Conversations Yet").font(.subheadline.bold()).foregroundStyle(OasisPalette.inkLight)
                        Text("Your whisper threads with other signed-up members will appear here.").font(.caption).foregroundStyle(OasisPalette.inkMuted)
                    }.padding(22).frame(maxWidth: .infinity).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16)
                } else {
                    ForEach(store.otherUsers) { person in
                        Button { onOpenChat(person) } label: {
                            HStack {
                                AvatarBadge(name: person.name, size: 38, online: person.isOnline)
                                VStack(alignment: .leading) { Text(person.name).font(.subheadline.bold()).foregroundStyle(OasisPalette.inkLight); Text(store.lastMessage(for: person.id)?.text ?? "Start a conversation").font(.caption).foregroundStyle(OasisPalette.inkMuted).lineLimit(1) }
                                Spacer()
                                if store.unreadCount(for: person.id) > 0 {
                                    Text("\(store.unreadCount(for: person.id))").font(.caption2.bold()).foregroundStyle(OasisPalette.obsidian).padding(6).background(OasisPalette.goldenAmber, in: Circle())
                                }
                            }.padding(12).modifier(OasisGlassCard(radius: 16)).padding(.horizontal, 16)
                        }.buttonStyle(.plain)
                    }
                }
                Spacer(minLength: 100)
            }
        }
    }
}

struct WhisperChatView: View {
    @Bindable var store: SahraSeedStore
    let peer: UserProfile
    var onClose: () -> Void
    @State private var draft = ""; @State private var attach = true

    var body: some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button("Back") { onClose() }.foregroundStyle(OasisPalette.warmSand)
                    Spacer()
                    Text(peer.name).font(.headline).foregroundStyle(OasisPalette.inkLight)
                    Spacer()
                    Button { attach.toggle() } label: { Image(systemName: "shippingbox.fill").foregroundStyle(attach ? OasisPalette.goldenAmber : OasisPalette.inkMuted) }
                }.padding().background(OasisPalette.glassDark)

                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(store.messages(for: peer.id)) { m in
                            HStack {
                                if m.isMe { Spacer() }
                                VStack(alignment: m.isMe ? .trailing : .leading, spacing: 3) {
                                    Text(m.text).font(.caption).foregroundStyle(m.isMe ? OasisPalette.obsidian : OasisPalette.inkLight)
                                        .padding(10).background(m.isMe ? OasisPalette.warmSand : Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                                    if let attached = m.attachedItem {
                                        Text("▣ \(attached)").font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(OasisPalette.warmSand)
                                            .padding(.horizontal, 8).padding(.vertical, 3)
                                            .background(OasisPalette.goldenAmber.opacity(0.20), in: Capsule())
                                    }
                                }
                                if !m.isMe { Spacer() }
                            }
                        }
                    }.padding()
                }

                HStack {
                    OasisIconField(icon: "bubble.left.fill", placeholder: "Whisper...", text: $draft)
                    Button("Send") { store.sendMessage(to: peer, text: draft, attachMyItems: attach); draft = "" }.font(.caption.bold()).foregroundStyle(OasisPalette.goldenAmber)
                }.padding().background(OasisPalette.glassDark)
            }
        }
        .onAppear { store.markRead(peerID: peer.id) }
    }
}

struct AICoachView: View {
    @Bindable var store: SahraSeedStore
    @State private var draft = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                ScreenHeader(title: AppTab.ai.pageIntroTitle, subtitle: AppTab.ai.pageIntroLine, trailingText: "Stage \(store.stage)/5")
                ForEach(store.assistantTurns) { turn in
                    HStack {
                        if turn.isUser { Spacer(minLength: 36) }
                        Text(turn.text).font(.caption).foregroundStyle(turn.isUser ? OasisPalette.obsidian : OasisPalette.inkLight)
                            .padding(12).background(turn.isUser ? OasisPalette.warmSand : Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                        if !turn.isUser { Spacer(minLength: 36) }
                    }.padding(.horizontal, 16)
                }
                HStack(spacing: 8) {
                    OasisIconField(icon: "sparkles", placeholder: "Ask about Grove, plastics, Seeds...", text: $draft)
                    Button("Ask") { store.askAssistant(draft); draft = "" }.font(.caption.bold()).foregroundStyle(OasisPalette.obsidian).padding(.horizontal, 14).padding(.vertical, 12).background(OasisPalette.warmSand, in: Capsule())
                }.padding(.horizontal, 16)
                Spacer(minLength: 100)
            }
        }
    }
}

struct SatchelView: View {
    @Bindable var store: SahraSeedStore
    @State private var newItem = ""; @State private var errorText = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                ScreenHeader(title: AppTab.satchel.pageIntroTitle, subtitle: AppTab.satchel.pageIntroLine, trailingText: "\(store.satchelItems().count) items")
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        OasisIconField(icon: "plus.circle.fill", placeholder: "e.g. gloves, PET bottles, shovel", text: $newItem)
                        Button("Add") {
                            if let err = store.addSatchelItems(newItem) { errorText = err; Haptics.warning() }
                            else { newItem = ""; errorText = ""; Haptics.success() }
                        }.font(.caption.bold()).foregroundStyle(OasisPalette.goldenAmber)
                    }
                    if !errorText.isEmpty { Text(errorText).font(.caption).foregroundStyle(Color(red: 1, green: 0.72, blue: 0.45)) }
                }.padding(14).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16)

                ForEach(store.satchelItems(), id: \.self) { item in
                    HStack {
                        Text(item).font(.caption.bold()).foregroundStyle(OasisPalette.inkLight)
                        Spacer()
                        Button { store.removeSatchelItem(item) } label: { Image(systemName: "minus.circle.fill").foregroundStyle(OasisPalette.inkMuted) }
                    }.padding(12).modifier(OasisGlassCard(radius: 14)).padding(.horizontal, 16)
                }
                Spacer(minLength: 100)
            }
        }
    }
}

struct CraftsView: View {
    @Bindable var store: SahraSeedStore
    @State private var materialInput = "PET bottles, HDPE caps"
    @State private var blueprint: CraftBlueprint = AIValidator.craftBlueprint(for: "PET bottles, HDPE caps")
    private let presets = ["PET bottles", "HDPE caps", "LDPE bags", "PP cups"]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenHeader(title: AppTab.crafts.pageIntroTitle, subtitle: AppTab.crafts.pageIntroLine, trailingText: "Upcycle")

                VStack(alignment: .leading, spacing: 10) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(presets, id: \.self) { preset in
                                TagChipView(text: preset, selected: materialInput.lowercased().contains(preset.lowercased())) {
                                    materialInput = preset
                                    blueprint = AIValidator.craftBlueprint(for: preset)
                                    Haptics.select()
                                }
                            }
                        }
                    }

                    OasisTextArea(placeholder: "Describe collected plastics (e.g. 2 PET bottles, blue HDPE caps)...", text: $materialInput, minLines: 2, maxLines: 4)

                    GoldCTAButton(title: "Generate AI Craft Blueprint", icon: "sparkles") {
                        blueprint = AIValidator.craftBlueprint(for: materialInput)
                        Haptics.tap()
                    }
                }
                .padding(14).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(blueprint.title).font(.system(size: 22, weight: .regular, design: .serif)).foregroundStyle(OasisPalette.warmSand)
                            Text("\(blueprint.difficulty) · \(blueprint.time)").font(.caption2.bold()).foregroundStyle(OasisPalette.goldenAmber)
                        }
                        Spacer()
                        Text("Upcycle").font(.caption2.bold()).foregroundStyle(OasisPalette.inkLight)
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(OasisPalette.emerald.opacity(0.32), in: Capsule())
                    }

                    Text("Tools: \(blueprint.tools)").font(.caption).foregroundStyle(OasisPalette.inkMuted)

                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(blueprint.steps.enumerated()), id: \.offset) { idx, step in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(idx + 1).").font(.caption2.bold()).foregroundStyle(OasisPalette.goldenAmber)
                                Text(step).font(.caption).foregroundStyle(OasisPalette.inkLight)
                            }
                        }
                    }
                    .padding(12).background(Color.black.opacity(0.26), in: RoundedRectangle(cornerRadius: 14))

                    GoldCTAButton(title: "I Made This! (+15 Seeds & Share)", icon: "checkmark.seal.fill") {
                        store.completeCraft(blueprint, materials: materialInput)
                        Haptics.success()
                    }
                }
                .padding(14).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16)

                Spacer(minLength: 100)
            }
        }
    }
}

struct VoiceView: View {
    @Bindable var store: SahraSeedStore
    @State private var dictation = EnglishDictationEngine()
    @State private var englishText = "Welcome to SahraSeed, let us protect the oasis together."
    @State private var translatedText = ""
    @State private var langId = "ar"
    #if canImport(Translation)
    @State private var translationConfig: TranslationSession.Configuration? = nil
    #endif

    var body: some View {
        let lang = store.targetLanguages.first { $0.id == langId } ?? store.targetLanguages[0]
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenHeader(title: AppTab.voice.pageIntroTitle, subtitle: AppTab.voice.pageIntroLine, trailingText: lang.nativeName)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(store.targetLanguages) { l in
                            TagChipView(text: "\(l.name) · \(l.nativeName)", selected: l.id == langId) {
                                langId = l.id; translatedText = store.fallbackTranslation(englishText: englishText, target: l)
                            }
                        }
                    }.padding(.horizontal, 16)
                }
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("English Source").font(.caption.bold()).foregroundStyle(OasisPalette.warmSand)
                        Spacer()
                        Button { dictation.toggle { spoken in englishText = spoken; triggerTranslation(target: lang) } } label: {
                            Label(dictation.isRecording ? "Stop Mic" : "Speak English", systemImage: dictation.isRecording ? "mic.slash.fill" : "mic.fill")
                                .font(.caption.bold()).foregroundStyle(OasisPalette.obsidian).padding(.horizontal, 12).padding(.vertical, 7).background(OasisPalette.warmSand, in: Capsule())
                        }
                    }
                    OasisTextArea(placeholder: "Speak or type in English...", text: $englishText)
                    if !dictation.errorMessage.isEmpty { Text(dictation.errorMessage).font(.caption2).foregroundStyle(Color(red: 1, green: 0.72, blue: 0.45)) }
                    GoldCTAButton(title: "Translate to \(lang.name)", icon: "character.book.closed.fill") { triggerTranslation(target: lang) }
                }.padding(14).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 10) {
                    Text("\(lang.name) Output").font(.caption.bold()).foregroundStyle(OasisPalette.warmSand)
                    Text(translatedText.isEmpty ? store.fallbackTranslation(englishText: englishText, target: lang) : translatedText).font(.system(size: 20, weight: .medium)).foregroundStyle(OasisPalette.inkLight)
                    GoldCTAButton(title: store.isSpeaking ? "Playing Aloud…" : "Speak \(lang.name) Loud", icon: "speaker.wave.3.fill") {
                        let out = translatedText.isEmpty ? store.fallbackTranslation(englishText: englishText, target: lang) : translatedText
                        store.speak(out, langCode: lang.code)
                    }
                }.padding(14).modifier(OasisGlassCard(radius: 20)).padding(.horizontal, 16)
                Spacer(minLength: 100)
            }
        }
        #if canImport(Translation)
        .translationTask(translationConfig) { session in
            if let response = try? await session.translate(englishText) { translatedText = response.targetText }
        }
        #endif
    }

    private func triggerTranslation(target: TargetLanguage) {
        translatedText = store.fallbackTranslation(englishText: englishText, target: target)
        #if canImport(Translation)
        if #available(iOS 18.0, *) {
            translationConfig = TranslationSession.Configuration(source: Locale.Language(identifier: "en"), target: Locale.Language(identifier: target.localeIdentifier))
        }
        #endif
    }
}

// MARK: - Notifications Drawer

struct OasisNotificationsDrawer: View {
    @Bindable var store: SahraSeedStore

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.opacity(0.50).ignoresSafeArea().onTapGesture { store.showNotifications = false }
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Notifications").font(.headline).foregroundStyle(OasisPalette.inkLight)
                    Spacer()
                    Button("Mark Read") { store.markAllRead() }.font(.caption.bold()).foregroundStyle(OasisPalette.warmSand)
                    Button("Done") { store.showNotifications = false }.font(.caption.bold()).foregroundStyle(OasisPalette.inkMuted)
                }
                ForEach(store.notifications) { n in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(n.title).font(.caption.bold()).foregroundStyle(OasisPalette.warmSand)
                        Text(n.body).font(.caption2).foregroundStyle(OasisPalette.inkLight)
                    }.padding(8).frame(maxWidth: .infinity, alignment: .leading).background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                }
            }.padding(18).modifier(OasisGlassCard(radius: 24)).padding(.horizontal, 16).padding(.top, 54)
        }
    }
}

#Preview {
    SahraSeedView(store: SahraSeedStore())
}
