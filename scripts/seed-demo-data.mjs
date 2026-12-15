#!/usr/bin/env node
/**
 * Stajyeri.net canlı Supabase veritabanına etiketli demo veri ekler.
 *
 * Kullanım:
 *   node scripts/seed-demo-data.mjs --dry-run
 *   node scripts/seed-demo-data.mjs
 *   node scripts/seed-demo-data.mjs --force
 */

import process from "node:process";

const DEFAULT_SUPABASE_URL = "https://eftlmmunitzrnfenqlbv.supabase.co";
const DEFAULT_SUPABASE_ANON_KEY =
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVmdGxtbXVuaXR6cm5mZW5xbGJ2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODc2NTUwODIsImV4cCI6MjEwMzIzMTA4Mn0.CNoopOgA0URXk8uWXdrWDVJJQQFjPcRuZImfingGFvc";

const DEMO_PREFIX = "Demo — ";
const DEMO_LIKE_PATTERN = "Demo —%";
const COMPANY_COUNT = 6;
const JOB_COUNT = 8;

const SUPABASE_URL = (process.env.SUPABASE_URL || DEFAULT_SUPABASE_URL).replace(/\/+$/, "");
const ANON_KEY = process.env.SUPABASE_ANON_KEY || DEFAULT_SUPABASE_ANON_KEY;
const SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY?.trim() || "";
const API_KEY = SERVICE_ROLE_KEY || ANON_KEY;
const API_KEY_ROLE = SERVICE_ROLE_KEY ? "service_role" : "anon";

const DEMO_COMPANIES = [
  {
    key: "teknolise",
    company_name: `${DEMO_PREFIX}TeknoLise Bilişim A.Ş.`,
    city: "İstanbul",
    district: "Kartal",
    industrial_zone: "Kartal Teknoloji Bölgesi",
    has_master_trainer: true,
    logo_color: "2563EB",
  },
  {
    key: "volta",
    company_name: `${DEMO_PREFIX}VoltA Elektrik Teknolojileri A.Ş.`,
    city: "İstanbul",
    district: "Pendik",
    industrial_zone: "Pendik Sanayi Bölgesi",
    has_master_trainer: true,
    logo_color: "F59E0B",
  },
  {
    key: "motorusta",
    company_name: `${DEMO_PREFIX}MotorUsta Otomotiv Teknolojileri`,
    city: "İstanbul",
    district: "Ümraniye",
    industrial_zone: null,
    has_master_trainer: true,
    logo_color: "DC2626",
  },
  {
    key: "anadolu-gida",
    company_name: `${DEMO_PREFIX}Anadolu Gıda Teknolojileri`,
    city: "Ankara",
    district: "Çankaya",
    industrial_zone: "Çankaya Organize Sanayi Bölgesi",
    has_master_trainer: true,
    logo_color: "16A34A",
  },
  {
    key: "makine-atolyesi",
    company_name: `${DEMO_PREFIX}MakineAtölyesi Tasarım Teknolojileri`,
    city: "Ankara",
    district: "Yenimahalle",
    industrial_zone: "Yenimahalle Sanayi Bölgesi",
    has_master_trainer: true,
    logo_color: "7C3AED",
  },
  {
    key: "ege-mutfak",
    company_name: `${DEMO_PREFIX}Ege Mutfak Yiyecek İçecek Hizmetleri`,
    city: "İzmir",
    district: "Bornova",
    industrial_zone: null,
    has_master_trainer: false,
    logo_color: "0891B2",
  },
];

