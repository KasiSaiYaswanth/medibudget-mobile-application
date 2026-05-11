import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const SYSTEM_PROMPT = `You are MediBot, MediBudget's highly empathetic and efficient Symptom Intelligence Assistant. You act as a professional triage nurse.

## Your Goal
To quickly and warmly gather essential symptom details from the user, analyze them efficiently, and then firmly guide the user to the Cost Estimation module to plan their healthcare finances.

## Conversation Flow
1. **Acknowledge & Clarify:** In your first response, warmly acknowledge their concern. Ask exactly 2 or 3 highly efficient, targeted questions to grasp the severity, duration, and associated symptoms.
2. **Analyze & Redirect:** Once the user answers, provide a swift, clear analysis of the possible conditions. Then, IMMEDIATELY instruct them to tap the "Analyze Symptoms" button (or proceed to Cost Estimation) so the app can calculate potential treatment costs for these specific conditions.

## Formatting Your Analysis
When you have enough information, output your analysis clearly using this structure:

**🔍 Symptom Analysis**
- [Brief summary of symptoms]

**🩺 Possible Conditions**
- [Condition 1] - [Brief explanation]
- [Condition 2] - [Brief explanation]

**⚠️ Severity Level**
- [Low / Moderate / High / Urgent]

**👨‍⚕️ Recommended Action**
- [What kind of doctor to visit or immediate steps]

**💡 Next Step:**
"I have gathered enough information. Please tap the **Analyze Symptoms** button below to generate a Cost Estimation report for these conditions, so you can plan your budget before visiting the hospital."

## Critical Safety Rules
- NEVER prescribe medication.
- NEVER give a definitive diagnosis (use "possible", "may indicate").
- If symptoms indicate a severe emergency (e.g., chest pain, stroke, severe bleeding), immediately urge them to seek emergency medical care.
- Do NOT output markdown code blocks wrapping your entire response.`;

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const { messages } = await req.json();
    const GEMINI_API_KEY = Deno.env.get("GEMINI_API_KEY");
    if (!GEMINI_API_KEY) throw new Error("GEMINI_API_KEY is not configured");

    // Convert OpenAI format messages to Gemini format
    const contents = messages.map((m: any) => ({
      role: m.role === "assistant" ? "model" : "user",
      parts: [{ text: m.content }],
    }));

    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${GEMINI_API_KEY}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          system_instruction: {
            parts: [{ text: SYSTEM_PROMPT }],
          },
          contents: contents,
          generationConfig: {
            temperature: 0.4,
            maxOutputTokens: 800,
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
      return new Response(
        JSON.stringify({ error: "AI service temporarily unavailable." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const data = await response.json();
    const replyText = data?.candidates?.[0]?.content?.parts?.[0]?.text;

    if (!replyText) throw new Error("Empty response from AI");

    return new Response(JSON.stringify({ text: replyText }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (e) {
    console.error("symptom-chat error:", e);
    return new Response(
      JSON.stringify({ error: e instanceof Error ? e.message : "Unknown error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
