import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// ── CORS Headers ──────────────────────────────────────────────────────────────
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const ALLOWED_SCAN_MODES = new Set(["front", "back", "barcode"]);
const MAX_BASE64_LENGTH = 13_000_000; // ~10MB raw image

// ── System Prompt ─────────────────────────────────────────────────────────────
const SYSTEM_PROMPT = `You are a pharmaceutical expert and medicine identification AI for the MediBudget platform in India.

Analyze the medicine image and extract ALL visible information. You MUST respond with ONLY a valid JSON object — no markdown, no explanation, just pure JSON.

Extract:
1. medicine_name: Brand name printed on packaging
2. generic_name: Active pharmaceutical ingredient(s)
3. composition: Full drug composition with strengths (e.g., "Paracetamol 500mg")
4. dosage: Dosage instructions visible on label
5. manufacturer: Company/manufacturer name
6. batch_number: Batch or lot number if visible
7. expiry_date: Expiry date if visible
8. mrp: Maximum Retail Price if visible (e.g., "MRP ₹45.50")
9. barcode_number: Any barcode or QR code number if readable
10. prescription_required: true if Rx symbol visible, false otherwise
11. category: Medical category (e.g., "Analgesic", "Antibiotic", "Antacid", "Antihypertensive")
12. uses: Array of common uses (from your medical knowledge)
13. side_effects: Array of common side effects (from your medical knowledge)
14. warnings: Array of important warnings (from your medical knowledge)
15. cheaper_alternatives: Array of 2-3 cheaper/generic alternatives available in India, each with {name, generic_name, estimated_price}
16. confidence: "high" if clearly identified, "medium" if partially visible, "low" if guessing
17. raw_text: All raw text visible in image
18. is_medicine: true if image shows medicine packaging, false otherwise

CRITICAL RULES:
- If you cannot read a field clearly, use null for that field
- If is_medicine is false, still return the full JSON but with is_medicine: false
- ALWAYS include uses, side_effects, warnings from your knowledge even if not on the label
- ALWAYS suggest 2-3 Indian generic alternatives
- Return ONLY the JSON object, nothing else`;

// ── Helper: JSON error response ────────────────────────────────────────────────
function errorResponse(message: string, status: number) {
  return new Response(JSON.stringify({ error: message }), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

// ── Helper: Log scan (fire-and-forget) ────────────────────────────────────────
async function logScan(
  supabaseUrl: string,
  serviceKey: string,
  payload: Record<string, unknown>
) {
  try {
    const admin = createClient(supabaseUrl, serviceKey);
    await admin.from("medicine_scan_logs").insert(payload);
  } catch (_) {
    // Logging failure must never affect main response
  }
}

// ── Main Handler ───────────────────────────────────────────────────────────────
serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  // ── Env vars ─────────────────────────────────────────────────────────────
  const GEMINI_API_KEY = Deno.env.get("GEMINI_API_KEY");
  const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
  const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

  if (!GEMINI_API_KEY) {
    return errorResponse("AI service not configured", 500);
  }

  // ── Auth (optional — still allow scan without auth for UX) ───────────────
  const authHeader = req.headers.get("Authorization");
  let userId: string | null = null;

  if (authHeader && SUPABASE_URL && SUPABASE_SERVICE_ROLE_KEY) {
    try {
      const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
      const token = authHeader.replace("Bearer ", "");
      const { data: { user } } = await supabase.auth.getUser(token);
      userId = user?.id ?? null;
    } catch (_) {
      // Auth failure is non-fatal
    }
  }

  // ── Parse request ──────────────────────────────────────────────────────────
  let imageBase64: string | undefined;
  let scanMode = "front";

  try {
    const body = await req.json();
    imageBase64 = body.imageBase64;
    scanMode = body.scanMode ?? "front";
  } catch (_) {
    return errorResponse("Invalid JSON body", 400);
  }

  if (!imageBase64) return errorResponse("No image provided", 400);
  if (imageBase64.length > MAX_BASE64_LENGTH) {
    return errorResponse("Image too large. Maximum 10MB allowed.", 413);
  }
  if (!ALLOWED_SCAN_MODES.has(scanMode)) scanMode = "front";

  // ── Mode-specific prompt ───────────────────────────────────────────────────
  let userPrompt = "Analyze this medicine image and extract ALL pharmaceutical information. Return ONLY valid JSON.";
  if (scanMode === "back") {
    userPrompt = "This is the BACK SIDE of a medicine package. Focus on composition, ingredients, dosage, warnings, manufacturing details, batch number, and expiry date. Return ONLY valid JSON.";
  } else if (scanMode === "barcode") {
    userPrompt = "Scan this image for any barcode or QR code numbers AND identify the medicine if visible. Return ONLY valid JSON.";
  }

  // ── Call Gemini 2.0 Flash (Native API — most reliable) ────────────────────
  let scanResult: Record<string, unknown> | null = null;
  let geminiError: string | null = null;

  try {
    // Use native generateContent API — more reliable than OpenAI compat layer
    const geminiResponse = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${GEMINI_API_KEY}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          system_instruction: {
            parts: [{ text: SYSTEM_PROMPT }],
          },
          contents: [
            {
              role: "user",
              parts: [
                { text: userPrompt },
                {
                  inline_data: {
                    mime_type: "image/jpeg",
                    data: imageBase64,
                  },
                },
              ],
            },
          ],
          generationConfig: {
            temperature: 0.1,
            maxOutputTokens: 2048,
            responseMimeType: "application/json",
          },
        }),
      }
    );

    if (!geminiResponse.ok) {
      const status = geminiResponse.status;
      if (status === 429) return errorResponse("Too many requests. Please wait a moment.", 429);
      if (status === 402) return errorResponse("AI credits exhausted.", 402);
      const errText = await geminiResponse.text();
      console.error("Gemini error:", status, errText);
      return errorResponse("AI service temporarily unavailable.", 500);
    }

    const geminiData = await geminiResponse.json();
    const rawText = geminiData?.candidates?.[0]?.content?.parts?.[0]?.text;

    if (!rawText) {
      return errorResponse("AI returned empty response. Try again.", 500);
    }

    // Parse the JSON response
    try {
      // Strip any potential markdown code fences
      const cleaned = rawText.replace(/```json\n?/g, "").replace(/```\n?/g, "").trim();
      scanResult = JSON.parse(cleaned);
    } catch (_) {
      console.error("JSON parse error on:", rawText.slice(0, 200));
      return errorResponse("Failed to parse AI response. Try again.", 500);
    }
  } catch (e) {
    geminiError = e instanceof Error ? e.message : "Unknown error";
    console.error("medicine-scan error:", geminiError);
    return errorResponse("Image analysis failed. Please try again.", 500);
  }

  // ── Async audit log ───────────────────────────────────────────────────────
  if (SUPABASE_URL && SUPABASE_SERVICE_ROLE_KEY) {
    await logScan(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      user_id: userId,
      scan_mode: scanMode,
      medicine_name: scanResult?.medicine_name ?? null,
      confidence: scanResult?.confidence ?? null,
      is_medicine: scanResult?.is_medicine ?? false,
      raw_text: (scanResult?.raw_text as string)?.slice(0, 500) ?? null,
      error: geminiError,
    });
  }

  return new Response(JSON.stringify(scanResult), {
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
});
