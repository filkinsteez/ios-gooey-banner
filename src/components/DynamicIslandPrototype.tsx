import { useState } from 'react'
import { MetaballLayer } from './MetaballLayer'

export function DynamicIslandPrototype() {
  const [expanded, setExpanded] = useState(false)
  const [bounce, setBounce] = useState(42)
  const [goo, setGoo] = useState(74)

  const toggleShape = () => {
    setExpanded((value) => !value)
  }

  return (
    <main className="prototype-stage">
      <section className="phone-shell" aria-label="Live Notes glasses prototype">
        <div className="phone-screen">
          <img className="phone-ui" src="/user-assets/ui.png" alt="" />
          <div className="embedded-glasses-cover" aria-hidden="true" />

          <button
            className="notes-motion-hitarea"
            type="button"
            aria-label={expanded ? 'Collapse Live Notes into glasses' : 'Expand Live Notes from glasses'}
            onClick={toggleShape}
          >
            <MetaballLayer expanded={expanded} bounce={bounce} goo={goo} />
          </button>

          <div className="glasses-bubble" aria-hidden="true">
            <img src="/user-assets/glasses.png" alt="" />
          </div>
        </div>
      </section>

      <div className="settings" aria-label="Motion settings">
        <label>
          <span>Bounce</span>
          <input
            type="range"
            min="0"
            max="100"
            value={bounce}
            onChange={(event) => setBounce(Number(event.target.value))}
          />
        </label>
        <label>
          <span>Goo</span>
          <input
            type="range"
            min="0"
            max="100"
            value={goo}
            onChange={(event) => setGoo(Number(event.target.value))}
          />
        </label>
      </div>
    </main>
  )
}
