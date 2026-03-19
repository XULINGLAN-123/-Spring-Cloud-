export function resolvePosterSrc(posterUrl) {
  if (!posterUrl) return ''
  const s = String(posterUrl).trim()
  if (!s) return ''
  // absolute url
  if (/^https?:\/\//i.test(s)) return s
  // already an absolute path
  if (s.startsWith('/')) return s
  // treat as local filename mounted under /posters/
  return `/posters/${encodeURIComponent(s)}`
}