// Canlı job_posts_program_type_check kısıtı şu anda MESEM_4_1, MTAL_3_DAYS ve
// SUMMER_INTERN değerlerini kabul ediyor. Web listesindeki UNIV_* değerleri canlı
// veritabanında 23514 hatasıyla reddedildiği için demo kayıtları uyumlu değerleri kullanır.
const DEMO_JOBS = [
  {
    companyKey: "teknolise",
    title: `${DEMO_PREFIX}Bilişim Saha Destek Stajı`,
    description:
      "Öğrenciler kurum içi ağ altyapısı, kullanıcı destek süreçleri ve temel hata analizi yaparak mesleki bilişim becerilerini geliştirir. Mentor eşliğinde yazılım ve donanım uygulamalarını uçtan uca deneyimler.",
    field_name: "Bilişim Teknolojileri",
    program_type: "MESEM_4_1",
    city: "İstanbul",
    district: "Kartal",
    has_shuttle: true,
    has_lunch: true,
    quota: 3,
    wage_info: "Net asgari ücretin %30'u+",
  },
  {
    companyKey: "teknolise",
    title: `${DEMO_PREFIX}Yaz Dönemi Yazılım Beceri Stajı`,
    description:
      "Stajyerler bakım taleblerini analiz eder, hata kayıtlarını takip eder ve temel yazılım testleri yapar. Ekipteki geliştiricilerle birlikte gerçek ürün akışlarını gözlemleyerek problem çözme becerisi kazanır.",
    field_name: "Bilişim Teknolojileri",
    program_type: "SUMMER_INTERN",
    city: "İstanbul",
    district: "Kartal",
    has_shuttle: false,
    has_lunch: false,
    quota: 2,
    wage_info: "Aylık 12.000 TL ve performans primi",
  },
  {
    companyKey: "volta",
    title: `${DEMO_PREFIX}Elektrik Tesisatı Montaj Stajı`,
    description:
      "Öğrenciler elektrik tesisatının planlanması, kablo çekimi ve panoya bağlantı süreçlerinde usta öğretici eşliğinde çalışır. İş güvenliği prosedürlerini uygulayarak ölçüm yapma ve teknik dokümantasyon alışkanlığı kazanır.",
    field_name: "Elektrik-Elektronik Teknolojisi",
    program_type: "MTAL_3_DAYS",
    city: "İstanbul",
    district: "Pendik",
    has_shuttle: true,
    has_lunch: true,
    quota: 4,
    wage_info: "Net asgari ücretin %25'i+",
  },
  {
    companyKey: "volta",
    title: `${DEMO_PREFIX}Endüstriyel Elektrik Bakım Stajı`,
    description:
      "Stajyerler elektrik panolarının periyodik kontrolüne, arıza tespitine ve bakım kayıtlarının tutulmasına katılır. Enerji güvenliği kontrol listesini doğru uygulamayı teknik disiplinle pekiştirir.",
    field_name: "Elektrik-Elektronik Teknolojisi",
    program_type: "MESEM_4_1",
    city: "İstanbul",
    district: "Pendik",
    has_shuttle: false,
    has_lunch: true,
    quota: 2,
    wage_info: "Net asgari ücretin %20'i+",
  },
  {
    companyKey: "motorusta",
    title: `${DEMO_PREFIX}Oto Diagnostik ve Motor Servisi Stajı`,
    description:
      "Öğrenciler araç kabul süreçlerinde, motor arıza tespitinde ve periyodik bakım işlemlerinde görev alır. Usta öğretici gözetiminde diagnostik cihazları doğru kullanmayı ve iş emniyeti kurallarına uymayı öğrenir.",
    field_name: "Motorlu Araçlar Teknolojisi",
    program_type: "MTAL_3_DAYS",
    city: "İstanbul",
    district: "Ümraniye",
    has_shuttle: true,
    has_lunch: false,
    quota: 3,
    wage_info: "Net asgari ücretin %30'u+ ve servis primi",
  },
  {
    companyKey: "anadolu-gida",
    title: `${DEMO_PREFIX}Gıda Üretim Hatları Stajı`,
    description:
      "Stajyerler üretim hattında malzeme hazırlığı, hijyen kuralları ve temel gıda işleme adımlarını uygular. Kalite kontrol ekipleriyle birlikte üretim kayıtlarını inceleyerek izlenebilirlik bilincini geliştirir.",
    field_name: "Gıda Teknolojisi",
    program_type: "MESEM_4_1",
    city: "Ankara",
    district: "Çankaya",
    has_shuttle: true,
    has_lunch: true,
    quota: 5,
    wage_info: "Net asgari ücretin %25'i+",
  },
  {
    companyKey: "makine-atolyesi",
    title: `${DEMO_PREFIX}CNC Makine Operatörü Stajı`,
    description:
      "Stajyerler CNC tezgâhlarının günlük kontrolünü, üretim programlarını doğru çalıştırmayı ve basit ölçümleri yapmayı öğrenir. Usta öğretici eşliğinde üretim kayıtlarını tutarak iş güvenliği ve kalite bilincini pekiştirir.",
    field_name: "Makine ve Tasarım Teknolojisi",
    program_type: "MTAL_3_DAYS",
    city: "Ankara",
    district: "Yenimahalle",
    has_shuttle: true,
    has_lunch: true,
    quota: 4,
    wage_info: "Net asgari ücretin %30'u+",
  },
  {
    companyKey: "ege-mutfak",
    title: `${DEMO_PREFIX}Servis ve Mutfak Stajı`,
    description:
      "Öğrenciler mutfak hazırlığı, servis süreçleri ve misafir deneyimini destekleyen uygulamalarda görev alır. Hijyen, konukseverlik ve zaman yönetimi konularında mesleki alışkanlıklar edinir.",
    field_name: "Yiyecek İçecek Hizmetleri",
    program_type: "MESEM_4_1",
    city: "İzmir",
    district: "Bornova",
    has_shuttle: true,
    has_lunch: true,
    quota: 5,
    wage_info: "Net asgari ücretin %25'i+",
  },
];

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
Stajyeri.net demo veri seed scripti

