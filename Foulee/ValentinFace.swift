import SwiftUI
import UIKit

/// Les humeurs de Valentin.
enum ValentinMood: String, CaseIterable, Sendable {
    case neutre, sourire, fache, triste
}

/// Photos et voix de Valentin, ajoutées directement dans l'appli (jamais sur GitHub) :
///   Valentin/neutre.png, sourire.png, fache.png, triste.png  (têtes détourées)
///   Valentin/main.png                                          (main, index levé — facultatif)
///   Valentin/visage.json                                       (position des yeux — facultatif)
///   Voix/*.m4a                                                 (enregistrements)
/// Sans ces fichiers, l'appli utilise un visage dessiné et la voix de l'iPhone.
enum ValentinAssets {
    static func image(_ name: String) -> UIImage? {
        guard let path = Bundle.main.path(forResource: name, ofType: "png", inDirectory: "Valentin") else { return nil }
        return UIImage(contentsOfFile: path)
    }

    /// Position des yeux dans les photos (coordonnées entre 0 et 1), pour placer les dessins au crayon.
    struct Geometry: Decodable {
        var leftEye: [Double] = [0.36, 0.47]
        var rightEye: [Double] = [0.64, 0.47]
        var eyeSpacing: Double { abs(rightEye[0] - leftEye[0]) }
    }

    static let geometry: Geometry = {
        guard let path = Bundle.main.path(forResource: "visage", ofType: "json", inDirectory: "Valentin"),
              let data = FileManager.default.contents(atPath: path),
              let decoded = try? JSONDecoder().decode(Geometry.self, from: data),
              decoded.leftEye.count == 2, decoded.rightEye.count == 2 else { return Geometry() }
        return decoded
    }()
}

/// La tête de Valentin : sa photo si elle est installée, sinon un visage dessiné.
/// Fâché : sourcils froncés au crayon. Triste : une larme dessinée.
struct ValentinFace: View {
    let mood: ValentinMood

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                if let photo = ValentinAssets.image(mood.rawValue) ?? ValentinAssets.image("neutre") {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFit()
                    overlays(geometry: ValentinAssets.geometry, side: side)
                } else {
                    CartoonFace(mood: mood)
                    overlays(geometry: ValentinAssets.Geometry(), side: side)
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityLabel(accessibilityText)
    }

    @ViewBuilder
    private func overlays(geometry: ValentinAssets.Geometry, side: CGFloat) -> some View {
        switch mood {
        case .fache:
            PencilBrows(geometry: geometry)
        case .triste:
            DrawnTear(geometry: geometry)
        default:
            EmptyView()
        }
    }

    private var accessibilityText: String {
        switch mood {
        case .neutre: return "Valentin, l'air sérieux"
        case .sourire: return "Valentin qui sourit"
        case .fache: return "Valentin fâché, les sourcils froncés"
        case .triste: return "Valentin avec une larme"
        }
    }
}

// MARK: - Dessins au crayon

private let graphite = Color(red: 0.22, green: 0.22, blue: 0.24)

