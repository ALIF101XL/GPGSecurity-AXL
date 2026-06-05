# ⚡ Quick Start Guide - 5 Menit Dimulai

Panduan super cepat tanpa teori yang panjang. Langsung praktek!

---

## 🎯 STEP 1: Persiapan (2 menit)

### 1.1 Copy semua file script ke folder kerja

```bash
mkdir -p ~/gpg-work
cd ~/gpg-work

# Copy script dari direktori ini
cp gpg-zip-encryption.sh .
cp gpg-security-suite.sh .

chmod +x *.sh
```

### 1.2 Install dependencies (jika belum)

```bash
# Ubuntu/Debian
sudo apt-get update && sudo apt-get install gnupg zip unzip

# macOS
brew install gnupg
```

### 1.3 Verifikasi

```bash
gpg --version
ls -la *.sh
```

---

## 🔑 STEP 2: Buat GPG Key Pertama Kali (1 menit)

```bash
# Jalankan script
./gpg-zip-encryption.sh

# Pilih menu: 1
# Input:
#   Nama: Nama Anda (misal: Budi Santoso)
#   Email: Email Anda (misal: budi@example.com)
#   Passphrase: Password kuat (misal: MyP@ss2024!)

# Tunggu 1-5 menit...
# ✅ Key created successfully!
```

**Catatan Penting**: 
- 🔒 Tulis passphrase di tempat aman
- ❌ Jangan lupa! Tidak ada recovery jika lupa
- ✅ Hanya perlu dilakukan 1x

---

## 📁 STEP 3: Pilihan A - Enkripsi File Biasa

### Dari Menu Script

```bash
./gpg-zip-encryption.sh

# Pilih menu: 4 (Enkripsi File)
# Input:
#   Path file: document.pdf
#   Recipient: budi@example.com (email Anda)
#   Nama output: (tekan Enter, atau beri nama)

# Hasil: document.pdf.gpg ✅
```

### Dari Command Line

```bash
./gpg-security-suite.sh encrypt document.pdf budi@example.com

# Hasil: document.pdf.gpg ✅
```

---

## 📦 STEP 3B - Pilihan B: Enkripsi Folder (PALING PENTING!)

### Dari Menu Script (Rekomendasi untuk Pemula)

```bash
./gpg-zip-encryption.sh

# Pilih menu: 6 atau 7
# Input:
#   Path folder: /path/to/folder (misal: /home/budi/documents)
#   Recipient: budi@example.com

# Proses:
# 1. Folder dikompres ke ZIP
# 2. ZIP dienkripsi dengan GPG

# Hasil: documents_20240115_143022.zip.gpg ✅
```

### Dari Command Line

```bash
./gpg-security-suite.sh compress-encrypt ~/documents budi@example.com

# Hasil: documents_YYYYMMDD_HHMMSS.zip.gpg ✅
```

---

## 🔓 STEP 4: Dekripsi & Buka File/Folder

### Dekripsi File Biasa

```bash
./gpg-zip-encryption.sh

# Pilih menu: 5
# Input: document.pdf.gpg

# Hasil: document.pdf ✅
```

### Dekripsi & Extract Folder

```bash
./gpg-zip-encryption.sh

# Pilih menu: 8
# Input: documents_20240115_143022.zip.gpg

# Script otomatis:
# 1. Dekripsi zip
# 2. Extract folder
# 3. (Optional) Hapus file .gpg

# Hasil: Folder terekstrak ✅
```

---

## 💾 STEP 5: Backup Secret Key (KRITIS!)

```bash
# JANGAN SKIP INI!

./gpg-security-suite.sh gpg-export-sec budi@example.com

# Hasil: budi@example.com_secret.asc

# Langkah backup:
1. Simpan file ini di external drive
2. Simpan di cloud pribadi (Google Drive, Dropbox, dll)
3. Print dan simpan di safe
4. Jangan share dengan siapa saja!

# Verify tersimpan
ls -la budi@example.com_secret.asc
```

---

## ✅ SELESAI! Anda sudah bisa enkripsi 🎉

| Tugas | Command |
|------|---------|
| Buka menu utama | `./gpg-zip-encryption.sh` |
| Enkripsi file | `./gpg-security-suite.sh encrypt file.txt budi@example.com` |
| Dekripsi file | `./gpg-security-suite.sh decrypt file.gpg` |
| Enkripsi folder | `./gpg-security-suite.sh compress-encrypt ~/folder budi@example.com` |
| Dekripsi folder | `./gpg-security-suite.sh decrypt-extract folder.gpg` |
| Lihat keys | `./gpg-security-suite.sh gpg-list` |
| Bantuan | `./gpg-security-suite.sh help` |

---

## 🎓 Tips Lanjutan (Optional)

### Share Encrypted File dengan Orang Lain

