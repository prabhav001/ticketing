import { describe, expect, it } from "vitest";
import { formatRemaining } from "./countdown";

describe("formatRemaining", () => {
  it("formats a full 10-minute hold", () => {
    expect(formatRemaining(600_000, 0)).toBe("10:00");
  });

  it("rounds partial seconds up", () => {
    expect(formatRemaining(61_500, 0)).toBe("1:02");
  });

  it("never goes negative after expiry", () => {
    expect(formatRemaining(1_000, 5_000)).toBe("0:00");
  });
});