/// Sourcils froncés dessinés au crayon : plusieurs traits légèrement décalés, comme à la main.
struct PencilBrows: View {
    let geometry: ValentinAssets.Geometry

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            let spacing = geometry.eyeSpacing
            for (eye, side) in [(geometry.leftEye, 1.0), (geometry.rightEye, -1.0)] {
                let ex = eye[0] * w, ey = eye[1] * h
                let half = spacing * 0.42 * w
                // Extérieur plus haut, intérieur plus bas : l'air fâché
                let outer = CGPoint(x: ex - side * half, y: ey - spacing * 0.42 * h)
                let inner = CGPoint(x: ex + side * half * 0.85, y: ey - spacing * 0.17 * h)
                for pass in 0..<6 {
                    let j = Double(pass)
                    var path = Path()
                    let dy = (j - 2.5) * 1.6
                    path.move(to: CGPoint(x: outer.x + sin(j * 1.7) * 2, y: outer.y + dy))
                    path.addQuadCurve(to: CGPoint(x: inner.x + cos(j * 2.3) * 2, y: inner.y + dy * 0.7),
                                      control: CGPoint(x: (outer.x + inner.x) / 2, y: outer.y + dy - 4))
                    context.stroke(path, with: .color(graphite.opacity(0.55 + 0.07 * j)),
                                   style: StrokeStyle(lineWidth: max(2, w * 0.012), lineCap: .round))
                }
            }
            // Petits traits de colère entre les sourcils
            let mid = CGPoint(x: (geometry.leftEye[0] + geometry.rightEye[0]) / 2 * w,
                              y: (geometry.leftEye[1] - spacing * 0.33) * h)
            for k in [-1.0, 1.0] {
                var path = Path()
                path.move(to: CGPoint(x: mid.x + k * w * 0.012, y: mid.y - h * 0.03))
                path.addLine(to: CGPoint(x: mid.x + k * w * 0.006, y: mid.y + h * 0.012))
                context.stroke(path, with: .color(graphite.opacity(0.7)),
                               style: StrokeStyle(lineWidth: max(1.5, w * 0.008), lineCap: .round))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Une larme bleue dessinée sous l'œil droit, avec sa petite trace.
struct DrawnTear: View {
    let geometry: ValentinAssets.Geometry

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            let eye = geometry.rightEye
            let spacing = geometry.eyeSpacing
            let top = CGPoint(x: eye[0] * w + spacing * 0.05 * w, y: eye[1] * h + spacing * 0.18 * h)
            let r = spacing * 0.11 * w

            // Trace humide
            var trail = Path()
            trail.move(to: top)
            trail.addQuadCurve(to: CGPoint(x: top.x - r * 0.2, y: top.y + r * 2.2),
                               control: CGPoint(x: top.x + r * 0.3, y: top.y + r * 1.2))
            context.stroke(trail, with: .color(Color(red: 0.45, green: 0.7, blue: 0.95).opacity(0.6)),
                           style: StrokeStyle(lineWidth: r * 0.45, lineCap: .round))

            // Goutte
            let c = CGPoint(x: top.x - r * 0.2, y: top.y + r * 3.0)
            var drop = Path()
            drop.move(to: CGPoint(x: c.x, y: c.y - r * 1.9))
            drop.addQuadCurve(to: CGPoint(x: c.x + r, y: c.y),
                              control: CGPoint(x: c.x + r * 0.9, y: c.y - r * 0.9))
            drop.addArc(center: c, radius: r, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
            drop.addQuadCurve(to: CGPoint(x: c.x, y: c.y - r * 1.9),
                              control: CGPoint(x: c.x - r * 0.9, y: c.y - r * 0.9))
            context.fill(drop, with: .linearGradient(Gradient(colors: [Color(red: 0.6, green: 0.85, blue: 1),
                                                                         Color(red: 0.2, green: 0.55, blue: 0.95)]),
                                                     startPoint: CGPoint(x: c.x, y: c.y - r * 2),
                                                     endPoint: CGPoint(x: c.x, y: c.y + r)))
            context.stroke(drop, with: .color(Color(red: 0.1, green: 0.35, blue: 0.7).opacity(0.7)),
                           lineWidth: max(1.2, r * 0.12))
            // Reflet
            let shine = Path(ellipseIn: CGRect(x: c.x - r * 0.45, y: c.y - r * 0.55, width: r * 0.3, height: r * 0.45))
            context.fill(shine, with: .color(.white.opacity(0.85)))
        }
        .allowsHitTesting(false)
    }
}

/// Main qui secoue l'index : « non, non, non ».
struct WaggingFinger: View {
    @State private var wag = false

    var body: some View {
        Group {
            if let hand = ValentinAssets.image("main") {
                Image(uiImage: hand)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "hand.point.up.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color(red: 0.96, green: 0.80, blue: 0.66))
                    .overlay {
                        Image(systemName: "hand.point.up")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(Color(red: 0.55, green: 0.38, blue: 0.27))
                    }
                    .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
            }
        }
        .rotationEffect(.degrees(wag ? 18 : -18), anchor: .bottom)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.28).repeatForever(autoreverses: true)) {
                wag = true
            }
        }
        .accessibilityLabel("Un index levé qui fait non")
    }
}

// MARK: - Visage dessiné provisoire

/// Visage dessiné, utilisé tant que les photos de Valentin ne sont pas installées.
struct CartoonFace: View {
    let mood: ValentinMood

