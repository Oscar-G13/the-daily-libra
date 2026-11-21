"use client";

import { useEffect } from "react";

export function CaptureReferral({ code }: { code: string }) {
  useEffect(() => {
    try {
      localStorage.setItem("libra_ref", code);
    } catch {
      // Referral attribution is optional when browser storage is unavailable.
    }
  }, [code]);
  return null;
}
