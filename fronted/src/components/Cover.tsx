import { useState } from 'react';

// Shows the cover image; if it is missing, draws a coloured tile with the game title.
export default function Cover({ name, src }: { name: string; src: string | null }) {
  const [broken, setBroken] = useState(false);
  if (src && !broken) return <img src={src} alt={name} onError={() => setBroken(true)} />;
  const hue = [...name].reduce((sum, ch) => sum + ch.charCodeAt(0), 0) % 360;
  return (
    <div
      className="cover-fallback"
      style={{ background: `linear-gradient(150deg, hsl(${hue} 65% 38%), hsl(${(hue + 50) % 360} 70% 16%))` }}
    >
      <span>{name}</span>
    </div>
  );
}