    private let skin = Color(red: 0.96, green: 0.80, blue: 0.66)
    private let skinShadow = Color(red: 0.88, green: 0.68, blue: 0.54)
    private let hair = Color(red: 0.30, green: 0.20, blue: 0.13)
    private let ink = Color(red: 0.20, green: 0.14, blue: 0.11)

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            func rect(_ x: Double, _ y: Double, _ rw: Double, _ rh: Double) -> CGRect {
                CGRect(x: x * w, y: y * h, width: rw * w, height: rh * h)
            }
            func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x * w, y: y * h) }
            let line = max(2, w * 0.012)

            // Cou
            context.fill(Path(rect(0.40, 0.74, 0.20, 0.22)), with: .color(skinShadow))
            // Cheveux arrière
            context.fill(Path(ellipseIn: rect(0.19, 0.08, 0.62, 0.58)), with: .color(hair))
            // Oreilles
            for x in [0.17, 0.73] {
                context.fill(Path(ellipseIn: rect(x, 0.42, 0.10, 0.16)), with: .color(skin))
                context.stroke(Path(ellipseIn: rect(x, 0.42, 0.10, 0.16)), with: .color(skinShadow), lineWidth: line)
            }
            // Visage
            let face = Path(ellipseIn: rect(0.22, 0.16, 0.56, 0.66))
            context.fill(face, with: .color(skin))
            context.stroke(face, with: .color(skinShadow), lineWidth: line)
            // Mèche
            var fringe = Path()
            fringe.move(to: pt(0.21, 0.36))
            fringe.addQuadCurve(to: pt(0.50, 0.17), control: pt(0.24, 0.12))
            fringe.addQuadCurve(to: pt(0.79, 0.36), control: pt(0.80, 0.14))
            fringe.addQuadCurve(to: pt(0.58, 0.26), control: pt(0.70, 0.25))
            fringe.addQuadCurve(to: pt(0.36, 0.30), control: pt(0.46, 0.33))
            fringe.addQuadCurve(to: pt(0.21, 0.36), control: pt(0.27, 0.29))
            context.fill(fringe, with: .color(hair))

            // Yeux
            let pupilDrop = mood == .triste ? 0.012 : 0.0
            for x in [0.36, 0.64] {
                if mood == .sourire {
                    var happy = Path()
                    happy.move(to: pt(x - 0.055, 0.48))
                    happy.addQuadCurve(to: pt(x + 0.055, 0.48), control: pt(x, 0.43))
                    context.stroke(happy, with: .color(ink), style: StrokeStyle(lineWidth: line * 1.5, lineCap: .round))
                } else {
                    context.fill(Path(ellipseIn: rect(x - 0.055, 0.44, 0.11, 0.07)), with: .color(.white))
                    context.fill(Path(ellipseIn: rect(x - 0.022, 0.452 + pupilDrop, 0.044, 0.048)), with: .color(ink))
                    context.fill(Path(ellipseIn: rect(x - 0.008, 0.458 + pupilDrop, 0.014, 0.014)), with: .color(.white))
                }
            }

            // Sourcils (les sourcils fâchés sont redessinés au crayon par-dessus)
            for (x, side) in [(0.36, 1.0), (0.64, -1.0)] where mood != .fache {
                var brow = Path()
                switch mood {
                case .triste:
                    brow.move(to: pt(x - side * 0.06, 0.40))
                    brow.addQuadCurve(to: pt(x + side * 0.05, 0.37), control: pt(x, 0.38))
                case .sourire:
                    brow.move(to: pt(x - 0.06, 0.39))
                    brow.addQuadCurve(to: pt(x + 0.06, 0.39), control: pt(x, 0.35))
                default:
                    brow.move(to: pt(x - 0.06, 0.40))
                    brow.addQuadCurve(to: pt(x + 0.06, 0.40), control: pt(x, 0.38))
                }
                context.stroke(brow, with: .color(hair), style: StrokeStyle(lineWidth: line * 1.8, lineCap: .round))
            }

            // Nez
            var nose = Path()
            nose.move(to: pt(0.50, 0.50))
            nose.addQuadCurve(to: pt(0.48, 0.60), control: pt(0.52, 0.57))
            nose.addQuadCurve(to: pt(0.53, 0.60), control: pt(0.50, 0.62))
            context.stroke(nose, with: .color(skinShadow), style: StrokeStyle(lineWidth: line, lineCap: .round))

            // Joues
            if mood == .sourire {
                for x in [0.31, 0.69] {
                    context.fill(Path(ellipseIn: rect(x - 0.05, 0.57, 0.10, 0.05)),
                                 with: .color(Color(red: 1, green: 0.55, blue: 0.5).opacity(0.35)))
                }
            }

            // Bouche
            var mouth = Path()
            switch mood {
            case .sourire:
                mouth.move(to: pt(0.38, 0.66))
                mouth.addQuadCurve(to: pt(0.62, 0.66), control: pt(0.50, 0.66))
                mouth.addQuadCurve(to: pt(0.38, 0.66), control: pt(0.50, 0.80))
                context.fill(mouth, with: .color(Color(red: 0.55, green: 0.15, blue: 0.15)))
                var teeth = Path()
                teeth.move(to: pt(0.40, 0.665))
                teeth.addQuadCurve(to: pt(0.60, 0.665), control: pt(0.50, 0.68))
                teeth.addLine(to: pt(0.58, 0.685))
                teeth.addQuadCurve(to: pt(0.42, 0.685), control: pt(0.50, 0.70))
                teeth.closeSubpath()
                context.fill(teeth, with: .color(.white))
            case .fache:
                mouth.move(to: pt(0.41, 0.71))
                mouth.addQuadCurve(to: pt(0.59, 0.71), control: pt(0.50, 0.65))
                context.stroke(mouth, with: .color(ink), style: StrokeStyle(lineWidth: line * 1.6, lineCap: .round))
            case .triste:
                mouth.move(to: pt(0.43, 0.71))
                mouth.addQuadCurve(to: pt(0.57, 0.71), control: pt(0.50, 0.67))
                context.stroke(mouth, with: .color(ink), style: StrokeStyle(lineWidth: line * 1.4, lineCap: .round))
            case .neutre:
                mouth.move(to: pt(0.43, 0.69))
                mouth.addLine(to: pt(0.57, 0.69))
                context.stroke(mouth, with: .color(ink), style: StrokeStyle(lineWidth: line * 1.4, lineCap: .round))
            }
        }
    }
}
