#!/usr/bin/env node
/**
 * Stajyeri.net canlı Supabase veritabanındaki etiketli demo kayıtları temizler.
 *
 * Kullanım:
 *   node scripts/cleanup-demo-data.mjs          (varsayılan: yalnızca listeler)
 *   node scripts/cleanup-demo-data.mjs --dry-run
 *   node scripts/cleanup-demo-data.mjs --force   (gerçekten siler)
 */

import process from "node:process";

const DEFAULT_SUPABASE_URL = "https://eftlmmunitzrnfenqlbv.supabase.co";
const DEFAULT_SUPABASE_ANON_KEY =
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVmdGxtbXVuaXR6cm5mZW5xbGJ2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODc2NTUwODIsImV4cCI6MjEwMzIzMTA4Mn0.CNoopOgA0URXk8uWXdrWDVJJQQFjPcRuZImfingGFvc";

const DEMO_LIKE_PATTERN = "Demo —%";
const SUPABASE_URL = (process.env.SUPABASE_URL || DEFAULT_SUPABASE_URL).replace(/\/+$/, "");
const ANON_KEY = process.env.SUPABASE_ANON_KEY || DEFAULT_SUPABASE_ANON_KEY;
const SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY?.trim() || "";
const API_KEY = SERVICE_ROLE_KEY || ANON_KEY;
const API_KEY_ROLE = SERVICE_ROLE_KEY ? "service_role" : "anon";

class SupabaseApiError extends Error {
  constructor(message, details = {}) {
    super(message);
    this.name = "SupabaseApiError";
    this.status = details.status;
    this.code = details.code;
  }
}

function parseArguments(args) {
  const allowed = new Set(["--dry-run", "--force", "--help", "-h"]);
  const unknown = args.filter((arg) => !allowed.has(arg));
  if (unknown.length > 0) {
    throw new Error(`Bilinmeyen seçenek: ${unknown.join(", ")}. --help ile kullanımı görün.`);
  }

  return {
    help: args.includes("--help") || args.includes("-h"),
    dryRun: args.includes("--dry-run"),
    force: args.includes("--force"),
  };
}

function printUsage() {
  console.log(`
Stajyeri.net demo veri temizleme scripti

Kullanım:
  node scripts/cleanup-demo-data.mjs             Yalnızca silinecek kayıtları listeler.
  node scripts/cleanup-demo-data.mjs --dry-run   Aynı güvenli önizleme modu.
  node scripts/cleanup-demo-data.mjs --force     Demo kayıtlarını gerçekten siler.

Ortam değişkenleri:
  SUPABASE_URL                  Varsayılan: ${DEFAULT_SUPABASE_URL}
  SUPABASE_ANON_KEY             Varsayılan: projede tanımlı herkese açık anon key
  SUPABASE_SERVICE_ROLE_KEY     RLS yetkisi gerekiyorsa; bu değişkene yazılmalıdır.

Not: --dry-run ve --force birlikte verilirse hiçbir kayıt silinmez.
`);
}

function describeApiError(status, payload) {
  const code = payload && typeof payload.code === "string" ? payload.code : "";
  const serverMessage =
    payload && typeof payload.message === "string" ? payload.message : "Bilinmeyen Supabase hatası";
  const details =
    payload && typeof payload.details === "string" && payload.details.length > 0
      ? ` ${payload.details}`
      : "";

  if (status === 401 || status === 403 || code === "42501") {
    const keyHint =
      API_KEY_ROLE === "anon"
        ? "Anon anahtarıyla yetki yok; SUPABASE_SERVICE_ROLE_KEY ortam değişkenini ayarlayıp tekrar deneyin."
        : "Kullanılan service_role anahtarını ve yetkilerini kontrol edin.";
    return `Yetki hatası (${status}${code ? `/${code}` : ""}): ${serverMessage}. ${keyHint}`;
  }

  if (status === 409) {
    return `Çakışma hatası (409${code ? `/${code}` : ""}): ${serverMessage}.${details} Mevcut kayıtları kontrol edin.`;
  }

  if (status === 400) {
    return `Doğrulama hatası (400${code ? `/${code}` : ""}): ${serverMessage}.${details} Temizleme isteğini kontrol edin.`;
  }

  if (status === 404) {
    return `Bulunamadı hatası (404): ${serverMessage}. Supabase tablo veya endpoint adını kontrol edin.`;
  }

  return `Supabase isteği başarısız (${status}${code ? `/${code}` : ""}): ${serverMessage}.${details}`;
}

