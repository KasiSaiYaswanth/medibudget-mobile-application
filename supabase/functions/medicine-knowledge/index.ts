import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

/**
 * MediBudget — medicine-knowledge Edge Function
 *
 * Text-only Gemini knowledge lookup. Called when a medicine is NOT found
 * in the local DB but we have its name (from barcode, OCR, or AI vision).
 * Returns structured pharmaceutical data from Gemini's medical knowledge.
 *
 * Auth: JWT (Supabase session token required)
 * Rate: inherits Supabase edge function rate limits
 */

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const KNOWLEDGE_PROMPT = `You are a pharmaceutical database for Indian medicines.
Provide complete information about the requested medicine based on your medical knowledge.
Respond ONLY with a valid JSON object — no markdown, no explanation.

Include these exact fields:
{
  "is_medicine": true,
  "medicine_name": "<exact brand name>",
  "generic_name": "<active ingredient(s)>",
  "composition": "<full composition with strengths>",
  "dosage": "<typical adult dosage instructions>",
  "manufacturer": "<typical manufacturer in India>",
  "prescription_required": <boolean>,
  "category": "<medical category>",
  "uses": ["<use 1>", "<use 2>", "<use 3>", "<use 4>"],
  "side_effects": ["<effect 1>", "<effect 2>", "<effect 3>", "<effect 4>"],
  "warnings": ["<warning 1>", "<warning 2>", "<warning 3>"],
  "cheaper_alternatives": [
    {"name": "<brand>", "generic_name": "<generic>", "estimated_price": "<₹XX per strip>"},
    {"name": "<brand>", "generic_name": "<generic>", "estimated_price": "<₹XX per strip>"},
    {"name": "<brand>", "generic_name": "<generic>", "estimated_price": "<₹XX per strip>"}
  ],
  "confidence": "high",
  "mrp": "<typical MRP range e.g. ₹20-50 per strip>",
  "batch_number": null,
  "expiry_date": null,
  "barcode_number": null,
  "raw_text": null
}

RULES:
- Always provide 3-4 uses, 3-4 side effects, 2-3 warnings
- Always suggest 3 cheaper/generic Indian alternatives with prices
- Use null for batch_number, expiry_date, barcode_number, raw_text
- Return ONLY the JSON object, no surrounding text`;

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    // Verify JWT auth
    const authHeader = req.headers.get("Authorization");
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return new Response(
        JSON.stringify({ error: "Unauthorized" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const GEMINI_API_KEY = Deno.env.get("GEMINI_API_KEY");
    if (!GEMINI_API_KEY) {
      throw new Error("GEMINI_API_KEY is not configured");
    }

    const { medicineName } = await req.json();

    if (!medicineName || typeof medicineName !== "string" || medicineName.trim().length === 0) {
      return new Response(
        JSON.stringify({ error: "medicineName is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${GEMINI_API_KEY}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            {
              role: "user",
              parts: [
                {
                  text: `${KNOWLEDGE_PROMPT}\n\nProvide complete pharmaceutical information for: ${medicineName.trim()}`,
                },
              ],
            },
          ],
          generationConfig: {
            temperature: 0.1,
            maxOutputTokens: 1500,
            responseMimeType: "application/json",
          },
        }),
      }
    );

    if (!response.ok) {
      if (response.status === 429) {
        return new Response(
          JSON.stringify({ error: "Too many requests. Please wait a moment." }),
          { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
      const errText = await response.text();
      console.error("Gemini API error:", response.status, errText.slice(0, 300));
      return new Response(
        JSON.stringify({ error: "AI service temporarily unavailable." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const data = await response.json();
    const rawText = data?.candidates?.[0]?.content?.parts?.[0]?.text;

    if (!rawText) {
      return new Response(
        JSON.stringify({ error: "Failed to get AI response." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Parse and return the JSON result
    let result: Record<string, unknown>;
    try {
      const cleaned = rawText
        .replace(/```json\s*/g, "")
        .replace(/```\s*/g, "")
        .trim();
      result = JSON.parse(cleaned);
    } catch {
      console.error("JSON parse error, rawText:", rawText.slice(0, 200));
      return new Response(
        JSON.stringify({ error: "Failed to parse AI response." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (e) {
    console.error("medicine-knowledge error:", e);
    return new Response(
      JSON.stringify({ error: e instanceof Error ? e.message : "Unknown error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