Kullanım:
  node scripts/seed-demo-data.mjs --dry-run   Yalnızca planı gösterir, hiçbir şey yazmaz.
  node scripts/seed-demo-data.mjs             Demo veriyi ekler.
  node scripts/seed-demo-data.mjs --force      Mevcut demo veriyi silip yeniden ekler.

Ortam değişkenleri:
  SUPABASE_URL                  Varsayılan: ${DEFAULT_SUPABASE_URL}
  SUPABASE_ANON_KEY             Varsayılan: projede tanımlı herkese açık anon key
  SUPABASE_SERVICE_ROLE_KEY     RLS yetkisi gerekiyorsa; bu değişkene yazılmalıdır.

Not: --dry-run ve --force birlikte verilirse hiçbir yazma yapılmaz.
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
    return `Doğrulama hatası (400${code ? `/${code}` : ""}): ${serverMessage}.${details} Gönderilen demo alanlarını kontrol edin.`;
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

async function listAllCompanyProfileIds() {
  return supabaseRequest("company_details", {
    query: { select: "id,profile_id" },
  });
}

async function listProfiles() {
  return supabaseRequest("profiles", {
    query: { select: "id,user_type", order: "id.asc" },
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

async function removeExistingDemoData(existingCompanies) {
  const companyIds = existingCompanies.map((company) => company.id);
  const existingJobs = await listJobsForCompanies(companyIds);

  if (existingJobs.length > 0) {
    const deletedJobs = await deleteRowsByIds(
      "job_posts",
      "id",
      existingJobs.map((job) => job.id),
    );
    console.log(`Mevcut demo ilanları silindi: ${deletedJobs.length}`);
  }

  if (companyIds.length > 0) {
    const deletedCompanies = await deleteRowsByIds("company_details", "id", companyIds);
    console.log(`Mevcut demo işletmeleri silindi: ${deletedCompanies.length}`);
  }

  return {
    deletedJobs: existingJobs.length,
    deletedCompanies: companyIds.length,
  };
}

function selectAvailableProfiles(profiles, companyRows, demoCompanyIds) {
  const demoIds = new Set(demoCompanyIds);
  const usedByNonDemoCompanies = new Set(
    companyRows.filter((company) => !demoIds.has(company.id)).map((company) => company.profile_id),
  );

  return profiles
    .filter((profile) => !usedByNonDemoCompanies.has(profile.id))
    .sort((left, right) => {
      const employerDifference =
        Number(right.user_type === "employer") - Number(left.user_type === "employer");
      return employerDifference || left.id.localeCompare(right.id);
    });
}

async function insertCompany(company, profileId) {
  const payload = {
    profile_id: profileId,
    company_name: company.company_name,
    tax_number: null,
    industrial_zone: company.industrial_zone,
    city: company.city,
    district: company.district,
    has_master_trainer: company.has_master_trainer,
    website: null,
    company_logo_url: null,
    logo_url: null,
    logo_color: company.logo_color,
  };

  const rows = await supabaseRequest("company_details", {
    method: "POST",
    body: payload,
    prefer: "return=representation",
  });

  if (!Array.isArray(rows) || rows.length === 0 || !rows[0]?.id) {
    throw new Error(`${company.company_name} eklendi ancak kayıt kimliği alınamadı.`);
  }

  return rows[0];
}

async function insertJob(job, companyId) {
  const payload = {
    company_id: companyId,
    title: job.title,
    description: job.description,
    field_name: job.field_name,
    program_type: job.program_type,
    city: job.city,
    district: job.district,
    has_shuttle: job.has_shuttle,
    has_lunch: job.has_lunch,
    quota: job.quota,
    wage_info: job.wage_info,
    is_active: true,
  };

  const rows = await supabaseRequest("job_posts", {
    method: "POST",
    body: payload,
    prefer: "return=representation",
  });

  if (!Array.isArray(rows) || rows.length === 0 || !rows[0]?.id) {
    throw new Error(`${job.title} eklendi ancak kayıt kimliği alınamadı.`);
  }

  return rows[0];
}

async function rollbackCreatedRows(createdCompanyIds, createdJobIds) {
  const failures = [];

  try {
    await deleteRowsByIds("job_posts", "id", createdJobIds);
  } catch (error) {
    failures.push(`job_posts: ${error.message}`);
  }

  try {
    await deleteRowsByIds("company_details", "id", createdCompanyIds);
  } catch (error) {
    failures.push(`company_details: ${error.message}`);
  }

  return failures;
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

  const dryRun = options.dryRun;
  const force = options.force;

  console.log("=== Stajyeri.net Demo Veri Seed ===");
  console.log(`Supabase: ${SUPABASE_URL}`);
  console.log(`Anahtar rolü: ${API_KEY_ROLE}`);
  console.log("UYARI: Oluşturulan kayıtların adı pazaryerde 'Demo — ' etiketiyle görünecek.");
  console.log("UYARI: Bu kayıtlar gerçek işveren örneği değildir; demo amaçlıdır.");

  if (dryRun) {
    console.log("Mod: DRY-RUN — hiçbir kayıt yazılmayacak veya silinmeyecek.");
  } else if (force) {
    console.log("Mod: FORCE — mevcut demo kayıtları silinip yeniden oluşturulacak.");
  } else {
    console.log("Mod: SEED — yalnızca demo veri yoksa kayıtlar eklenecek.");
  }

  const existingCompanies = await listDemoCompanies();
  if (existingCompanies.length > 0 && !force) {
    console.log(
      `Demo verisi zaten mevcut (${existingCompanies.length} işletme), --force ile yeniden yazılır.`,
    );
    console.log("Hiçbir kayıt değiştirilmedi.");
    return;
  }

  const [allCompanies, profiles] = await Promise.all([
    listAllCompanyProfileIds(),
    listProfiles(),
  ]);

  // --force halinde mevcut demo işletmelerin profile_id değerleri de kullanılabilir olacak.
  const demoCompanyIds = existingCompanies.map((company) => company.id);
  const availableProfiles = selectAvailableProfiles(profiles, allCompanies, demoCompanyIds);
  if (availableProfiles.length < COMPANY_COUNT) {
    throw new Error(
      `company_details.profile_id UNIQUE olduğu için ${COMPANY_COUNT} uygun profil bulunamadı ` +
        `(kullanılabilir: ${availableProfiles.length}). Önce employer kullanıcıları oluşturulmalı veya ` +
        "service_role ile profil yönetimi yapılmalı.",
    );
  }

  const selectedProfileIds = availableProfiles.slice(0, COMPANY_COUNT).map((profile) => profile.id);

  if (dryRun) {
    const existingJobs = await listJobsForCompanies(demoCompanyIds);
    console.log(`Mevcut demo işletme: ${existingCompanies.length}`);
    console.log(`Silinecek demo ilan (plan): ${existingJobs.length}`);
    console.log(`Eklenecek demo işletme (plan): ${COMPANY_COUNT}`);
    console.log(`Eklenecek demo ilan (plan): ${JOB_COUNT}`);
    console.log(`Kullanılacak benzersiz profile_id sayısı: ${selectedProfileIds.length}`);
    console.log("DRY-RUN tamamlandı; canlı veritabanında hiçbir değişiklik yapılmadı.");
    return;
  }

  if (force && existingCompanies.length > 0) {
    await removeExistingDemoData(existingCompanies);
  }

  const createdCompanies = [];
  const createdJobs = [];

  try {
    for (const company of DEMO_COMPANIES) {
      const profileIndex = DEMO_COMPANIES.indexOf(company);
      let insertedCompany;
      try {
        insertedCompany = await insertCompany(company, selectedProfileIds[profileIndex]);
      } catch (error) {
        throw new Error(
          `İşletme "${company.company_name}" eklenemedi: ` +
            `${error instanceof Error ? error.message : "bilinmeyen hata"}`,
        );
      }
      createdCompanies.push(insertedCompany);
      console.log(
        `İşletme eklendi (${createdCompanies.length}/${COMPANY_COUNT}): ${company.company_name} ` +
          `[company_id=${insertedCompany.id}]`,
      );
    }

    const companyIdByKey = new Map(
      createdCompanies.map((company, index) => [DEMO_COMPANIES[index].key, company.id]),
    );

    for (const job of DEMO_JOBS) {
      const companyId = companyIdByKey.get(job.companyKey);
      if (!companyId) {
        throw new Error(`${job.title} için şirket eşleşmesi bulunamadı.`);
      }

      let insertedJob;
      try {
        insertedJob = await insertJob(job, companyId);
      } catch (error) {
        throw new Error(
          `İlan "${job.title}" (company_id=${companyId}) eklenemedi: ` +
            `${error instanceof Error ? error.message : "bilinmeyen hata"}`,
        );
      }
      createdJobs.push(insertedJob);
      console.log(
        `İlan eklendi (${createdJobs.length}/${JOB_COUNT}): ${job.title} ` +
          `[job_post id=${insertedJob.id}, company_id=${companyId}]`,
      );
    }
  } catch (error) {
    console.error(`HATA: ${error instanceof Error ? error.message : "Bilinmeyen hata"}`);
    console.error(
      `Kısmi ekleme sırasında oluşturulan company_id değerleri: ` +
        `${createdCompanies.length > 0 ? createdCompanies.map((item) => item.id).join(", ") : "yok"}`,
    );
    console.error(
      `Kısmi ekleme sırasında oluşturulan job_post id değerleri: ` +
        `${createdJobs.length > 0 ? createdJobs.map((item) => item.id).join(", ") : "yok"}`,
    );

    const rollbackFailures = await rollbackCreatedRows(
      createdCompanies.map((item) => item.id),
      createdJobs.map((item) => item.id),
    );
    if (rollbackFailures.length === 0) {
      console.error("Kısmi kayıtlar bu çalışma için otomatik olarak geri alındı.");
    } else {
      console.error(
        "Kısmi kayıtlar otomatik temizlenemedi. Yukarıdaki id'leri cleanup scripti ile temizleyin:",
      );
      for (const failure of rollbackFailures) {
        console.error(`- ${failure}`);
      }
    }
    throw error;
  }

  console.log("");
  console.log(`Özet: ${createdCompanies.length} işletme ve ${createdJobs.length} ilan eklendi.`);
  console.log(`company_id (company_details.id) listesi:`);
  for (const company of createdCompanies) {
    console.log(`- ${company.id} | ${company.company_name}`);
  }
  console.log(`job_post id listesi:`);
  for (const job of createdJobs) {
    console.log(`- ${job.id} | ${job.title}`);
  }
  console.log("");
  console.log(
    "Uygulama test notu: Değerlendirme döngüsünü denemek için bir başvuru + onay + trainer_rating gerekiyor.",
  );
}

main().catch((error) => {
  console.error("");
  console.error(
    `SEED BAŞARISIZ: ${error instanceof Error ? error.message : "Bilinmeyen hata"}`,
  );
  process.exitCode = 1;
});
