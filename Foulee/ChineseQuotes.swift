import SwiftUI

/// Figures chinoises historiques. Aucune photo n'existe d'elles : on les dessine à l'encre.
enum SageFigure: Sendable {
    case confucius, laozi, mencius, xunzi, zhugeLiang, hanFei, sunzi
    /// Pas de personne : un rouleau calligraphié (texte ancien ou proverbe)
    case scroll(characters: String)

    var chineseName: String {
        switch self {
        case .confucius: return "孔子"
        case .laozi: return "老子"
        case .mencius: return "孟子"
        case .xunzi: return "荀子"
        case .zhugeLiang: return "诸葛亮"
        case .hanFei: return "韩非子"
        case .sunzi: return "孙子"
        case .scroll(let characters): return characters
        }
    }
}

struct ChineseQuote: Identifiable, Sendable {
    let id: Int
    let author: String
    let figure: SageFigure
    let french: String
    let chinese: String
    let source: String
}

enum ChineseQuotes {
    static let all: [ChineseQuote] = [
        ChineseQuote(id: 1, author: "Confucius", figure: .confucius,
                     french: "« Qui veut aller vite n'arrive pas. »",
                     chinese: "欲速则不达",
                     source: "Entretiens, livre XIII, 17"),
        ChineseQuote(id: 2, author: "Laozi", figure: .laozi,
                     french: "« Un voyage de mille lieues commence par un premier pas. »",
                     chinese: "千里之行，始于足下",
                     source: "Dao De Jing, chapitre 64"),
        ChineseQuote(id: 3, author: "Laozi", figure: .laozi,
                     french: "« Un vent violent ne dure pas toute la matinée, une averse ne dure pas toute la journée. »",
                     chinese: "飘风不终朝，骤雨不终日",
                     source: "Dao De Jing, chapitre 23"),
        ChineseQuote(id: 4, author: "Mencius", figure: .mencius,
                     french: "Un paysan tirait sur ses pousses pour les aider à grandir plus vite. Le lendemain, elles étaient toutes fanées.",
                     chinese: "揠苗助长",
                     source: "Mencius, livre II"),
        ChineseQuote(id: 5, author: "Proverbe chinois", figure: .scroll(characters: "伤筋动骨"),
                     french: "« Une blessure aux tendons et aux os demande cent jours. »",
                     chinese: "伤筋动骨一百天",
                     source: "Proverbe traditionnel"),
        ChineseQuote(id: 6, author: "Laozi", figure: .laozi,
                     french: "« Qui sait s'arrêter ne court pas de danger : il peut durer longtemps. »",
                     chinese: "知止不殆，可以长久",
                     source: "Dao De Jing, chapitre 44"),
        ChineseQuote(id: 7, author: "Laozi", figure: .laozi,
                     french: "« Qui se dresse sur la pointe des pieds ne tient pas debout ; qui allonge trop ses enjambées ne peut pas marcher. »",
                     chinese: "企者不立，跨者不行",
                     source: "Dao De Jing, chapitre 24"),
        ChineseQuote(id: 8, author: "Laozi", figure: .laozi,
                     french: "« Se connaître soi-même, c'est la clairvoyance. »",
                     chinese: "自知者明",
                     source: "Dao De Jing, chapitre 33"),
        ChineseQuote(id: 9, author: "Confucius", figure: .confucius,
                     french: "« Qui ne voit pas loin aura bientôt des soucis. »",
                     chinese: "人无远虑，必有近忧",
                     source: "Entretiens, livre XV, 12"),
        ChineseQuote(id: 10, author: "Xunzi", figure: .xunzi,
                     french: "« Sans accumuler les petits pas, on n'atteint pas mille lieues. »",
                     chinese: "不积跬步，无以至千里",
                     source: "Exhortation à l'étude"),
        ChineseQuote(id: 11, author: "Zhuge Liang", figure: .zhugeLiang,
                     french: "« Sans sérénité, on ne va pas loin. »",
                     chinese: "非宁静无以致远",
                     source: "Lettre de mise en garde à son fils, IIIᵉ siècle"),
        ChineseQuote(id: 12, author: "Huainanzi", figure: .scroll(characters: "塞翁失马"),
                     french: "« Le vieil homme de la frontière perd son cheval : qui sait si ce n'est pas une chance ? »",
                     chinese: "塞翁失马，焉知非福",
                     source: "Huainanzi, IIᵉ siècle av. J.-C."),
        ChineseQuote(id: 13, author: "Proverbe chinois", figure: .scroll(characters: "青山"),
                     french: "« Tant que la montagne reste verte, on ne manquera jamais de bois. »",
                     chinese: "留得青山在，不怕没柴烧",
                     source: "Recueilli par Ling Mengchu, XVIIᵉ siècle"),
        ChineseQuote(id: 14, author: "Proverbe chinois", figure: .scroll(characters: "抽丝"),
                     french: "« La maladie arrive comme une montagne qui s'écroule, elle s'en va comme un fil de soie qu'on dévide. »",
                     chinese: "病来如山倒，病去如抽丝",
                     source: "Proverbe traditionnel"),
        ChineseQuote(id: 15, author: "Dicton de la médecine chinoise", figure: .scroll(characters: "七分养"),
                     french: "« Trois parts de soins, sept parts de repos. »",
                     chinese: "三分治，七分养",
                     source: "Dicton traditionnel"),
        ChineseQuote(id: 16, author: "Proverbe chinois", figure: .scroll(characters: "磨刀"),
                     french: "« Aiguiser la hache ne fait pas perdre de temps pour couper le bois. »",
                     chinese: "磨刀不误砍柴工",
                     source: "Proverbe traditionnel"),
        ChineseQuote(id: 17, author: "Proverbe chinois", figure: .scroll(characters: "退一步"),
                     french: "« Recule d'un pas : la mer s'élargit et le ciel s'ouvre. »",
                     chinese: "退一步海阔天空",
                     source: "Proverbe traditionnel"),
        ChineseQuote(id: 18, author: "Proverbe chinois", figure: .scroll(characters: "冰冻三尺"),
                     french: "« Trois pieds de glace ne se forment pas en un seul jour de froid. »",
                     chinese: "冰冻三尺，非一日之寒",
                     source: "Proverbe traditionnel"),
        ChineseQuote(id: 19, author: "Han Feizi", figure: .hanFei,
                     french: "« Une digue de mille toises s'effondre à cause d'un trou de fourmis. »",
                     chinese: "千丈之堤，以蝼蚁之穴溃",
                     source: "Han Feizi, chapitre « Yu Lao », IIIᵉ siècle av. J.-C."),
        ChineseQuote(id: 20, author: "Han Feizi", figure: .hanFei,
                     french: "Le médecin Bian Que prévint le duc Huan : « Vous avez un petit mal ; sans soins, il va s'aggraver. » Le duc ne l'écouta pas, trois fois de suite… et le regretta amèrement.",
                     chinese: "扁鹊见蔡桓公",
                     source: "Han Feizi, chapitre « Yu Lao »"),
        ChineseQuote(id: 21, author: "Confucius", figure: .confucius,
                     french: "« Qui ne sait pas patienter dans les petites choses compromet les grands projets. »",
                     chinese: "小不忍则乱大谋",
                     source: "Entretiens, livre XV, 27"),
        ChineseQuote(id: 22, author: "Yi Jing", figure: .scroll(characters: "待时"),
                     french: "« Le sage garde ses outils sur lui et attend le bon moment pour agir. »",
                     chinese: "君子藏器于身，待时而动",
                     source: "Yi Jing, Grand commentaire (Xici), partie II"),
        ChineseQuote(id: 23, author: "Laozi", figure: .laozi,
                     french: "« Le calme est le maître de l'agitation. »",
                     chinese: "静为躁君",
                     source: "Dao De Jing, chapitre 26"),
        ChineseQuote(id: 24, author: "Laozi", figure: .laozi,
                     french: "« Le souple et le faible l'emportent sur le dur et le fort. »",
                     chinese: "柔弱胜刚强",
                     source: "Dao De Jing, chapitre 36"),
        ChineseQuote(id: 25, author: "Sunzi", figure: .sunzi,
                     french: "« Les bons guerriers se rendaient d'abord invincibles, puis attendaient que l'ennemi devienne vulnérable. »",
                     chinese: "先为不可胜，以待敌之可胜",
                     source: "L'Art de la guerre, chapitre 4"),
        ChineseQuote(id: 26, author: "Livre des Han postérieurs", figure: .scroll(characters: "桑榆"),
                     french: "« Ce qu'on perd au soleil levant, on le regagne au soleil couchant. »",
                     chinese: "失之东隅，收之桑榆",
                     source: "Hou Hanshu, biographie de Feng Yi, Vᵉ siècle"),
        ChineseQuote(id: 27, author: "Proverbe chinois", figure: .scroll(characters: "来日方长"),
                     french: "« Les jours à venir sont nombreux. »",
                     chinese: "来日方长",
                     source: "Proverbe traditionnel"),
        ChineseQuote(id: 28, author: "Proverbe chinois", figure: .scroll(characters: "好事多磨"),
                     french: "« Les belles choses passent par bien des épreuves. »",
                     chinese: "好事多磨",
                     source: "Proverbe traditionnel"),
    ]

