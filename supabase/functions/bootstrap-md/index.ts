import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2.119.2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};
const COMPANY_ID = "61430248-9dc4-4eb1-93b8-c6efb4dedc9d";
const ALLOWED_EMAIL = "arvindpratapsinghs138@gmail.com";

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return new Response(JSON.stringify({ error: "Method not allowed" }), { status: 405, headers: cors });
  const authHeader = req.headers.get("Authorization") || "";
  const token = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
  if (!token) return new Response(JSON.stringify({ error: "Missing bearer token" }), { status: 401, headers: cors });

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) return new Response(JSON.stringify({ error: "Server configuration incomplete" }), { status: 500, headers: cors });
  const admin = createClient(url, serviceKey, { auth: { autoRefreshToken: false, persistSession: false } });
  const { data: authData, error: authError } = await admin.auth.getUser(token);
  if (authError || !authData.user) return new Response(JSON.stringify({ error: "Invalid session" }), { status: 401, headers: cors });
  const user = authData.user;
  if ((user.email || "").toLowerCase() !== ALLOWED_EMAIL) {
    return new Response(JSON.stringify({ error: "This account is not eligible for the initial Managing Director bootstrap." }), { status: 403, headers: cors });
  }

  const { data: existing, error: existingError } = await admin.from("staff_profiles")
    .select("id, company_id, full_name, job_title, employment_status").eq("id", user.id).maybeSingle();
  if (existingError) return new Response(JSON.stringify({ error: existingError.message }), { status: 500, headers: cors });
  if (existing) {
    if (existing.company_id !== COMPANY_ID) return new Response(JSON.stringify({ error: "Existing staff record belongs to another company." }), { status: 403, headers: cors });
    return new Response(JSON.stringify({ ok: true, alreadyOnboarded: true, profile: existing }), { status: 200, headers: cors });
  }

  const { data: role, error: roleError } = await admin.from("roles")
    .select("id").eq("company_id", COMPANY_ID).eq("code", "managing_director").single();
  if (roleError || !role) return new Response(JSON.stringify({ error: "Managing Director role is not configured." }), { status: 500, headers: cors });
  const { data: created, error: profileError } = await admin.from("staff_profiles").insert({
    id: user.id, company_id: COMPANY_ID, full_name: "Dr. Arvind Pratap",
    work_email: ALLOWED_EMAIL, job_title: "Co-Founder & Managing Director",
    employment_status: "active", joined_on: new Date().toISOString().slice(0, 10),
  }).select("id, company_id, full_name, job_title, employment_status").single();
  if (profileError) return new Response(JSON.stringify({ error: profileError.message }), { status: 500, headers: cors });
  const { error: assignmentError } = await admin.from("user_roles").insert({
    company_id: COMPANY_ID, user_id: user.id, role_id: role.id, assigned_by: user.id,
  });
  if (assignmentError) {
    await admin.from("staff_profiles").delete().eq("id", user.id);
    return new Response(JSON.stringify({ error: assignmentError.message }), { status: 500, headers: cors });
  }
  return new Response(JSON.stringify({ ok: true, alreadyOnboarded: false, profile: created }), { status: 201, headers: cors });
});
