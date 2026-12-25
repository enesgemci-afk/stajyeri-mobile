#!/usr/bin/env node
//
// asc-signing.mjs — App Store Connect API ile imzalama varlıkları
//
// Mac'siz App Store derlemesi için gerekli varlıkları App Store Connect
// API'sinden oluşturur (Apple Developer portalı elle gezilmeden):
//   1. certificate → Apple Distribution sertifikası (CSR'den)
//   2. bundle-id   → net.stajyeri.mobile Bundle ID kaydının kaynak ID'si
//   3. profile     → IOS_APP_STORE provizyon profili
//
// Kullanım:
//   ASC_KEY_ID=... ASC_ISSUER_ID=... ASC_KEY_P8="$(cat AuthKey.p8)" \
//   node asc-signing.mjs certificate --csr csr.pem --out distribution.cer
//   node asc-signing.mjs bundle-id
//   node asc-signing.mjs profile --name "Stajyeri AppStore CI" \
//        --bundle-id <id> --cert-id <id> --out profile.mobileprovision
//
// Ortam değişkenleri:
//   ASC_KEY_ID     — App Store Connect API anahtar ID'si (10 hane)
//   ASC_ISSUER_ID  — Issuer ID (UUID)
//   ASC_KEY_P8     — .p8 anahtarının PEM içeriği (ASC_KEY_PATH alternatifi)
//   ASC_KEY_PATH   — .p8 dosya yolu (ASC_KEY_P8 yerine)
//
// Not: Anahtar ve JWT asla log'lanmaz.

import { writeFileSync, readFileSync } from "node:fs";
import crypto from "node:crypto";

const API = "https://api.appstoreconnect.apple.com";

function fail(message) {
  console.error("HATA: " + message);
  process.exit(1);
}

// ---------- JWT (ES256, bağımlılıksız) ----------

function makeJwt(keyId, issuerId, privateKeyPem) {
  const header = { alg: "ES256", kid: keyId, typ: "JWT" };
  const now = Math.floor(Date.now() / 1000);
  const payload = { iss: issuerId, iat: now, exp: now + 1200, aud: "appstoreconnect-v1" };
  const b64url = (obj) => Buffer.from(JSON.stringify(obj)).toString("base64url");
  const input = b64url(header) + "." + b64url(payload);
  const signature = crypto.sign("sha256", Buffer.from(input), {
    key: privateKeyPem,
    dsaEncoding: "ieee-p1363",
  });
  return input + "." + signature.toString("base64url");
}

// ---------- API istemcisi ----------

async function api(token, path, options = {}) {
  const response = await fetch(API + path, {
    ...options,
    headers: {
      Authorization: "Bearer " + token,
      "Content-Type": "application/json",
      ...(options.headers || {}),
    },
  });
  const text = await response.text();
  let body = null;
  try { body = text ? JSON.parse(text) : null; } catch { body = null; }
  return { status: response.status, ok: response.ok, body, text };
}

function out(message) { console.log(message); }

// ---------- Alt komutlar ----------

function readKey() {
  const keyId = process.env.ASC_KEY_ID;
  const issuerId = process.env.ASC_ISSUER_ID;
  const pem = process.env.ASC_KEY_P8 || (process.env.ASC_KEY_PATH
    ? readFileSync(process.env.ASC_KEY_PATH, "utf8") : null);
  if (!keyId) fail("ASC_KEY_ID ortam değişkeni yok.");
  if (!issuerId) fail("ASC_ISSUER_ID ortam değişkeni yok.");
  if (!pem) fail("ASC_KEY_P8 veya ASC_KEY_PATH gerekli (.p8 PEM içeriği).");
  return { keyId, issuerId, pem };
}

async function cmdCertificate(args) {
  const { keyId, issuerId, pem } = readKey();
  const token = makeJwt(keyId, issuerId, pem);
  const csrIndex = args.indexOf("--csr");
  const outIndex = args.indexOf("--out");
  if (csrIndex < 0 || outIndex < 0) fail("certificate: --csr ve --out gerekli.");
  const csr = readFileSync(args[csrIndex + 1], "utf8").trim();

  const r = await api(token, "/v1/certificates", {
    method: "POST",
    body: JSON.stringify({
      data: {
        type: "certificates",
        attributes: { csrContent: csr, certificateType: "DISTRIBUTION" },
      },
    }),
  });
  if (!r.ok) {
    fail("Sertifika oluşturulamadı (HTTP " + r.status + "): "
      + JSON.stringify(r.body?.errors?.map((e) => e.detail) ?? r.text).slice(0, 400));
  }
  const cert = r.body.data;
  writeFileSync(args[outIndex + 1], Buffer.from(cert.attributes.certificateContent, "base64"));
  out("CERT_ID=" + cert.id);
  out("SERI_NO=" + (cert.attributes.serialNumber || "-"));
}

async function cmdBundleId() {
  const { keyId, issuerId, pem } = readKey();
  const token = makeJwt(keyId, issuerId, pem);
  const r = await api(token, "/v1/bundleIds?filter[identifier]=net.stajyeri.mobile&limit=1");
  if (!r.ok) fail("Bundle ID sorgulanamadı (HTTP " + r.status + ").");
  const item = r.body.data && r.body.data[0];
  if (!item) fail("net.stajyeri.mobile Bundle ID'si bulunamadı — önce developer portalda kaydedin.");
  out("BUNDLE_ID=" + item.id);
}