    /// Une citation au hasard, différente de la précédente.
    static func random() -> ChineseQuote {
        let last = UserDefaults.standard.integer(forKey: "lastQuote")
        let choices = all.filter { $0.id != last }
        let quote = choices.randomElement() ?? all[0]
        UserDefaults.standard.set(quote.id, forKey: "lastQuote")
        return quote
    }
}

// MARK: - Portrait à l'encre

private let ink = Color(red: 0.10, green: 0.09, blue: 0.08)
let ricePaper = Color(red: 0.96, green: 0.93, blue: 0.86)
let sealRed = Color(red: 0.72, green: 0.13, blue: 0.11)

/// Portrait dessiné façon encre de Chine (pas une reproduction d'une œuvre existante).
struct InkPortrait: View {
    let figure: SageFigure

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            switch figure {
            case .scroll(let characters):
                HangingScroll(characters: characters)
            default:
                Canvas { context, size in
                    drawSage(context: &context, size: size)
                }
            }
            if !isScroll {
                Seal(text: figure.chineseName)
                    .padding(6)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    /// Le rouleau porte déjà ses caractères : pas de sceau en plus.
    private var isScroll: Bool {
        if case .scroll = figure { return true }
        return false
    }

    private struct Style {
        var beardLength: Double
        var whiteBeard: Bool
        var hat: Hat
        enum Hat { case cap, bald, scarf, crown }
    }

    private var style: Style {
        switch figure {
        case .confucius: return Style(beardLength: 0.30, whiteBeard: false, hat: .cap)
        case .laozi: return Style(beardLength: 0.36, whiteBeard: true, hat: .bald)
        case .mencius: return Style(beardLength: 0.22, whiteBeard: false, hat: .crown)
        case .xunzi: return Style(beardLength: 0.18, whiteBeard: false, hat: .cap)
        case .zhugeLiang: return Style(beardLength: 0.10, whiteBeard: false, hat: .scarf)
        case .hanFei: return Style(beardLength: 0.12, whiteBeard: false, hat: .cap)
        case .sunzi: return Style(beardLength: 0.28, whiteBeard: false, hat: .crown)
        case .scroll: return Style(beardLength: 0, whiteBeard: false, hat: .bald)
        }
    }

    private func drawSage(context: inout GraphicsContext, size: CGSize) {
        let w = size.width, h = size.height
        func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x * w, y: y * h) }
        func brush(_ path: Path, _ width: Double, _ opacity: Double = 0.9) {
            context.stroke(path, with: .color(ink.opacity(opacity)),
                           style: StrokeStyle(lineWidth: width * w / 200, lineCap: .round, lineJoin: .round))
        }
        let s = style

