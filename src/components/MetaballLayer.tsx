import { useEffect, useRef } from 'react'

type MetaballLayerProps = {
  expanded: boolean
  bounce: number
  goo: number
}

const clamp = (value: number, min: number, max: number) => Math.min(Math.max(value, min), max)

const iconSources = {
  pause: '/user-assets/pause-button.svg',
  pencil: '/figma-assets/pencil-squiggle.svg',
  stop: '/user-assets/stop-button.svg',
} as const

type IconName = keyof typeof iconSources
type LoadedIcons = Record<IconName, HTMLImageElement>

function roundedRect(
  context: CanvasRenderingContext2D,
  x: number,
  y: number,
  width: number,
  height: number,
  radius: number,
) {
  const r = Math.min(radius, height / 2, width / 2)

  context.beginPath()
  context.moveTo(x + r, y)
  context.lineTo(x + width - r, y)
  context.quadraticCurveTo(x + width, y, x + width, y + r)
  context.lineTo(x + width, y + height - r)
  context.quadraticCurveTo(x + width, y + height, x + width - r, y + height)
  context.lineTo(x + r, y + height)
  context.quadraticCurveTo(x, y + height, x, y + height - r)
  context.lineTo(x, y + r)
  context.quadraticCurveTo(x, y, x + r, y)
  context.closePath()
}