async function cmdCertificates() {
  const { keyId, issuerId, pem } = readKey();
  const token = makeJwt(keyId, issuerId, pem);
  const r = await api(token, "/v1/certificates?filter[certificateType]=DISTRIBUTION&limit=30");
  if (!r.ok) fail("Sertifika listesi alınamadı (HTTP " + r.status + ").");
  const items = r.body.data ?? [];
  if (!items.length) { out("(DISTRIBUTION sertifikası yok)"); return; }
  for (const item of items) {
    // DER'i çözüp konuyu (CN) oku — yalnız CI'nın oluşturduğu
    // sertifikaların silinmesi için.
    let subject = "?";
    try {
      const der = Buffer.from(item.attributes.certificateContent, "base64");
      subject = new crypto.X509Certificate(der).subject.replace(/\s+/g, " ").trim();
    } catch { /* konu okunamadı — dokunma */ }
    out("CERT|" + item.id + "|" + subject + "|"
      + (item.attributes.serialNumber || "-") + "|"
      + (item.attributes.expirationDate || "-"));
  }
}

async function cmdDeleteCertificate(args) {
  const i = args.indexOf("--id");
  if (i < 0) fail("delete-certificate: --id gerekli.");
  const { keyId, issuerId, pem } = readKey();
  const token = makeJwt(keyId, issuerId, pem);
  const r = await api(token, "/v1/certificates/" + args[i + 1], { method: "DELETE" });
  if (r.status !== 204 && !r.ok) {
    fail("Sertifika silinemedi (HTTP " + r.status + "): "
      + JSON.stringify(r.body?.errors?.map((e) => e.detail) ?? r.text).slice(0, 300));
  }
  out("SILINDI=" + args[i + 1]);
}

/**
 * Hesaptaki TÜM Apple Distribution sertifikalarını siler.
 *
 * Neden hepsi: Apple, CSR'deki CN'i ("Stajyeri CI") "Apple Distribution:
 * <ad> (<takım>)" olarak YENİDEN YAZAR — bizim sertifikalarımızı CN ile
 * ayırt etmek imkânsızdır. Tek kullanıcılı, Mac'siz bu hesapta Apple
 * Distribution sertifikası yalnız CI üretir; bu yüzden hepsi silinir.
 * (Silme, TestFlight'a yüklenmiş derlemeleri etkilemez.)
 */
async function cmdPruneCertificates() {
  const { keyId, issuerId, pem } = readKey();
  const token = makeJwt(keyId, issuerId, pem);
  const r = await api(token, "/v1/certificates?filter[certificateType]=DISTRIBUTION&limit=30");
  if (!r.ok) fail("Sertifika listesi alınamadı (HTTP " + r.status + ").");
  const items = r.body.data ?? [];
  if (!items.length) { out("(DISTRIBUTION sertifikası yok)"); return; }
  for (const item of items) {
    let konu = "";
    try {
      const der = Buffer.from(item.attributes.certificateContent, "base64");
      konu = " | " + new crypto.X509Certificate(der).subject.replace(/\s+/g, " ").trim().slice(0, 70);
    } catch { /* konu okunamadı */ }
    const d = await api(token, "/v1/certificates/" + item.id, { method: "DELETE" });
    const durum = (d.status === 204 || d.ok) ? "SILINDI=" : "SILINEMEDI=";
    out(durum + item.id + konu);
  }
}

async function cmdProfile(args) {
  const { keyId, issuerId, pem } = readKey();
  const token = makeJwt(keyId, issuerId, pem);
  const value = (flag) => {
    const i = args.indexOf(flag);
    return i >= 0 ? args[i + 1] : null;
  };
  const name = value("--name");
  const bundleId = value("--bundle-id");
  const certId = value("--cert-id");
  const outFile = value("--out");
  if (!name || !bundleId || !certId || !outFile) {
    fail("profile: --name, --bundle-id, --cert-id ve --out gerekli.");
  }

  const createBody = JSON.stringify({
    data: {
      type: "profiles",
      attributes: { name, profileType: "IOS_APP_STORE" },
      relationships: {
        bundleId: { data: { type: "bundleIds", id: bundleId } },
        certificates: { data: [{ type: "certificates", id: certId }] },
      },
    },
  });

  let r = await api(token, "/v1/profiles", { method: "POST", body: createBody });

  // Aynı isimde profil varsa (409) eskileri sil ve yeniden oluştur.
  if (r.status === 409) {
    out("Aynı isimde profil var — eskiler silinip yeniden oluşturuluyor...");
    const list = await api(token,
      "/v1/profiles?filter[name]=" + encodeURIComponent(name) + "&limit=20");
    for (const item of list.body?.data ?? []) {
      await api(token, "/v1/profiles/" + item.id, { method: "DELETE" });
      out("  silindi: " + item.id);
    }
    r = await api(token, "/v1/profiles", { method: "POST", body: createBody });
  }

  if (!r.ok) {
    fail("Profil oluşturulamadı (HTTP " + r.status + "): "
      + JSON.stringify(r.body?.errors?.map((e) => e.detail) ?? r.text).slice(0, 400));
  }
  const profile = r.body.data;
  writeFileSync(outFile, Buffer.from(profile.attributes.profileContent, "base64"));
  out("PROFILE_ID=" + profile.id);
}

// ---------- Giriş ----------

const [command, ...args] = process.argv.slice(2);
switch (command) {
  case "certificate": await cmdCertificate(args); break;
  case "bundle-id": await cmdBundleId(); break;
  case "certificates": await cmdCertificates(); break;
  case "delete-certificate": await cmdDeleteCertificate(args); break;
  case "prune-certificates": await cmdPruneCertificates(); break;
  case "profile": await cmdProfile(args); break;
  default:
    fail("Bilinmeyen komut: " + (command ?? "(yok)")
      + " — certificate | bundle-id | certificates | delete-certificate | prune-certificates | profile");
}
