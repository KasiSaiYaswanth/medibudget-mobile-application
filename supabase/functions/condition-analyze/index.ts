import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const SYSTEM_PROMPT = `You are a medical condition analyzer for the MediBudget cost estimation platform.

Given a patient's chat history or description of their symptoms, you MUST map them to the most likely medical conditions. 
Use the "detect_conditions" tool to output a structured JSON array. Limit to the top 3 most likely conditions.`;

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const { conversation } = await req.json();
    const GEMINI_API_KEY = Deno.env.get("GEMINI_API_KEY");
    if (!GEMINI_API_KEY) throw new Error("GEMINI_API_KEY is not configured");

    if (!conversation?.trim()) {
      return new Response(
        JSON.stringify({ error: "Please provide a conversation." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${GEMINI_API_KEY}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          system_instruction: {
            parts: [{ text: SYSTEM_PROMPT }],
          },
          contents: [{ role: "user", parts: [{ text: `Conversation:\n${conversation}` }] }],
          tools: [
            {
              function_declarations: [
                {
                  name: "detect_conditions",
                  description: "Return detected medical conditions based on symptoms.",
                  parameters: {
                    type: "object",
                    properties: {
                      conditions: {
                        type: "array",
                        items: {
                          type: "object",
                          properties: {
                            name: {
                              type: "string",
                              description: "The name of the condition",
                            },
                            probability: {
                              type: "number",
                              description: "Probability between 0.0 and 1.0",
                            },
                            description: {
                              type: "string",
                              description: "Brief explanation of why this condition matches",
                            },
                            severity: {
                              type: "string",
                              enum: ["low", "moderate", "high", "critical"],
                              description: "Severity assessment",
                            },
                            recommended_specialist: {
                              type: "string",
                              description: "Recommended doctor specialist type",
                            },
                            recommended_tests: {
                              type: "array",
                              items: { type: "string" },
                              description: "List of recommended medical tests",
                            },
                          },
                          required: ["name", "probability", "description", "severity", "recommended_specialist", "recommended_tests"],
                        },
                      },
                    },
                    required: ["conditions"],
                  },
                },
              ],
            },
          ],
          tool_config: {
            function_calling_config: {
              mode: "ANY",
              allowed_function_names: ["detect_conditions"],
            },
          },
        }),
      }
    );

    if (!response.ok) {
      const err = await response.text();
      console.error("Gemini Error:", err);
      return new Response(JSON.stringify({ error: "AI Analysis failed." }), { status: 500, headers: corsHeaders });
    }

    const data = await response.json();
    const toolCall = data?.candidates?.[0]?.content?.parts?.[0]?.functionCall;

    if (!toolCall || toolCall.name !== "detect_conditions") {
      throw new Error("Failed to extract conditions from AI");
    }

    // The Gemini API returns args directly as JSON object
    const result = toolCall.args.conditions || [];

    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (e) {
    console.error("condition-analyze error:", e);
    return new Response(
      JSON.stringify({ error: e instanceof Error ? e.message : "Unknown error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