export function MetaballLayer({ expanded, bounce, goo }: MetaballLayerProps) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null)
  const targetRef = useRef(expanded ? 1 : 0)
  const progressRef = useRef(expanded ? 1 : 0)
  const velocityRef = useRef(0)
  const rafRef = useRef(0)

  useEffect(() => {
    targetRef.current = expanded ? 1 : 0
  }, [expanded])

  useEffect(() => {
    const canvas = canvasRef.current

    if (!canvas) {
      return
    }

    const context = canvas.getContext('2d', { alpha: true })
    const mask = document.createElement('canvas')
    const maskContext = mask.getContext('2d', { willReadFrequently: true })
    const threshold = document.createElement('canvas')
    const thresholdContext = threshold.getContext('2d')

    if (!context || !maskContext || !thresholdContext) {
      return
    }

    const icons = Object.fromEntries(
      Object.entries(iconSources).map(([name, source]) => {
        const image = new Image()
        image.src = source
        return [name, image]
      }),
    ) as LoadedIcons

    let width = 0
    let height = 0
    let scale = 1
    let uiScale = 1
    let lastTime = performance.now()

    const resize = () => {
      const rect = canvas.getBoundingClientRect()
      scale = Math.min(window.devicePixelRatio || 1, 2)
      uiScale = rect.width / 472
      width = Math.max(1, Math.round(rect.width * scale))
      height = Math.max(1, Math.round(rect.height * scale))

      for (const surface of [canvas, mask, threshold]) {
        surface.width = width
        surface.height = height
      }
    }

    const observer = new ResizeObserver(resize)
    observer.observe(canvas)
    resize()

    const drawIcon = (
      image: HTMLImageElement,
      x: number,
      y: number,
      iconWidth: number,
      iconHeight: number,
      opacity = 1,
    ) => {
      if (!image.complete || image.naturalWidth === 0) {
        return
      }

      context.save()
      context.globalAlpha *= opacity
      context.drawImage(image, x, y, iconWidth, iconHeight)
      context.restore()
    }

    const drawMask = (progress: number) => {
      const springProgress = clamp(progress, -0.08, 1.1)
      const p = Math.max(springProgress, 0)
      const contentProgress = clamp(springProgress, 0, 1)
      const unit = uiScale * scale
      const circleRadius = 26.5 * unit
      const pillHeight = 53 * unit
      const finalPillWidth = 307 * unit
      const finalGap = 12 * unit
      const circleCenterX = 426.5 * unit
      const centerY = 101 * unit
      const pillWidth = finalPillWidth * p
      // Pill right edge starts inside the glasses (hidden behind the DOM glasses image)
      // and retracts to leave a small visible gap only at full expansion.
      const pillRight = circleCenterX - (circleRadius + finalGap) * p
      const pillLeft = pillRight - pillWidth
      const bridgePeak = Math.sin(Math.PI * contentProgress)
      const gooAmount = clamp(goo, 0, 100) / 100

      // Goo only kicks in around the morph, fully off at rest (bridgePeak ~ 0 at p=0 and p=1).
      const gooIntensity = bridgePeak
      const gooActive = gooIntensity > 0.02
      const blurAmount = (4 + gooAmount * 10) * gooIntensity * unit

      maskContext.clearRect(0, 0, width, height)
      maskContext.save()
      maskContext.fillStyle = '#fff'
      maskContext.filter = gooActive ? `blur(${blurAmount}px)` : 'none'

      if (pillWidth > 1) {
        roundedRect(
          maskContext,
          pillLeft,
          centerY - pillHeight / 2,
          pillWidth,
          pillHeight,
          pillHeight / 2,
        )
        maskContext.fill()
      }

      maskContext.beginPath()
      maskContext.arc(circleCenterX, centerY, circleRadius, 0, Math.PI * 2)
      maskContext.fill()

      if (bridgePeak > 0.015) {
        const bridgeWidth = (finalGap + 55 * unit) * (0.45 + gooAmount * 0.78) * bridgePeak
        const bridgeHeight = pillHeight * (0.34 + gooAmount * 0.28) * bridgePeak
        const bridgeRight = circleCenterX - 6 * unit

        roundedRect(
          maskContext,
          bridgeRight - bridgeWidth,
          centerY - bridgeHeight / 2,
          bridgeWidth,
          bridgeHeight,
          bridgeHeight / 2,
        )
        maskContext.fill()
      }

      maskContext.restore()

      thresholdContext.clearRect(0, 0, width, height)

      if (!gooActive) {
        // Crisp pill at rest: skip the alpha-threshold pass entirely.
        thresholdContext.drawImage(mask, 0, 0)
      } else {
        const image = maskContext.getImageData(0, 0, width, height)
        const pixels = image.data
        const cutoff = (92 - gooAmount * 34) * gooIntensity
        const alphaMult = 1 - 0.22 * gooIntensity

        for (let index = 0; index < pixels.length; index += 4) {
          const alpha = pixels[index + 3]
          const hardAlpha = clamp((alpha - cutoff) * 9, 0, 255)
          pixels[index] = 255
          pixels[index + 1] = 255
          pixels[index + 2] = 255
          pixels[index + 3] = hardAlpha * alphaMult
        }

        thresholdContext.putImageData(image, 0, 0)
      }

      return {
        centerY,
        circleCenterX,
        circleRadius,
        pillLeft,
        pillRight,
        pillWidth,
        pillHeight,
        p: contentProgress,
      }
    }

    const drawLiveNotesContent = (metrics: ReturnType<typeof drawMask>) => {
      const opacity = clamp(metrics.p * 1.35 - 0.18, 0, 1)
      const pillLeft = metrics.pillLeft
      const centerY = metrics.centerY
      const unit = uiScale * scale

      if (opacity <= 0.01) {
        return
      }

      context.save()

      if (metrics.pillWidth > 1) {
        context.beginPath()
        roundedRect(
          context,
          pillLeft,
          centerY - metrics.pillHeight / 2,
          metrics.pillWidth,
          metrics.pillHeight,
          metrics.pillHeight / 2,
        )
        context.clip()
      }

      context.globalAlpha = opacity

      drawIcon(
        icons.pencil,
        pillLeft + 14 * unit,
        centerY - 14.5 * unit,
        29 * unit,
        29 * unit,
      )

      const labelText = 'Live notes'
      const labelX = pillLeft + 48 * unit

      context.fillStyle = '#111112'
      context.font = `500 ${18 * unit}px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif`
      context.textBaseline = 'middle'
      context.textAlign = 'left'
      context.fillText(labelText, labelX, centerY)
      const labelRight = labelX + context.measureText(labelText).width

      context.fillStyle = 'rgba(0, 4, 9, 0.59)'
      context.font = `400 ${18 * unit}px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif`
      const timerX = pillLeft + 150 * unit
      const dividerX = labelRight + (timerX - labelRight) / 2

      context.beginPath()
      context.arc(dividerX, centerY, 1.9 * unit, 0, Math.PI * 2)
      context.fill()

      context.textAlign = 'left'
      context.fillText('00:02', timerX, centerY)

      const pauseX = pillLeft + 230 * unit
      drawIcon(
        icons.pause,
        pauseX - 21.5 * unit,
        centerY - 21.5 * unit,
        43 * unit,
        43 * unit,
      )

      const stopX = pillLeft + 278 * unit
      drawIcon(
        icons.stop,
        stopX - 21.5 * unit,
        centerY - 21.5 * unit,
        43 * unit,
        43 * unit,
      )

      context.restore()
    }

    const draw = (now: number) => {
      const delta = Math.min((now - lastTime) / 1000, 0.033)
      lastTime = now

      const stiffness = 120 + bounce * 1.6
      const damping = 22 - bounce * 0.08
      const displacement = targetRef.current - progressRef.current

      velocityRef.current += displacement * stiffness * delta
      velocityRef.current *= Math.exp(-damping * delta)
      progressRef.current += velocityRef.current * delta

      if (
        Math.abs(displacement) < 0.0005 &&
        Math.abs(velocityRef.current) < 0.0005
      ) {
        progressRef.current = targetRef.current
        velocityRef.current = 0
      }

      const metrics = drawMask(progressRef.current)
      const unit = uiScale * scale
      context.clearRect(0, 0, width, height)

      // Clip the goo composite to the pill's actual height (plus shadow space below)
      // so the metaball blur can't make the pill appear to scale taller in Y.
      const pillTop = metrics.centerY - metrics.pillHeight / 2
      const shadowAllowance = 80 * unit

      context.save()
      context.beginPath()
      context.rect(0, pillTop, width, metrics.pillHeight + shadowAllowance)
      context.clip()

      context.save()
      context.shadowColor = 'rgba(0, 0, 0, 0.08)'
      context.shadowBlur = 48 * unit
      context.shadowOffsetY = 10 * unit
      context.drawImage(threshold, 0, 0)
      context.restore()
      context.drawImage(threshold, 0, 0)

      context.save()
      context.globalCompositeOperation = 'source-atop'

      const sheen = context.createLinearGradient(
        metrics.circleCenterX - 72 * unit,
        metrics.centerY - 31 * unit,
        metrics.circleCenterX + 29 * unit,
        metrics.centerY + 26 * unit,
      )
      sheen.addColorStop(0, 'rgba(255,255,255,0)')
      sheen.addColorStop(0.72, 'rgba(255,255,255,0.2)')
      sheen.addColorStop(1, 'rgba(255,255,255,0.45)')
      context.fillStyle = sheen
      context.fillRect(0, 0, width, height)

      const hotSpot = context.createRadialGradient(
        metrics.circleCenterX + 12 * unit,
        metrics.centerY - 16 * unit,
        1,
        metrics.circleCenterX + 12 * unit,
        metrics.centerY - 16 * unit,
        22 * unit,
      )
      hotSpot.addColorStop(0, 'rgba(255,255,255,0.52)')
      hotSpot.addColorStop(1, 'rgba(255,255,255,0)')
      context.fillStyle = hotSpot
      context.fillRect(
        metrics.circleCenterX - metrics.circleRadius,
        metrics.centerY - metrics.circleRadius,
        metrics.circleRadius * 2,
        metrics.circleRadius * 2,
      )

      context.restore()
      context.restore()

      drawLiveNotesContent(metrics)

      rafRef.current = requestAnimationFrame(draw)
    }

    rafRef.current = requestAnimationFrame(draw)

    return () => {
      cancelAnimationFrame(rafRef.current)
      observer.disconnect()
    }
  }, [bounce, goo])

  return (
    <canvas ref={canvasRef} className="metaball-canvas" aria-hidden="true" />
  )
}