        // Lavis d'encre en fond
        var wash = context
        wash.addFilter(.blur(radius: w * 0.06))
        wash.fill(Path(ellipseIn: CGRect(x: 0.12 * w, y: 0.10 * h, width: 0.76 * w, height: 0.80 * h)),
                  with: .color(ink.opacity(0.07)))

        // Robe : épaules et col croisé
        var robe = Path()
        robe.move(to: pt(0.08, 1.0))
        robe.addQuadCurve(to: pt(0.36, 0.70), control: pt(0.12, 0.74))
        robe.move(to: pt(0.92, 1.0))
        robe.addQuadCurve(to: pt(0.64, 0.70), control: pt(0.88, 0.74))
        brush(robe, 5)
        var collar = Path()
        collar.move(to: pt(0.36, 0.70))
        collar.addLine(to: pt(0.60, 1.0))
        collar.move(to: pt(0.64, 0.70))
        collar.addLine(to: pt(0.44, 0.92))
        brush(collar, 3.5)

        // Tête
        let head = Path(ellipseIn: CGRect(x: 0.33 * w, y: 0.22 * h, width: 0.34 * w, height: 0.42 * h))
        context.fill(head, with: .color(ricePaper))
        brush(head, 3)

        // Oreilles
        for (x, dir) in [(0.33, -1.0), (0.67, 1.0)] {
            var ear = Path()
            ear.move(to: pt(x, 0.40))
            ear.addQuadCurve(to: pt(x, 0.50), control: pt(x + dir * 0.04, 0.44))
            brush(ear, 2)
        }

