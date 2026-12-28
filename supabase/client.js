// Winek browser-side Supabase client.
// This file intentionally contains no service-role secret.
// Configure window.WINEK_SUPABASE_CONFIG in supabase/config.js before loading it.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const config = window.WINEK_SUPABASE_CONFIG || {};
const projectUrl = String(config.url || "").trim();
const publishableKey = String(config.publishableKey || config.anonKey || "").trim();

export const supabaseReady = Boolean(projectUrl && publishableKey);

export const supabase = supabaseReady
  ? createClient(projectUrl, publishableKey, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true
      }
    })
  : null;

function requireClient() {
  if (!supabase) {
    throw new Error("قاعدة بيانات Winek غير مهيأة بعد. أضف رابط Supabase والمفتاح العام في supabase/config.js.");
  }
  return supabase;
}

export async function getPublishedBusinesses({ citySlug, category, search, limit = 60 } = {}) {
  const db = requireClient();
  let query = db
    .from("businesses")
    .select("id,slug,category,name,name_ar,name_fr,name_en,description_ar,address,latitude,longitude,phone,website,cover_image_url,price_level,city_id,cities(slug,name_ar,name_fr,name_en)")
    .eq("status", "published")
    .order("name", { ascending: true })
    .limit(Math.min(Math.max(Number(limit) || 60, 1), 100));

  if (category) query = query.eq("category", category);
  if (citySlug) query = query.eq("cities.slug", citySlug);
  if (search) query = query.or(
    `name.ilike.%${String(search).replace(/[,%()]/g, " ")}%,name_ar.ilike.%${String(search).replace(/[,%()]/g, " ")}%,address.ilike.%${String(search).replace(/[,%()]/g, " ")}%`
  );

  const { data, error } = await query;
  if (error) throw error;
  return data || [];
}

export async function getBusinessMenu(businessId) {
  const db = requireClient();
  const { data, error } = await db
    .from("menu_items")
    .select("id,category_id,name_ar,name_fr,name_en,description_ar,price,currency,is_available,sort_order,menu_categories(name_ar,name_fr,name_en,sort_order)")
    .eq("business_id", businessId)
    .eq("is_available", true)
    .order("sort_order", { ascending: true });
  if (error) throw error;
  return data || [];
}

export async function getBusinessPhotos(businessId) {
  const db = requireClient();
  const { data, error } = await db
    .from("business_photos")
    .select("id,image_url,alt_text,sort_order")
    .eq("business_id", businessId)
    .order("sort_order", { ascending: true });
  if (error) throw error;
  return data || [];
}

export async function submitReservation(input) {
  const db = requireClient();
  const payload = {
    business_id: input.businessId,
    customer_name: String(input.customerName || "").trim(),
    customer_phone: String(input.customerPhone || "").trim(),
    customer_email: input.customerEmail ? String(input.customerEmail).trim() : null,
    party_size: Number(input.partySize),
    reserved_for: input.reservedFor,
    customer_note: input.note ? String(input.note).trim() : null,
    status: "pending"
  };

  if (!payload.business_id || !payload.customer_name || !payload.customer_phone ||
      !Number.isInteger(payload.party_size) || payload.party_size < 1 || payload.party_size > 30 ||
      !payload.reserved_for || new Date(payload.reserved_for) <= new Date()) {
    throw new Error("يرجى إدخال بيانات حجز صحيحة.");
  }

  const { data, error } = await db
    .from("reservations")
    .insert(payload)
    .select("id,status,created_at")
    .single();
  if (error) throw error;
  return data;
}

export async function submitReview(input) {
  const db = requireClient();
  const { data: authData, error: authError } = await db.auth.getUser();
  if (authError) throw authError;
  if (!authData.user) throw new Error("سجّل الدخول قبل إضافة تقييم.");

  const rating = Number(input.rating);
  if (!input.businessId || !Number.isInteger(rating) || rating < 1 || rating > 5) {
    throw new Error("يرجى اختيار تقييم صحيح.");
  }

  const { data, error } = await db
    .from("reviews")
    .insert({
      business_id: input.businessId,
      user_id: authData.user.id,
      rating,
      title: input.title ? String(input.title).trim() : null,
      body: input.body ? String(input.body).trim() : null,
      status: "pending"
    })
    .select("id,status,created_at")
    .single();
  if (error) throw error;
  return data;
}

export async function signInWithEmail(email) {
  const db = requireClient();
  const { data, error } = await db.auth.signInWithOtp({
    email: String(email || "").trim(),
    options: { emailRedirectTo: window.location.href.split("?")[0] }
  });
  if (error) throw error;
  return data;
}

export async function signOut() {
  const db = requireClient();
  const { error } = await db.auth.signOut();
  if (error) throw error;
}

export async function getMyBusinessProposals() {
  const db = requireClient();
  const { data: authData, error: authError } = await db.auth.getUser();
  if (authError) throw authError;
  if (!authData.user) throw new Error("سجّل الدخول أولاً.");
  const { data, error } = await db
    .from("businesses")
    .select("id,name,category,status,created_at,city_id")
    .eq("owner_id", authData.user.id)
    .order("created_at", { ascending: false });
  if (error) throw error;
  return data || [];
}

export async function submitBusinessProposal(input) {
  const db = requireClient();
  const { data: authData, error: authError } = await db.auth.getUser();
  if (authError) throw authError;
  if (!authData.user) throw new Error("سجّل الدخول أولاً لإرسال نشاطك.");

  const name = String(input.name || "").trim();
  const category = String(input.category || "").trim();
  const citySlug = String(input.citySlug || "").trim().toLowerCase();
  const address = String(input.address || "").trim();
  const phone = String(input.phone || "").trim();
  const website = String(input.website || "").trim();
  if (name.length < 2 || !["restaurant","hotel","activity","attraction"].includes(category) || !citySlug) {
    throw new Error("يرجى إدخال اسم النشاط واختيار الفئة والمدينة.");
  }
  let cityId = null;
  const { data: city, error: cityError } = await db
    .from("cities").select("id").eq("slug", citySlug).maybeSingle();
  if (cityError) throw cityError;
  if (city) cityId = city.id;

  const { data, error } = await db.from("businesses").insert({
    owner_id: authData.user.id,
    city_id: cityId,
    slug: "pending-" + crypto.randomUUID(),
    category,
    name,
    name_ar: name,
    address: address || null,
    phone: phone || null,
    website: website || null,
    status: "pending"
  }).select("id,name,category,status,created_at").single();
  if (error) throw error;
  return data;
}