async function supabaseRequest(resource, options = {}) {
  const { method = "GET", query = {}, body, prefer } = options;
  const url = new URL(`${SUPABASE_URL}/rest/v1/${resource}`);

  for (const [key, value] of Object.entries(query)) {
    if (value !== undefined && value !== null) {
      url.searchParams.set(key, String(value));
    }
  }

  const headers = {
    apikey: API_KEY,
    Authorization: `Bearer ${API_KEY}`,
  };
  if (body !== undefined) {
    headers["Content-Type"] = "application/json";
  }
  if (prefer) {
    headers.Prefer = prefer;
  }

  let response;
  try {
    response = await fetch(url, {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  } catch (error) {
    throw new SupabaseApiError(
      `Supabase bağlantısı kurulamadı: ${error instanceof Error ? error.message : "bilinmeyen ağ hatası"}`,
      { status: 0 },
    );
  }

  const rawBody = await response.text();
  let payload = null;
  if (rawBody.length > 0) {
    try {
      payload = JSON.parse(rawBody);
    } catch {
      payload = { message: rawBody };
    }
  }

  if (!response.ok) {
    throw new SupabaseApiError(describeApiError(response.status, payload), {
      status: response.status,
      code: payload && typeof payload.code === "string" ? payload.code : "",
    });
  }

  return payload;
}

async function listDemoCompanies() {
  return supabaseRequest("company_details", {
    query: {
      select: "id,profile_id,company_name,city,district",
      company_name: `like.${DEMO_LIKE_PATTERN}`,
      order: "created_at.asc",
    },
  });
}

async function listJobsForCompanies(companyIds) {
  if (companyIds.length === 0) {
    return [];
  }

  return supabaseRequest("job_posts", {
    query: {
      select: "id,company_id,title",
      company_id: `in.(${companyIds.join(",")})`,
      order: "created_at.asc",
    },
  });
}

async function listApplicationsForJobs(jobIds) {
  if (jobIds.length === 0) {
    return [];
  }

  return supabaseRequest("applications", {
    query: {
      select: "id,job_id",
      job_id: `in.(${jobIds.join(",")})`,
    },
  });
}

async function listRatingsForCompanies(companyIds) {
  if (companyIds.length === 0) {
    return [];
  }

  return supabaseRequest("trainer_ratings", {
    query: {
      select: "id,company_id",
      company_id: `in.(${companyIds.join(",")})`,
    },
  });
}

async function deleteRowsByIds(resource, idColumn, ids) {
  if (ids.length === 0) {
    return [];
  }

  return supabaseRequest(resource, {
    method: "DELETE",
    query: { [idColumn]: `in.(${ids.join(",")})` },
    prefer: "return=representation",
  });
}

async function main() {
  const nodeMajorVersion = Number(process.versions.node.split(".")[0]);
  if (nodeMajorVersion < 18) {
    throw new Error("Bu script Node.js 18 veya üzeri gerektirir.");
  }

  const options = parseArguments(process.argv.slice(2));
  if (options.help) {
    printUsage();
    return;
  }

  const dryRun = options.dryRun || !options.force;

  console.log("=== Stajyeri.net Demo Veri Temizleme ===");
  console.log(`Supabase: ${SUPABASE_URL}`);
  console.log(`Anahtar rolü: ${API_KEY_ROLE}`);
  console.log("UYARI: Bu işlem canlı Supabase veritabanını etkileyebilir.");

  if (dryRun) {
    console.log("Mod: DRY-RUN — hiçbir kayıt silinmeyecek.");
  } else {
    console.log("Mod: FORCE — eşleşen demo kayıtları silinecek.");
  }

  const companies = await listDemoCompanies();
  if (companies.length === 0) {
    console.log("Silinecek demo işletme bulunamadı; hiçbir kayıt silinmedi.");
    return;
  }

  const companyIds = companies.map((company) => company.id);
  const jobs = await listJobsForCompanies(companyIds);
  const jobIds = jobs.map((job) => job.id);
  const applications = await listApplicationsForJobs(jobIds);
  const ratings = await listRatingsForCompanies(companyIds);

  console.log(`Silinecek demo işletme sayısı: ${companies.length}`);
  for (const company of companies) {
    console.log(`- company_id=${company.id} | ${company.company_name} | ${company.city}/${company.district}`);
  }

  console.log(`Silinecek demo ilan sayısı: ${jobs.length}`);
  for (const job of jobs) {
    console.log(`- job_post id=${job.id} | ${job.title} | company_id=${job.company_id}`);
  }

  console.log(
    `Cascade kapsamındaki ilişkili kayıtlar: başvuru=${applications.length}, trainer_rating=${ratings.length}`,
  );

  if (dryRun) {
    console.log("DRY-RUN tamamlandı; hiçbir kayıt silinmedi.");
    console.log("Gerçekten silmek için: node scripts/cleanup-demo-data.mjs --force");
    return;
  }

  let deletedJobs;
  try {
    deletedJobs = await deleteRowsByIds("job_posts", "id", jobIds);
  } catch (error) {
    throw new Error(
      `Demo ilanları silinemedi: ${error instanceof Error ? error.message : "bilinmeyen hata"}`,
    );
  }
  console.log(`Silinen demo ilan sayısı: ${deletedJobs.length}`);

  // company_details silmesi; applications ve trainer_ratings FK cascade ile de temizlenir.
  let deletedCompanies;
  try {
    deletedCompanies = await deleteRowsByIds("company_details", "id", companyIds);
  } catch (error) {
    throw new Error(
      `Demo işletmeleri silinemedi: ${error instanceof Error ? error.message : "bilinmeyen hata"}`,
    );
  }
  console.log(`Silinen demo işletme sayısı: ${deletedCompanies.length}`);

  const remainingCompanies = await listDemoCompanies();
  const remainingJobs = await listJobsForCompanies(companyIds);
  console.log(`Kalan demo işletme sayısı: ${remainingCompanies.length}`);
  console.log(`Kalan demo ilan sayısı: ${remainingJobs.length}`);
  console.log("Demo temizliği tamamlandı. Mevcut profile_id kayıtları silinmedi.");
}

main().catch((error) => {
  console.error("");
  console.error(
    `TEMİZLİK BAŞARISIZ: ${error instanceof Error ? error.message : "Bilinmeyen hata"}`,
  );
  process.exitCode = 1;
});
