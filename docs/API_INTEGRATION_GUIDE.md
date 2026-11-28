# Panduan Integrasi Website Admin Console ke Mamyukk Core (`API_INTEGRATION_GUIDE.md`)

Panduan ini ditujukan bagi **Agent 2** yang membangun **Website Admin Console Mamyukk** pada repository GitHub terpisah.

---

## 1. Gambaran Arsitektur Komunikasi

```text
┌─────────────────────────────────────┐
│   Browser Administrator             │
│   (UI Website Admin Console)        │
└─────────────────┬───────────────────┘
                  │ 1. Cookie Sesi Admin (HttpOnly)
                  ▼
┌─────────────────────────────────────┐
│   Server Website Admin Console      │
│   (Next.js Route Handler / Server   │
│    Action / Backend PHP Admin)      │
│   Menyimpan MAMYUKK_ADMIN_API_KEY   │
└─────────────────┬───────────────────┘
                  │ 2. Request Server-to-Server
                  │    Header: X-Admin-Api-Key: <TOKEN>
                  │    (Opsional: X-Admin-Timestamp & X-Admin-Signature)
                  ▼
┌─────────────────────────────────────┐
│   Mamyukk Core Backend (PHP Native) │
│   /backend/api/admin/warungs.php    │
│   Tabel 3 Kolom:                    │
│   tabel_kuliner_mamyukk             │
└─────────────────────────────────────┘
```

### Aturan Keamanan Wajib bagi Agent 2

1. **Jangan pernah** meletakkan `MAMYUKK_ADMIN_API_KEY` di variabel publik frontend seperti `NEXT_PUBLIC_...` atau `VITE_...`.
2. Seluruh pemanggilan ke `/backend/api/admin/warungs.php` **wajib** dilakukan dari sisi server Website Admin Console (misalnya di dalam `app/api/warungs/route.ts`, Next.js Server Actions, atau PHP controller di server Admin Console).
3. Verifikasi sesi login administrator dilakukan di server Website Admin Console sebelum meneruskan request ke Mamyukk Core.

---

## 2. Konfigurasi Environment Variable

### A. Di Server Mamyukk Core (`backend/.env.php` atau Env Server Hokas)

Salin `backend/.env.example.php` menjadi `backend/.env.php`:

```php
<?php
$_ENV['MAMYUKK_DB_HOST'] = 'localhost';
$_ENV['MAMYUKK_DB_PORT'] = '3306';
$_ENV['MAMYUKK_DB_USER'] = 'root';
$_ENV['MAMYUKK_DB_PASS'] = '';
$_ENV['MAMYUKK_DB_NAME'] = 'db_mamyukk_kuliner';

// Token rahasia Server-to-Server (harus sama persis dengan yang dipasang di server Admin Console)
$_ENV['MAMYUKK_ADMIN_API_KEY'] = 'mamyukk-prod-s2s-9f8e7d6c5b4a3f2e1d0c9b8a7f6e5d4c';

// Opsional: aktifkan jika ingin mewajibkan HMAC-SHA256 request signing
$_ENV['MAMYUKK_ADMIN_HMAC_SECRET'] = '';

// Subdomain Website Admin Console yang diizinkan
$_ENV['MAMYUKK_ALLOWED_ORIGINS'] = 'https://admin.mamyukk.my.id,http://localhost:3000';
```

### B. Di Server Website Admin Console (Repository Agent 2 — `.env.local`)

```env
# URL Backend Mamyukk Core (tanpa trailing slash)
MAMYUKK_CORE_API_URL=http://localhost/mamyukk_api

# Kunci rahasia Server-to-Server (HANYA di sisi server, JANGAN pakai prefix NEXT_PUBLIC_)
MAMYUKK_ADMIN_API_KEY=mamyukk-prod-s2s-9f8e7d6c5b4a3f2e1d0c9b8a7f6e5d4c

# Opsional: isi jika MAMYUKK_ADMIN_HMAC_SECRET diaktifkan di Mamyukk Core
MAMYUKK_ADMIN_HMAC_SECRET=
```

---

## 3. Contoh Helper Server-to-Server (TypeScript / Next.js App Router)

Letakkan file ini di server Admin Console (misal `src/lib/mamyukkCoreClient.ts` dengan penanda `import 'server-only'`):

