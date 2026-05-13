export const springs = {
  snappy: {
    type: 'spring',
    stiffness: 520,
    damping: 34,
    mass: 0.78,
  },
  bouncy: {
    type: 'spring',
    stiffness: 420,
    damping: 24,
    mass: 0.9,
  },
  softSettle: {
    type: 'spring',
    stiffness: 220,
    damping: 26,
    mass: 1,
  },
} as const

export const fades = {
  quick: {
    duration: 0.18,
    ease: [0.2, 0.9, 0.2, 1],
  },
  content: {
    duration: 0.28,
    ease: [0.16, 1, 0.3, 1],
  },
} as const
