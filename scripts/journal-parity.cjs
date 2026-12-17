#!/usr/bin/env node
/**
 * Staj Defteri platform parite denetimi.
 *
 * Android `core/JournalAnalysis.kt` ile iOS `Core/JournalAnalysis.swift`
 * dosyalarının **birebir aynı davranışı** verdiğini statik olarak doğrular:
 *
 *   1. Durum bandı metinleri (§2.2)  → iki dosyada da aynı
 *   2. Rapor başlıkları (§3.1 / §3.2) → iki dosyada da aynı
 *   3. Tarih biçimleri (§3.1)          → aynı pattern
 *   4. Hafta içi tanımı                → iki dosyada da 5 (Pazartesi–Cuma)
 *   5. Eylem sayısı kuralı (§5)        → iki ekranda da aynı 4 eylem
 *
 * Kullanım:  node scripts/journal-parity.cjs
 * Çıkış:     0 = temiz, 1 = gerçek problem var
 */

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');
const KOTLIN = path.join(ROOT, 'android/app/src/main/java/com/stajyeri/android/core/JournalAnalysis.kt');
const SWIFT = path.join(ROOT, 'ios/Core/JournalAnalysis.swift');
const CARD_KOTLIN = path.join(ROOT, 'android/app/src/main/java/com/stajyeri/android/ui/staj/JournalControlCard.kt');
const CARD_SWIFT = path.join(ROOT, 'ios/Features/Journal/JournalControlCard.swift');
const SCREEN_KOTLIN = path.join(ROOT, 'android/app/src/main/java/com/stajyeri/android/ui/staj/StajEntriesScreen.kt');
const SCREEN_SWIFT = path.join(ROOT, 'ios/Features/Journal/StajDefterView.swift');

let problems = 0;

function fail(message) {
  problems += 1;
  console.log('  ✗ ' + message);
}

function ok(message) {
  console.log('  ✓ ' + message);
}

/** Yorum satırlarını temizler (kod dışı metinler karşılaştırmaya girmesin). */
function stripComments(source) {
  return source
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/^\s*\/\/.*$/gm, '');
}

function read(file) {
  if (!fs.existsSync(file)) {
    console.log('EKSİK DOSYA: ' + file);
    process.exit(1);
  }
  return fs.readFileSync(file, 'utf8');
}

const kotlinRaw = read(KOTLIN);
const swiftRaw = read(SWIFT);
const cardKotlinRaw = read(CARD_KOTLIN);
const cardSwiftRaw = read(CARD_SWIFT);

// Kotlin: `//` yorumları. Swift: `//` + `/* */`.
const kotlin = stripComments(kotlinRaw);
const swift = stripComments(swiftRaw);
const cardKotlin = stripComments(cardKotlinRaw);
const cardSwift = stripComments(cardSwiftRaw);
const screenKotlin = stripComments(read(SCREEN_KOTLIN));
const screenSwift = stripComments(read(SCREEN_SWIFT));

console.log('Staj Defteri parite denetimi');
console.log('---------------------------------------------');

// ---------- 1) Durum bandı metinleri ----------
console.log('\n1) Durum bandı metinleri (§2.2)');

const STATUS_TEXTS = [
  'Henüz kayıt yok. İlk staj gününü yaz.',
  'Bugün defteri henüz yazılmadı.',
  'gün eksik.',
  'Defter güncel — bu hafta ',
];

for (const text of STATUS_TEXTS) {
  const inKotlin = kotlin.includes(text);
  const inSwift = swift.includes(text);
  if (inKotlin && inSwift) {
    ok('" ' + text.trim() + '" → iki platformda da');
  } else {
    fail('" ' + text.trim() + '" → Kotlin:' + inKotlin + ' Swift:' + inSwift);
  }
}

// ---------- 2) Rapor başlıkları ----------
console.log('\n2) Rapor başlıkları (§3.1 / §3.2)');

const REPORT_LINES = [
  'STAJ DEFTERİ — HAFTALIK ÖZET',
  'STAJ DEFTERİ',
  'İşletme: ',
  'Dönem: ',
  'Bu hafta: ',
  'Toplam: ',
  'Öğrenci: ',
  'Okul: ',
  'İlan: ',
  'Kayıt dönemi: ',
  ' saat',
];

for (const line of REPORT_LINES) {
  const inKotlin = kotlin.includes(line);
  const inSwift = swift.includes(line);
  if (inKotlin && inSwift) {
    ok('"' + line.trim() + '" → iki platformda da');
  } else {
    fail('"' + line.trim() + '" → Kotlin:' + inKotlin + ' Swift:' + inSwift);
  }
}

// ---------- 3) Tarih biçimleri ----------
console.log('\n3) Tarih biçimleri');

