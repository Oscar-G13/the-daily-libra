import { describe, expect, it } from "vitest";
import { isValidReferralCode } from "./code";

describe("public referral identifiers", () => {
  it("accepts bounded generated identifiers", () => {
    expect(isValidReferralCode("libra_Ab12-xy")).toBe(true);
    expect(isValidReferralCode("a".repeat(128))).toBe(true);
  });
  it("rejects script and attribute injection, empty and oversized identifiers", () => {
    for (const code of ["", "a".repeat(129), "</script><script>alert(1)</script>", "');alert(1);//", '" onload="alert(1)']) {
      expect(isValidReferralCode(code)).toBe(false);
    }
  });
});