        // Coiffe
        switch s.hat {
        case .cap:
            var cap = Path()
            cap.move(to: pt(0.34, 0.33))
            cap.addQuadCurve(to: pt(0.66, 0.33), control: pt(0.50, 0.14))
            cap.addLine(to: pt(0.62, 0.20))
            cap.addLine(to: pt(0.38, 0.20))
            cap.closeSubpath()
            context.fill(cap, with: .color(ink.opacity(0.85)))
        case .crown:
            var hair = Path()
            hair.move(to: pt(0.34, 0.34))
            hair.addQuadCurve(to: pt(0.66, 0.34), control: pt(0.50, 0.16))
            context.fill(hair, with: .color(ink.opacity(0.8)))
            context.fill(Path(roundedRect: CGRect(x: 0.45 * w, y: 0.15 * h, width: 0.10 * w, height: 0.09 * h),
                              cornerRadius: 0.02 * w), with: .color(ink.opacity(0.9)))
            var pin = Path()
            pin.move(to: pt(0.40, 0.19))
            pin.addLine(to: pt(0.60, 0.19))
            brush(pin, 2)
        case .scarf:
            var scarf = Path()
            scarf.move(to: pt(0.33, 0.35))
            scarf.addQuadCurve(to: pt(0.67, 0.35), control: pt(0.50, 0.12))
            scarf.addQuadCurve(to: pt(0.33, 0.35), control: pt(0.50, 0.27))
            context.fill(scarf, with: .color(ink.opacity(0.55)))
            var ribbon = Path()
            ribbon.move(to: pt(0.66, 0.30))
            ribbon.addQuadCurve(to: pt(0.76, 0.56), control: pt(0.80, 0.40))
            brush(ribbon, 2.5, 0.6)
        case .bald:
            var wrinkle = Path()
            wrinkle.move(to: pt(0.43, 0.30))
            wrinkle.addQuadCurve(to: pt(0.57, 0.30), control: pt(0.50, 0.28))
            wrinkle.move(to: pt(0.44, 0.33))
            wrinkle.addQuadCurve(to: pt(0.56, 0.33), control: pt(0.50, 0.31))
            brush(wrinkle, 1.2, 0.5)
        }

