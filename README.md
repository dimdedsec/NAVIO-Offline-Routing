# NAVIO Offline Routing Publisher (Indonesia)

Repository ini membangun dan menerbitkan data routing offline **Valhalla** secara otomatis dan 100% gratis melalui GitHub Actions + GitHub Releases untuk aplikasi Android **NAVIO**.

## Cara Menjalankan
1. Pastikan repository ini bersifat **Public**.
2. Buka **Settings -> Actions -> General -> Workflow permissions**, pilih **Read and write permissions**, lalu klik **Save**.
3. Buka tab **Actions -> NAVIO | Build & Publish Offline Routing Indonesia -> Run workflow**.
4. Pilih wilayah (disarankan mulai dari `jambi` untuk uji coba cepat, lalu lanjutkan ke `sumatra`, `java`, `kalimantan`, `sulawesi`, `nusa-tenggara`, `maluku`, `papua`).
5. Setelah workflow selesai (centang hijau), file `navio-routing-catalog.json` otomatis diperbarui dengan link Release & checksum SHA-256.

## Menghubungkan ke Aplikasi NAVIO
- **Untuk APK rilis/jualan (otomatis untuk semua pembeli):** Isi baris `navioRoutingCatalogUrl` di `Android_NavCompanion/gradle.properties` dengan:
  `https://raw.githubusercontent.com/USERNAME_ANDA/NAVIO-Offline-Routing/main/navio-routing-catalog.json`
- **Untuk uji cepat tanpa build ulang APK:** Di aplikasi NAVIO, buka **Pengaturan -> Data Offline -> Pengaturan Routing Offline (Lanjutan) -> Hubungkan Katalog GitHub**, lalu masukkan `USERNAME_ANDA/NAVIO-Offline-Routing`.

Data jalan bersumber dari © OpenStreetMap contributors melalui Geofabrik.