const DATE_PATTERNS = ['d.MM.yyyy EEEE', 'd MMMM yyyy'];
for (const pattern of DATE_PATTERNS) {
  const inKotlin = kotlin.includes(pattern);
  const inSwift = swift.includes(pattern);
  if (inKotlin && inSwift) {
    ok('"' + pattern + '" → iki platformda da');
  } else {
    fail('"' + pattern + '" → Kotlin:' + inKotlin + ' Swift:' + inSwift);
  }
}

// ---------- 4) Hafta içi tanımı ----------
console.log('\n4) Hafta içi tanımı (Pazartesi–Cuma)');

const kotlinWeekday = /WEEKDAY_COUNT\s*=\s*5/.test(kotlin);
const swiftWeekday = /weekdayCount\s*=\s*5/.test(swift);
if (kotlinWeekday && swiftWeekday) {
  ok('hafta içi sayısı 5 (iki platformda da)');
} else {
  fail('hafta içi sayısı → Kotlin:' + kotlinWeekday + ' Swift:' + swiftWeekday);
}

// ---------- 5) Eylem sayısı kuralı ----------
console.log('\n5) Eylem sayısı kuralı (§5)');

const ACTIONS = [
  { text: 'Yeni Gün Ekle', kotlin: screenKotlin, swift: screenSwift },
  { text: 'Bu günü yaz', kotlin: cardKotlin, swift: cardSwift },
  { text: 'Haftayı Kopyala', kotlin: cardKotlin, swift: cardSwift },
  { text: 'Defteri Paylaş', kotlin: cardKotlin, swift: cardSwift },
];
for (const action of ACTIONS) {
  const inKotlin = action.kotlin.includes(action.text);
  const inSwift = action.swift.includes(action.text);
  if (inKotlin && inSwift) {
    ok('"' + action.text + '" → iki platformda da');
  } else {
    fail('"' + action.text + '" → Kotlin:' + inKotlin + ' Swift:' + inSwift);
  }
}

// ---------- 6) "İzin" bağlamsal kontrolü ----------
console.log('\n6) Eksik gün satırı kontrolü');

for (const [label, source] of [['Kotlin', cardKotlin], ['Swift', cardSwift]]) {
  if (source.includes('İzin')) {
    ok(label + ': "İzin" düğmesi mevcut');
  } else {
    fail(label + ': "İzin" düğmesi yok');
  }
}

// ---------- 7) Hedef saat yerelliği ----------
console.log('\n7) Hedef saat / izin günü local-first');

const localKotlin = read(path.join(ROOT, 'android/app/src/main/java/com/stajyeri/android/data/local/LocalJournalStore.kt'));
const localSwift = read(path.join(ROOT, 'ios/Core/JournalPreferences.swift'));
for (const [label, source] of [['Android', localKotlin], ['iOS', localSwift]]) {
  const hasExcused = source.includes('excused') || source.includes('Excused');
  const hasTarget = source.includes('target') || source.includes('Target');
  if (hasExcused && hasTarget) {
    ok(label + ': izin günü + hedef saat cihazda saklanıyor');
  } else {
    fail(label + ': izin:' + hasExcused + ' hedef:' + hasTarget);
  }
}

// ---------- 8) Ekran metinleri ----------
console.log('\n8) Ekran metinleri (Messages ↔ ErrorTexts)');

const messagesKotlin = stripComments(read(path.join(ROOT, 'android/app/src/main/java/com/stajyeri/android/core/Messages.kt')));
const errorTextsSwift = stripComments(read(path.join(ROOT, 'ios/Core/AppError.swift')));

const SCREEN_TEXTS = [
  'Staj Defteri\'ni yalnızca başvurusu onaylanan (Olumlu) stajlar için kullanabilirsin.',
  '3308 sayılı Kanun gereği staj defterini günlük olarak doldur. Her gün için yapılan işi yaz; aynı güne ikinci kayıt eklenemez.',
  'Her staj gününde yaptığın işi kaydet; staj sonunda defterin hazır olsun.',
  'Yalnızca onaylı (Olumlu) başvurular için defter tutulabilir.',
];
for (const text of SCREEN_TEXTS) {
  const inKotlin = messagesKotlin.includes(text);
  const inSwift = errorTextsSwift.includes(text);
  if (inKotlin && inSwift) {
    ok('"' + text.slice(0, 48) + '…" → iki platformda da');
  } else {
    fail('"' + text.slice(0, 48) + '…" → Kotlin:' + inKotlin + ' Swift:' + inSwift);
  }
}

// ---------- Sonuç ----------
console.log('\n---------------------------------------------');
if (problems > 0) {
  console.log('SONUÇ: ' + problems + ' gerçek problem bulundu.');
  process.exit(1);
}
console.log('SONUÇ: Staj Defteri iki platformda birebir aynı.');
