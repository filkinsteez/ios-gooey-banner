import SwiftUI

/// Live Notes pill <-> glasses metaball morph rendered with a SwiftUI
/// `Canvas` and the built-in `alphaThreshold` + `blur` filters. Mirrors the
/// behavior of `MetaballLayer.tsx` in the React/Vite prototype.
struct HeaderMetaballView: View {
    @Binding var expanded: Bool
    let liveNotesStartedAt: Date
    let bounce: Double          // 0...100 (debug)
    let goo: Double             // 0...100 (debug)

    @State private var progress: Double = 0   // 0 = collapsed, 1 = expanded

    // Geometry constants taken straight from Figma node 5:5680
    static let pillHeight: CGFloat = 44
    static let circleRadius: CGFloat = 22
    static let finalPillWidth: CGFloat = 256
    static let finalGap: CGFloat = 10
    static let glassesRightInset: CGFloat = 16

    var body: some View {
        GeometryReader { geo in
            let circleCenterX = geo.size.width - Self.glassesRightInset - Self.circleRadius
            let centerY = geo.size.height / 2

            ZStack(alignment: .topLeading) {
                MetaballCanvasLayer(
                    progress: progress,
                    goo: goo,
                    circleCenterX: circleCenterX,
                    centerY: centerY,
                    size: geo.size
                )

                PillContentOverlay(
                    progress: progress,
                    liveNotesStartedAt: liveNotesStartedAt,
                    circleCenterX: circleCenterX,
                    centerY: centerY
                )

                GlassesView()
                    .frame(width: 44, height: 44)
                    .position(x: circleCenterX, y: centerY)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(springAnimation()) {
                    expanded.toggle()
                    progress = expanded ? 1 : 0
                }
            }
        }
    }

    // MARK: - Spring

    private func springAnimation() -> Animation {
        let response = max(0.36, 0.62 - bounce / 280)
        let damping = max(0.55, 0.78 - bounce / 320)
        return .spring(response: response, dampingFraction: damping, blendDuration: 0)
    }

}

// MARK: - Animatable Layers

private struct MetaballCanvasLayer: View, Animatable {
    var progress: Double
    let goo: Double
    let circleCenterX: CGFloat
    let centerY: CGFloat
    let size: CGSize

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let p = max(min(progress, 1.1), -0.08)
        let safeP = max(p, 0)
        let contentP = max(min(p, 1), 0)
        let bridgePeak = sin(.pi * contentP)
        let gooAmount = max(0, min(1, goo / 100))
        let gooIntensity = bridgePeak
        let gooActive = gooIntensity > 0.02
        let blurRadius = (3 + gooAmount * 6) * gooIntensity

        Canvas { context, _ in
            var ctx = context

            if gooActive {
                ctx.addFilter(.alphaThreshold(min: 0.54, color: .white))
                ctx.addFilter(.blur(radius: blurRadius))
            }

            let verticalClip = CGRect(
                x: 0,
                y: centerY - HeaderMetaballView.pillHeight / 2,
                width: size.width,
                height: HeaderMetaballView.pillHeight
            )
            ctx.clip(to: Path(verticalClip))

            ctx.drawLayer { layer in
                Self.drawMetaballShapes(
                    in: layer,
                    safeP: safeP,
                    bridgePeak: bridgePeak,
                    gooAmount: gooAmount,
                    circleCenterX: circleCenterX,
                    centerY: centerY
                )
            }
        }
        .frame(width: size.width, height: size.height)
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 5)
        .shadow(color: .black.opacity(0.02), radius: 6, x: 0, y: 2)
        .allowsHitTesting(false)
    }

    private static func drawMetaballShapes(
        in layer: GraphicsContext,
        safeP: Double,
        bridgePeak: Double,
        gooAmount: Double,
        circleCenterX: CGFloat,
        centerY: CGFloat
    ) {
        let pillWidth = HeaderMetaballView.finalPillWidth * safeP
        let pillRight = circleCenterX - (HeaderMetaballView.circleRadius + HeaderMetaballView.finalGap) * safeP
        let pillLeft = pillRight - pillWidth

        if pillWidth > 1 {
            let pillRect = CGRect(
                x: pillLeft,
                y: centerY - HeaderMetaballView.pillHeight / 2,
                width: pillWidth,
                height: HeaderMetaballView.pillHeight
            )
            layer.fill(Capsule().path(in: pillRect), with: .color(.white))
        }

        let circleRect = CGRect(
            x: circleCenterX - HeaderMetaballView.circleRadius,
            y: centerY - HeaderMetaballView.circleRadius,
            width: HeaderMetaballView.circleRadius * 2,
            height: HeaderMetaballView.circleRadius * 2
        )
        layer.fill(Circle().path(in: circleRect), with: .color(.white))

        if bridgePeak > 0.015 {
            let bridgeWidth = (HeaderMetaballView.finalGap + 30) * (0.45 + gooAmount * 0.45) * bridgePeak
            let bridgeHeight = HeaderMetaballView.pillHeight * (0.18 + gooAmount * 0.18) * bridgePeak
            let bridgeRight = circleCenterX - 9
            let bridgeRect = CGRect(
                x: bridgeRight - bridgeWidth,
                y: centerY - bridgeHeight / 2,
                width: bridgeWidth,
                height: bridgeHeight
            )
            layer.fill(Capsule().path(in: bridgeRect), with: .color(.white))
        }
    }
}

private struct PillContentOverlay: View, Animatable {
    var progress: Double
    let liveNotesStartedAt: Date
    let circleCenterX: CGFloat
    let centerY: CGFloat

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let p = max(min(progress, 1.1), -0.08)
        let safeP = max(p, 0)
        let opacity = max(0, min(1, p * 1.35 - 0.18))
        let pillWidth = HeaderMetaballView.finalPillWidth * safeP
        let pillRight = circleCenterX - (HeaderMetaballView.circleRadius + HeaderMetaballView.finalGap) * safeP
        let pillLeft = pillRight - pillWidth
        let visibleWidth = max(pillWidth, 0.001)

        LiveNotesPillContent(startDate: liveNotesStartedAt)
            .frame(
                width: HeaderMetaballView.finalPillWidth,
                height: HeaderMetaballView.pillHeight,
                alignment: .leading
            )
            .frame(
                width: visibleWidth,
                height: HeaderMetaballView.pillHeight,
                alignment: .leading
            )
            .clipShape(Capsule())
            .opacity(opacity)
            .allowsHitTesting(false)
            .position(x: pillLeft + visibleWidth / 2, y: centerY)
    }
}

#Preview {
    HeaderMetaballPreview()
}

private struct HeaderMetaballPreview: View {
    @State private var expanded = false

    var body: some View {
        let liveNotesStartedAt = Date().addingTimeInterval(-2)

        VStack {
            HeaderMetaballView(
                expanded: $expanded,
                liveNotesStartedAt: liveNotesStartedAt,
                bounce: 42,
                goo: 74
            )
                .frame(height: 60)
                .padding(.horizontal, 16)
                .background(Color.white)

            Button(expanded ? "Collapse" : "Expand") {
                expanded.toggle()
            }
            .padding()
        }
        .background(Color(white: 0.95))
    }
}