        // Sourcils et yeux mi-clos, sereins
        for (x, dir) in [(0.43, -1.0), (0.57, 1.0)] {
            var brow = Path()
            brow.move(to: pt(x - dir * 0.03, 0.375))
            brow.addQuadCurve(to: pt(x + dir * 0.05, 0.39), control: pt(x + dir * 0.01, 0.36))
            brush(brow, s.whiteBeard ? 1.5 : 2.5, s.whiteBeard ? 0.45 : 0.9)
            var eye = Path()
            eye.move(to: pt(x - 0.03, 0.42))
            eye.addQuadCurve(to: pt(x + 0.03, 0.42), control: pt(x, 0.435))
            brush(eye, 2)
        }

        // Nez
        var nose = Path()
        nose.move(to: pt(0.50, 0.43))
        nose.addQuadCurve(to: pt(0.48, 0.50), control: pt(0.505, 0.47))
        nose.addQuadCurve(to: pt(0.525, 0.505), control: pt(0.50, 0.515))
        brush(nose, 1.6)

        // Moustache
        let beardOpacity = s.whiteBeard ? 0.45 : 0.9
        for dir in [-1.0, 1.0] {
            var moustache = Path()
            moustache.move(to: pt(0.50, 0.535))
            moustache.addQuadCurve(to: pt(0.50 + dir * 0.10, 0.60), control: pt(0.50 + dir * 0.07, 0.53))
            brush(moustache, 2.2, beardOpacity)
        }

        // Barbe : traits fins qui descendent
        if s.beardLength > 0 {
            for i in 0..<9 {
                let t = Double(i) / 8
                let x0 = 0.44 + 0.12 * t
                var strand = Path()
                strand.move(to: pt(x0, 0.59))
                let endX = 0.50 + (t - 0.5) * 0.06
                strand.addQuadCurve(to: pt(endX, 0.59 + s.beardLength * (0.8 + 0.2 * sin(t * 6))),
                                    control: pt(x0 + (t - 0.5) * 0.05, 0.59 + s.beardLength * 0.5))
                brush(strand, 1.3, beardOpacity)
            }
        }
    }
}

/// Rouleau suspendu avec quelques caractères calligraphiés.
private struct HangingScroll: View {
    let characters: String

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                RoundedRectangle(cornerRadius: w * 0.02)
                    .fill(Color(red: 0.55, green: 0.42, blue: 0.30))
                    .frame(width: w * 0.48, height: w * 0.88)
                Rectangle()
                    .fill(ricePaper)
                    .frame(width: w * 0.38, height: w * 0.74)
                    .overlay(
                        VStack(spacing: w * 0.01) {
                            ForEach(Array(characters.enumerated()), id: \.offset) { _, ch in
                                Text(String(ch))
                                    .font(.system(size: w * 0.13, weight: .heavy, design: .serif))
                                    .foregroundStyle(ink.opacity(0.88))
                            }
                        }
                    )
                ForEach([-1.0, 1.0], id: \.self) { side in
                    Capsule()
                        .fill(Color(red: 0.35, green: 0.25, blue: 0.18))
                        .frame(width: w * 0.56, height: w * 0.04)
                        .offset(y: side * w * 0.45)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

/// Sceau rouge avec le nom en caractères chinois.
private struct Seal: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 15, weight: .bold, design: .serif))
            .foregroundStyle(ricePaper)
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .background(sealRed, in: RoundedRectangle(cornerRadius: 4))
            .rotationEffect(.degrees(-4))
    }
}

#if DEBUG
/// Captures du simulateur : tous les portraits et les quatre têtes de Valentin d'un coup.
struct PortraitGallery: View {
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                ForEach(Array([SageFigure.confucius, .laozi, .mencius, .xunzi, .zhugeLiang, .hanFei, .sunzi,
                               .scroll(characters: "七分养")].enumerated()), id: \.offset) { _, figure in
                    InkPortrait(figure: figure)
                        .background(ricePaper, in: RoundedRectangle(cornerRadius: 12))
                }
                ForEach(ValentinMood.allCases, id: \.self) { mood in
                    ValentinFace(mood: mood)
                        .background(Color.orange.opacity(0.12), in: Circle())
                }
            }
            .padding()
            .padding(.top, 40)
        }
        .background(Color(.systemBackground))
    }
}
#endif