```typescript
import crypto from 'node:crypto';

const CORE_API_URL = process.env.MAMYUKK_CORE_API_URL ?? 'http://localhost/mamyukk_api';
const ADMIN_API_KEY = process.env.MAMYUKK_ADMIN_API_KEY ?? '';
const ADMIN_HMAC_SECRET = process.env.MAMYUKK_ADMIN_HMAC_SECRET ?? '';

export interface WarungInput {
  // Opsi 1: Kirim langsung format 3 kolom
  nama_warung?: string;
  detail_kuliner?: string;
  // Opsi 2: Kirim field form terstruktur (otomatis dikonversi ke 3 kolom oleh Mamyukk Core)
  name?: string;
  kategori?: string;
  harga_min?: number;
  harga_max?: number;
  jam_buka?: string;
  jam_tutup?: string;
  begadang?: boolean;
  alamat?: string;
}

function buildAdminHeaders(method: string, rawBody: string): HeadersInit {
  const headers: Record<string, string> = {
    Accept: 'application/json',
    'Content-Type': 'application/json',
    'X-Admin-Api-Key': ADMIN_API_KEY,
    Authorization: `Bearer ${ADMIN_API_KEY}`,
  };

  if (ADMIN_HMAC_SECRET) {
    const timestamp = Math.floor(Date.now() / 1000).toString();
    const payloadToSign = `${timestamp}.${method.toUpperCase()}.${rawBody}`;
    const signature = crypto
      .createHmac('sha256', ADMIN_HMAC_SECRET)
      .update(payloadToSign)
      .digest('hex');

    headers['X-Admin-Timestamp'] = timestamp;
    headers['X-Admin-Signature'] = signature;
  }

  return headers;
}

/**
 * 1. GET List Warung
 */
export async function adminListWarungs(query?: { q?: string; begadang?: boolean }) {
  const url = new URL(`${CORE_API_URL}/api/admin/warungs.php`);
  if (query?.q) url.searchParams.set('q', query.q);
  if (query?.begadang) url.searchParams.set('begadang', '1');

  const res = await fetch(url.toString(), {
    method: 'GET',
    headers: buildAdminHeaders('GET', ''),
    cache: 'no-store',
  });
  return res.json();
}

/**
 * 2. GET Detail Warung
 */
export async function adminGetWarungDetail(idWarung: number | string) {
  const url = new URL(`${CORE_API_URL}/api/admin/warungs.php`);
  url.searchParams.set('id', String(idWarung));

  const res = await fetch(url.toString(), {
    method: 'GET',
    headers: buildAdminHeaders('GET', ''),
    cache: 'no-store',
  });
  return res.json();
}

/**
 * 3. POST Tambah Warung Baru
 */
export async function adminCreateWarung(input: WarungInput) {
  const rawBody = JSON.stringify(input);
  const res = await fetch(`${CORE_API_URL}/api/admin/warungs.php`, {
    method: 'POST',
    headers: buildAdminHeaders('POST', rawBody),
    body: rawBody,
  });
  return res.json();
}

/**
 * 4. PUT / PATCH Edit Warung
 */
export async function adminUpdateWarung(
  idWarung: number | string,
  input: WarungInput,
  partial = false
) {
  const method = partial ? 'PATCH' : 'PUT';
  const rawBody = JSON.stringify(input);
  const url = new URL(`${CORE_API_URL}/api/admin/warungs.php`);
  url.searchParams.set('id', String(idWarung));

  const res = await fetch(url.toString(), {
    method,
    headers: buildAdminHeaders(method, rawBody),
    body: rawBody,
  });
  return res.json();
}

/**
 * 5. DELETE Hapus Warung
 */
export async function adminDeleteWarung(idWarung: number | string) {
  const url = new URL(`${CORE_API_URL}/api/admin/warungs.php`);
  url.searchParams.set('id', String(idWarung));

  const res = await fetch(url.toString(), {
    method: 'DELETE',
    headers: buildAdminHeaders('DELETE', ''),
  });
  return res.json();
}
```

---

## 4. Contoh Helper Server-to-Server (PHP Backend Admin Console)

Apabila Agent 2 membangun Website Admin Console menggunakan PHP / Laravel:

```php
<?php
function call_mamyukk_admin_api(
    string $method,
    ?int $idWarung = null,
    ?array $payload = null
): array {
    $baseUrl = rtrim(getenv('MAMYUKK_CORE_API_URL') ?: 'http://localhost/mamyukk_api', '/');
    $apiKey = getenv('MAMYUKK_ADMIN_API_KEY') ?: 'mamyukk-core-s2s-dev-key-2026';

    $url = $baseUrl . '/api/admin/warungs.php';
    if ($idWarung !== null) {
        $url .= '?id=' . urlencode((string) $idWarung);
    }

    $rawBody = $payload !== null ? json_encode($payload, JSON_UNESCAPED_UNICODE) : '';

    $headers = [
        'Accept: application/json',
        'Content-Type: application/json',
        'X-Admin-Api-Key: ' . $apiKey,
    ];

    $ch = curl_init($url);
    curl_setopt_array($ch, [
        CURLOPT_CUSTOMREQUEST => strtoupper($method),
        CURLOPT_HTTPHEADER => $headers,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => 15,
    ]);

    if ($rawBody !== '' && in_array(strtoupper($method), ['POST', 'PUT', 'PATCH'], true)) {
        curl_setopt($ch, CURLOPT_POSTFIELDS, $rawBody);
    }

    $responseBody = curl_exec($ch);
    $statusCode = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    return [
        'http_code' => $statusCode,
        'body' => json_decode((string) $responseBody, true),
    ];
}
```

---

## 5. Panduan Form Input di UI Admin Console (Rekomendasi untuk Agent 2)

Agar data yang diinput admin di Website Admin Console selalu konsisten dengan tampilan di aplikasi Flutter Mamyukk, disarankan form Tambah/Edit Warung di Admin Console memiliki field berikut:

1. **Nama Warung** (`name`, teks, wajib, mis. `"Bakso Pak Kumis"`)
2. **Kategori** (`kategori`, dropdown: `Bakso`, `Mie Ayam`, `Nasi Goreng`, `Ayam Geprek`, `Sate`, `Soto`, `Minuman`, `Jajanan`, `Rumahan`)
3. **Harga Minimum (Rp)** (`harga_min`, angka, mis. `10000`)
4. **Harga Maksimum (Rp)** (`harga_max`, angka, mis. `18000`)
5. **Jam Buka** (`jam_buka`, waktu `HH.MM`, mis. `"09.00"`)
6. **Jam Tutup** (`jam_tutup`, waktu `HH.MM`, mis. `"21.00"`)
7. **Buka saat Mode Begadang (21:00–04:00)?** (`begadang`, checkbox boolean `true`/`false`)
8. **Alamat Lengkap** (`alamat`, teks, mis. `"Jl. Overste Isdiman No. 12, Purwokerto"`)

Atau menyediakan **Mode Input 3 Kolom Langsung** (`nama_warung` & `detail_kuliner`) sehingga dosen/penguji dapat melihat secara langsung 3 kolom database (`id_warung`, `nama_warung`, `detail_kuliner`) bekerja secara transparan.
