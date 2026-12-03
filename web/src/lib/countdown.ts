/** Format the time left on a seat hold as m:ss; never negative. */
export function formatRemaining(expiresAtMs: number, nowMs: number): string {
  const totalSeconds = Math.max(0, Math.ceil((expiresAtMs - nowMs) / 1000));
  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;
  return `${minutes}:${seconds.toString().padStart(2, "0")}`;
}
