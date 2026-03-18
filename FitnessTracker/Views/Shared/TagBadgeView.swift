import SwiftUI

typealias MuscleGroup = WorkoutType

struct MuscleIcon: View {
    let group: MuscleGroup
    var size: CGFloat = 60

    private let designSize: CGFloat = 60
    private let baseFill = Color(uiColor: .systemGray5)
    private let baseStroke = Color(uiColor: .systemGray3)
    private let accent = Color.accentColor

    var body: some View {
        GeometryReader { proxy in
            let frame = CGRect(origin: .zero, size: proxy.size)
            let lineWidth = max(0.9, min(proxy.size.width, proxy.size.height) / designSize)
            let basePaths = basePaths(in: frame)
            let highlightPaths = highlightPaths(in: frame)

            ZStack {
                ForEach(Array(basePaths.indices), id: \.self) { index in
                    basePaths[index]
                        .fill(baseFill)
                    basePaths[index]
                        .stroke(baseStroke, lineWidth: lineWidth)
                }

                ForEach(Array(highlightPaths.indices), id: \.self) { index in
                    highlightPaths[index]
                        .fill(accent)
                    highlightPaths[index]
                        .stroke(accent, lineWidth: lineWidth)
                }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func basePaths(in frame: CGRect) -> [Path] {
        switch group {
        case .push, .chest, .abs:
            return [frontTorso(in: frame)]
        case .pull, .back:
            return [backTorso(in: frame)]
        case .legs:
            return [legsSilhouette(in: frame)]
        case .shoulders:
            return [upperTorsoWithArms(in: frame)]
        case .arms:
            return [flexedArm(in: frame)]
        }
    }

    private func highlightPaths(in frame: CGRect) -> [Path] {
        switch group {
        case .push, .chest:
            return chestHighlights(in: frame)
        case .pull:
            return latHighlights(in: frame)
        case .legs:
            return thighHighlights(in: frame)
        case .back:
            return latHighlights(in: frame) + [trapeziusHighlight(in: frame)]
        case .shoulders:
            return deltoidHighlights(in: frame)
        case .arms:
            return [bicepHighlight(in: frame)]
        case .abs:
            return absHighlights(in: frame)
        }
    }

    private func point(_ x: CGFloat, _ y: CGFloat, in frame: CGRect) -> CGPoint {
        CGPoint(
            x: frame.minX + (x / designSize) * frame.width,
            y: frame.minY + (y / designSize) * frame.height
        )
    }

    private func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, in frame: CGRect) -> CGRect {
        CGRect(
            x: frame.minX + (x / designSize) * frame.width,
            y: frame.minY + (y / designSize) * frame.height,
            width: (width / designSize) * frame.width,
            height: (height / designSize) * frame.height
        )
    }

    private func scaled(_ value: CGFloat, in frame: CGRect) -> CGFloat {
        value * min(frame.width, frame.height) / designSize
    }

    private func roundedRectPath(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, cornerRadius: CGFloat = 2, in frame: CGRect) -> Path {
        var path = Path()
        path.addRoundedRect(
            in: rect(x, y, width, height, in: frame),
            cornerSize: CGSize(
                width: scaled(cornerRadius, in: frame),
                height: scaled(cornerRadius, in: frame)
            )
        )
        return path
    }

    private func frontTorso(in frame: CGRect) -> Path {
        var path = Path()
        path.move(to: point(18, 12, in: frame))
        path.addQuadCurve(to: point(24, 8, in: frame), control: point(19, 8, in: frame))
        path.addLine(to: point(27, 6, in: frame))
        path.addQuadCurve(to: point(33, 6, in: frame), control: point(30, 4, in: frame))
        path.addLine(to: point(36, 8, in: frame))
        path.addQuadCurve(to: point(42, 12, in: frame), control: point(41, 8, in: frame))
        path.addQuadCurve(to: point(46, 25, in: frame), control: point(46, 18, in: frame))
        path.addQuadCurve(to: point(41, 48, in: frame), control: point(46, 39, in: frame))
        path.addLine(to: point(34, 54, in: frame))
        path.addQuadCurve(to: point(26, 54, in: frame), control: point(30, 56, in: frame))
        path.addLine(to: point(19, 48, in: frame))
        path.addQuadCurve(to: point(14, 25, in: frame), control: point(14, 39, in: frame))
        path.addQuadCurve(to: point(18, 12, in: frame), control: point(14, 18, in: frame))
        path.closeSubpath()
        return path
    }

    private func backTorso(in frame: CGRect) -> Path {
        var path = Path()
        path.move(to: point(16, 13, in: frame))
        path.addQuadCurve(to: point(24, 8, in: frame), control: point(18, 8, in: frame))
        path.addLine(to: point(28, 6, in: frame))
        path.addQuadCurve(to: point(32, 6, in: frame), control: point(30, 5, in: frame))
        path.addLine(to: point(36, 8, in: frame))
        path.addQuadCurve(to: point(44, 13, in: frame), control: point(42, 8, in: frame))
        path.addQuadCurve(to: point(47, 24, in: frame), control: point(47, 18, in: frame))
        path.addQuadCurve(to: point(40, 49, in: frame), control: point(47, 40, in: frame))
        path.addLine(to: point(33, 54, in: frame))
        path.addQuadCurve(to: point(27, 54, in: frame), control: point(30, 55, in: frame))
        path.addLine(to: point(20, 49, in: frame))
        path.addQuadCurve(to: point(13, 24, in: frame), control: point(13, 40, in: frame))
        path.addQuadCurve(to: point(16, 13, in: frame), control: point(13, 18, in: frame))
        path.closeSubpath()
        return path
    }

    private func legsSilhouette(in frame: CGRect) -> Path {
        var path = Path()
        path.move(to: point(23, 8, in: frame))
        path.addLine(to: point(37, 8, in: frame))
        path.addQuadCurve(to: point(39, 14, in: frame), control: point(39, 10, in: frame))
        path.addLine(to: point(36.5, 26, in: frame))
        path.addLine(to: point(39.5, 52, in: frame))
        path.addQuadCurve(to: point(35, 55, in: frame), control: point(39.5, 55, in: frame))
        path.addLine(to: point(31, 30, in: frame))
        path.addLine(to: point(29, 30, in: frame))
        path.addLine(to: point(24.5, 55, in: frame))
        path.addQuadCurve(to: point(20, 52, in: frame), control: point(20, 55, in: frame))
        path.addLine(to: point(23.5, 26, in: frame))
        path.addLine(to: point(21, 14, in: frame))
        path.addQuadCurve(to: point(23, 8, in: frame), control: point(21, 10, in: frame))
        path.closeSubpath()
        return path
    }

    private func upperTorsoWithArms(in frame: CGRect) -> Path {
        var path = Path()
        path.move(to: point(15, 22, in: frame))
        path.addQuadCurve(to: point(22, 11, in: frame), control: point(16, 13, in: frame))
        path.addLine(to: point(26, 10, in: frame))
        path.addLine(to: point(28, 7, in: frame))
        path.addLine(to: point(32, 7, in: frame))
        path.addLine(to: point(34, 10, in: frame))
        path.addLine(to: point(38, 11, in: frame))
        path.addQuadCurve(to: point(45, 22, in: frame), control: point(44, 13, in: frame))
        path.addLine(to: point(47, 29, in: frame))
        path.addQuadCurve(to: point(43, 35, in: frame), control: point(47, 34, in: frame))
        path.addLine(to: point(39, 35, in: frame))
        path.addQuadCurve(to: point(36, 29, in: frame), control: point(37, 34, in: frame))
        path.addLine(to: point(34, 21, in: frame))
        path.addLine(to: point(26, 21, in: frame))
        path.addLine(to: point(24, 29, in: frame))
        path.addQuadCurve(to: point(21, 35, in: frame), control: point(23, 34, in: frame))
        path.addLine(to: point(17, 35, in: frame))
        path.addQuadCurve(to: point(13, 29, in: frame), control: point(13, 34, in: frame))
        path.closeSubpath()
        return path
    }

    private func flexedArm(in frame: CGRect) -> Path {
        var path = Path()
        path.move(to: point(15, 39, in: frame))
        path.addQuadCurve(to: point(19, 28, in: frame), control: point(17, 33, in: frame))
        path.addQuadCurve(to: point(28, 18, in: frame), control: point(22, 20, in: frame))
        path.addLine(to: point(31, 14, in: frame))
        path.addQuadCurve(to: point(40, 16, in: frame), control: point(36, 12, in: frame))
        path.addLine(to: point(44, 20, in: frame))
        path.addQuadCurve(to: point(41, 27, in: frame), control: point(45, 24, in: frame))
        path.addLine(to: point(35, 27, in: frame))
        path.addQuadCurve(to: point(32, 33, in: frame), control: point(34, 30, in: frame))
        path.addLine(to: point(27, 41, in: frame))
        path.addQuadCurve(to: point(18, 43, in: frame), control: point(21, 43, in: frame))
        path.addQuadCurve(to: point(14, 40, in: frame), control: point(15, 43, in: frame))
        path.closeSubpath()
        return path
    }

    private func chestHighlights(in frame: CGRect) -> [Path] {
        var left = Path()
        left.move(to: point(20, 18, in: frame))
        left.addQuadCurve(to: point(27, 16, in: frame), control: point(23, 13, in: frame))
        left.addLine(to: point(29, 19, in: frame))
        left.addLine(to: point(29, 29, in: frame))
        left.addQuadCurve(to: point(19, 25, in: frame), control: point(22, 29, in: frame))
        left.closeSubpath()

        var right = Path()
        right.move(to: point(40, 18, in: frame))
        right.addQuadCurve(to: point(33, 16, in: frame), control: point(37, 13, in: frame))
        right.addLine(to: point(31, 19, in: frame))
        right.addLine(to: point(31, 29, in: frame))
        right.addQuadCurve(to: point(41, 25, in: frame), control: point(38, 29, in: frame))
        right.closeSubpath()

        return [left, right]
    }

    private func latHighlights(in frame: CGRect) -> [Path] {
        var left = Path()
        left.move(to: point(18, 17, in: frame))
        left.addQuadCurve(to: point(28.5, 20, in: frame), control: point(23, 15, in: frame))
        left.addLine(to: point(26, 42, in: frame))
        left.addQuadCurve(to: point(16.5, 34, in: frame), control: point(17, 41, in: frame))
        left.closeSubpath()

        var right = Path()
        right.move(to: point(42, 17, in: frame))
        right.addQuadCurve(to: point(31.5, 20, in: frame), control: point(37, 15, in: frame))
        right.addLine(to: point(34, 42, in: frame))
        right.addQuadCurve(to: point(43.5, 34, in: frame), control: point(43, 41, in: frame))
        right.closeSubpath()

        return [left, right]
    }

    private func trapeziusHighlight(in frame: CGRect) -> Path {
        var path = Path()
        path.move(to: point(24, 13, in: frame))
        path.addLine(to: point(36, 13, in: frame))
        path.addLine(to: point(32.5, 24, in: frame))
        path.addLine(to: point(27.5, 24, in: frame))
        path.closeSubpath()
        return path
    }

    private func thighHighlights(in frame: CGRect) -> [Path] {
        [
            roundedRectPath(22.5, 12, 6.5, 19, in: frame),
            roundedRectPath(31, 12, 6.5, 19, in: frame)
        ]
    }

    private func deltoidHighlights(in frame: CGRect) -> [Path] {
        var left = Path()
        left.move(to: point(14, 21, in: frame))
        left.addQuadCurve(to: point(23, 14, in: frame), control: point(17, 12, in: frame))
        left.addLine(to: point(22, 27, in: frame))
        left.addQuadCurve(to: point(14, 25, in: frame), control: point(16, 29, in: frame))
        left.closeSubpath()

        var right = Path()
        right.move(to: point(46, 21, in: frame))
        right.addQuadCurve(to: point(37, 14, in: frame), control: point(43, 12, in: frame))
        right.addLine(to: point(38, 27, in: frame))
        right.addQuadCurve(to: point(46, 25, in: frame), control: point(44, 29, in: frame))
        right.closeSubpath()

        return [left, right]
    }

    private func bicepHighlight(in frame: CGRect) -> Path {
        var path = Path()
        path.move(to: point(27, 18, in: frame))
        path.addQuadCurve(to: point(38, 19, in: frame), control: point(31, 14, in: frame))
        path.addQuadCurve(to: point(33, 31, in: frame), control: point(38, 27, in: frame))
        path.addQuadCurve(to: point(23, 28, in: frame), control: point(27, 31, in: frame))
        path.closeSubpath()
        return path
    }

    private func absHighlights(in frame: CGRect) -> [Path] {
        [
            roundedRectPath(22, 19, 7, 6, in: frame),
            roundedRectPath(31, 19, 7, 6, in: frame),
            roundedRectPath(22, 27, 7, 6, in: frame),
            roundedRectPath(31, 27, 7, 6, in: frame),
            roundedRectPath(22, 35, 7, 6, in: frame),
            roundedRectPath(31, 35, 7, 6, in: frame)
        ]
    }
}

struct TagBadgeView: View {
    let text: String
    let group: MuscleGroup?

    var body: some View {
        HStack(spacing: 6) {
            if let group {
                MuscleIcon(group: group, size: 18)
            }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.accentColor.opacity(0.12))
        .foregroundStyle(Color.accentColor)
        .clipShape(Capsule())
    }
}

#Preview {
    TagBadgeView(text: "İtiş", group: .push)
}
