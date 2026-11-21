export function isValidReferralCode(code: string): boolean {
  return /^[A-Za-z0-9_-]{1,128}$/.test(code);
}