```bash
# 1. Minta public key teman
# (Teman menjalankan):
./gpg-security-suite.sh gpg-export-pub teman@example.com

# (Teman send file: teman@example.com_public.asc)

# 2. Import public key teman
./gpg-security-suite.sh gpg-import teman@example.com_public.asc

# 3. Encrypt file untuk teman
./gpg-security-suite.sh encrypt confidential.pdf teman@example.com

# Result: confidential.pdf.gpg

# 4. Kirim file gpg ke teman
# Teman bisa decrypt dengan private key mereka
./gpg-security-suite.sh decrypt confidential.pdf.gpg
```

### Batch Encrypt Banyak File

```bash
# Encrypt semua file .pdf di folder
./gpg-security-suite.sh batch-encrypt ~/documents budi@example.com "*.pdf"

# Hasil: semua .pdf menjadi .pdf.gpg
```

### Test Dulu Sebelum Jalankan

```bash
# Lihat apa yang akan dilakukan tanpa benar-benar eksekusi
./gpg-security-suite.sh --dry-run compress-encrypt ~/documents budi@example.com

# Jika ok, jalankan untuk real
./gpg-security-suite.sh compress-encrypt ~/documents budi@example.com
```

---

## ⚠️ JANGAN LUPA!

```
✅ DO:
- Backup secret key di tempat aman
- Gunakan password yang kuat
- Test backup (decrypt & verify)
- Keep logs
- Regular backup

❌ DON'T:
- Lupa passphrase (tidak ada recovery!)
- Share secret key
- Commit secret key ke Git
- Use weak password
- Delete backup tanpa testing
```

---

## 🆘 Ada Masalah?

### Lupa Passphrase

```
❌ Tidak bisa di-recover
✅ Solusi: Generate key baru atau gunakan backup
```

### GPG Command Not Found

```bash
# Install GPG
sudo apt-get install gnupg  # Ubuntu/Debian
brew install gnupg          # macOS
```

### Permission Denied

```bash
# Fix permissions
chmod 755 gpg-zip-encryption.sh
chmod 755 gpg-security-suite.sh
```

### Passphrase Salah Saat Decrypt

```bash
# Coba lagi, perhatikan CAPS LOCK
# Jika tetap salah, passphrase Anda mungkin berbeda
gpg --decrypt file.gpg
# Akan meminta passphrase dengan prompt
```

---

## 📚 Dokumentasi Lengkap

Jika ingin tahu lebih detail:

1. **TUTORIAL_GPG_LENGKAP.md** - Semua tentang GPG
2. **PANDUAN_PENGGUNAAN.md** - Cara pakai kedua script
3. **CONTOH_COMMAND_SIAP_PAKAI.md** - Banyak contoh command

---

## 🚀 Contoh Paling Sering Digunakan

### Backup Folder Kerja (PALING PENTING)

```bash
# Setiap minggu:
./gpg-security-suite.sh compress-encrypt ~/work budi@example.com

# Simpan hasilnya:
# work_YYYYMMDD_HHMMSS.zip.gpg

# Ke external drive atau cloud
```

### Share Dokumen Terenkripsi Lewat Email

```bash
./gpg-security-suite.sh encrypt document.pdf rekan@example.com

# Kirim: document.pdf.gpg

# Rekan dekripsi:
./gpg-security-suite.sh decrypt document.pdf.gpg
```

### Restore dari Backup

```bash
./gpg-security-suite.sh decrypt-extract work_20240115_143022.zip.gpg

# Folder terekstrak otomatis
```

---

## 🎯 Next Steps

1. **Immediate**: Generate key + backup → 5 menit
2. **Today**: Practice encrypt/decrypt files → 15 menit
3. **This Week**: Create backup routine → 30 menit
4. **This Month**: Learn advanced features → 1 jam

---

## 📞 Recap: Workflow Sederhana

```
DAY 1:
  ✓ Install tools
  ✓ Generate key
  ✓ Backup secret key
  ✓ Test encrypt/decrypt

DAY 2-7:
  ✓ Encrypt important files regularly
  ✓ Practice decrypt
  ✓ Share encrypted files

WEEKLY:
  ✓ Backup important folders
  ✓ Verify backups work
  ✓ Update backup location

MONTHLY:
  ✓ Review encrypted files
  ✓ Renew key if needed
  ✓ Check backup integrity
```

---

## 🏁 Start Here

```bash
cd ~/gpg-work

# Copy scripts
cp /path/to/gpg-zip-encryption.sh .
cp /path/to/gpg-security-suite.sh .
chmod +x *.sh

# Generate key
./gpg-zip-encryption.sh
# Select: 1

# Try encrypt
./gpg-security-suite.sh encrypt test.txt your@email.com

# Try decrypt
./gpg-security-suite.sh decrypt test.txt.gpg

# SUCCESS! 🎉
```

---

#### *Follow Me :*

- [Twitt-X](https://x.com/ALIF101XL)
- [Instagram](https://instagram.com/alif101xl)
- [Facebook](https://facebook.com/ALIF101XL)
- [TikTok](https://tiktok.com/@alif101xl)
- [GitHub Pages](https://alif101xl.github.io)