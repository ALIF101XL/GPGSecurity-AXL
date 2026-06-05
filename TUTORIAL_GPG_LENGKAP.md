# Tutorial Lengkap GPG (GNU Privacy Guard)

## Daftar Isi
1. [Pengenalan GPG](#pengenalan-gpg)
2. [Instalasi](#instalasi)
3. [Generate Key Pair](#generate-key-pair)
4. [Mengelola Key](#mengelola-key)
5. [Enkripsi File](#enkripsi-file)
6. [Dekripsi File](#dekripsi-file)
7. [Tanda Tangan Digital](#tanda-tangan-digital)
8. [Export & Import Key](#export--import-key)
9. [Best Practices](#best-practices)

---

## Pengenalan GPG

GPG (GNU Privacy Guard) adalah program enkripsi open-source yang menggunakan standar OpenPGP. GPG memungkinkan Anda untuk:
- **Enkripsi file/data**: Melindungi data dari akses tidak sah
- **Dekripsi file/data**: Membuka file yang terenkripsi
- **Tanda tangan digital**: Membuktikan keaslian dan integritas dokumen
- **Manajemen kunci**: Mengelola pasangan kunci publik-pribadi

---

## Instalasi

### Pada Linux (Debian/Ubuntu)

```bash
sudo apt-get update
sudo apt-get install gnupg
```

### Pada Linux (RedHat/CentOS)

```bash
sudo yum install gnupg
```

### Pada macOS

```bash
brew install gnupg
```

### Verifikasi Instalasi

```bash
gpg --version
```

---

## Generate Key Pair

### Membuat Key Pair Baru

**Metode 1: Interactive Mode (Mudah)**

```bash
gpg --gen-key
```

**Metode 2: Full Control Mode (Lebih Detail)**

```bash
gpg --full-generate-key
```

### Langkah-langkah Generate Key:

1. Pilih jenis key:
   - Pilih opsi 1 (RSA) untuk enkripsi dan signing

2. Ukuran key:
   - Minimum: 2048 bit
   - Recommended: 4096 bit (lebih aman)
   - 
   ```bash
   Pilih: 4096
   ```

3. Validitas key:
   - 0 = tidak pernah expired (tidak disarankan)
   - 1y = 1 tahun
   - 2y = 2 tahun
   
   ```bash
   Pilih: 1y
   ```

4. Konfirmasi: Ketik `y` untuk lanjut

5. Input data personal:

   ```
   Nama Lengkap: Budi Santoso
   Email: budi@example.com
   Komentar: Work Key
   ```

6. Input passphrase (password):
   - Gunakan password yang kuat
   - Jangan pernah lupa password ini!

7. Tunggu proses generasi (bisa 1-5 menit)

### Contoh Command Lengkap:

```bash
gpg --batch --generate-key <<EOF
Key-Type: RSA
Key-Length: 4096
Name-Real: Budi Santoso
Name-Email: budi@example.com
Expire-Date: 1y
Passphrase: MySecurePassword123
%commit
%echo done
EOF
```

---

## Mengelola Key

### Melihat Daftar Public Key

```bash
gpg --list-keys
```

Output:

```
/home/user/.gnupg/pubring.gpg
------------------------------
pub   rsa4096 2024-01-15 [SC] [expires: 2025-01-15]
      ABCD1234567890ABCD1234567890ABCD12345678
uid           [ultimate] Budi Santoso <budi@example.com>
sub   rsa4096 2024-01-15 [E] [expires: 2025-01-15]
      1234ABCD1234ABCD1234ABCD1234ABCD12345678
```

### Melihat Daftar Private Key

```bash
gpg --list-secret-keys
```

### Melihat Detail Key Spesifik

```bash
gpg --list-keys --with-colons budi@example.com
```

### Mengedit Key

```bash
gpg --edit-key budi@example.com
```

Command dalam edit mode:
- `adduid`: Tambah user ID
- `addphoto`: Tambah foto
- `expire`: Ubah tanggal expired
- `passwd`: Ubah passphrase
- `save`: Simpan perubahan
- `quit`: Keluar

### Menghapus Key

```bash
# Hapus public key
gpg --delete-key budi@example.com

# Hapus secret key (confirm)
gpg --delete-secret-key budi@example.com
```

---

## Enkripsi File

### Enkripsi dengan Public Key (Untuk Recipient)

**Format dasar:**

```bash
gpg --encrypt --recipient budi@example.com --output file.gpg file.txt
```

**Variasi:**

```bash
# Enkripsi tanpa output (generate file.txt.gpg otomatis)
gpg --encrypt --recipient budi@example.com file.txt

# Multiple recipients
gpg --encrypt --recipient budi@example.com --recipient andi@example.com file.txt

# Armor format (text-based, bisa di-paste)
gpg --armor --encrypt --recipient budi@example.com file.txt

# Dengan compression
gpg --compress-level 9 --encrypt --recipient budi@example.com file.txt

# Sign dan encrypt sekaligus
gpg --sign --encrypt --recipient budi@example.com file.txt

# Trust model (skip confirmation)
gpg --trust-model always --encrypt --recipient budi@example.com file.txt
```

### Encrypt Folder dengan ZIP

**Step 1: Kompresi folder**

```bash
zip -r folder.zip /path/to/folder/
```

**Step 2: Enkripsi ZIP**

```bash
gpg --encrypt --recipient budi@example.com folder.zip
```

**Hasil:** `folder.zip.gpg` (file terenkripsi)

### Contoh Lengkap:

```bash
# Enkripsi file dengan armor format (pretty-printed)
gpg --armor --encrypt --recipient budi@example.com sensitive-data.txt

# Output: sensitive-data.txt.asc
# Isi file adalah text ASCII yang bisa di-paste
```

---

## Dekripsi File

### Dekripsi File GPG

**Format dasar:**

```bash
gpg --decrypt file.gpg > output.txt
```

**Variasi:**

```bash
# Dekripsi dan simpan otomatis
gpg --output output.txt --decrypt file.gpg

# Dekripsi tanpa output (hanya view)
gpg --decrypt file.gpg

# Dekripsi dengan specific key
gpg --decrypt --default-key budi@example.com file.gpg

# Dekripsi quiet mode (minimal output)
gpg --quiet --decrypt file.gpg > output.txt
```

### Dekripsi & Extract Folder

```bash
# Step 1: Dekripsi
gpg --decrypt folder.zip.gpg > folder.zip

# Step 2: Extract
unzip folder.zip

# Atau langsung pipeline
gpg --decrypt folder.zip.gpg | unzip -
```

### Interactive Decryption (Dengan Prompt Passphrase)

```bash
# GPG akan meminta passphrase
gpg --decrypt encrypted-file.gpg
```

---

## Tanda Tangan Digital

### Sign File (Detached Signature)

```bash
# Buat signature file terpisah
gpg --detach-sign --armor file.txt

# Output: file.txt.asc (signature file)
```

**Struktur:**

```
file.txt        (original file)
file.txt.asc    (signature file)
```

### Sign & Encrypt (Combined)

```bash
gpg --sign --encrypt --recipient budi@example.com file.txt
# Output: file.txt.gpg (combined signed & encrypted)
```

### Verify Signature

```bash
# Verify detached signature
gpg --verify file.txt.asc file.txt

# Output sukses:
# gpg: Signature made Mon 15 Jan 2024 10:30:45 AM WIB
# gpg: Good signature from "Budi Santoso <budi@example.com>"
```

### Clear Sign (Sign + Readable Format)

```bash
gpg --clear-sign file.txt
# Output: file.txt.asc (readable, signature included)
```

---

## Export & Import Key

### Export Public Key

```bash
# ASCII format (shareable)
gpg --armor --export budi@example.com > public-key.asc

# Binary format
gpg --export budi@example.com > public-key.gpg

# Export all keys
gpg --armor --export > all-public-keys.asc
```

### Export Secret Key (HATI-HATI!)

```bash
# ASCII format
gpg --armor --export-secret-keys budi@example.com > secret-key.asc

# JANGAN SHARE SECRET KEY INI!
# Simpan di tempat aman
chmod 600 secret-key.asc
```

### Import Key

```bash
# Import public key
gpg --import public-key.asc

# Import secret key
gpg --import secret-key.asc

# Import multiple keys
gpg --import *.asc

# Verify import
gpg --list-keys
```

### Trust Imported Key

```bash
# Edit key
gpg --edit-key budi@example.com

# Dalam editor, ketik: trust
# Pilih level (4 = ultimate)
# Ketik: save
```

---

## Encryption Key Management

### Backup Key

```bash
# Backup secret keys
gpg --armor --export-secret-keys > backup-secret-keys.asc

# Backup public keys
gpg --armor --export > backup-public-keys.asc

# Backup keyrings (full)
cp -r ~/.gnupg ~/gnupg-backup/
```

### Restore dari Backup

```bash
# Restore keys
gpg --import ~/gnupg-backup/private-keys.asc

# Restore full keyrings
cp -r ~/gnupg-backup/.gnupg ~/
```

### Change Passphrase

```bash
gpg --edit-key budi@example.com
# Ketik: passwd
# Masukkan old passphrase
# Masukkan new passphrase
# Ketik: save
```

---

## Advanced Features

### Batch Encryption Multiple Files

```bash
# Encrypt semua .txt files
for file in *.txt; do
    gpg --encrypt --recipient budi@example.com "$file"
done
```

### Batch Decryption

```bash
# Decrypt semua .gpg files
for file in *.gpg; do
    gpg --decrypt --output "${file%.gpg}" "$file"
done
```

### Encrypt Stdin/Stdout

```bash
# Encrypt dari pipe
echo "Secret message" | gpg --encrypt --armor --recipient budi@example.com

# Decrypt dari pipe
cat secret.asc | gpg --decrypt
```

### Verify File Integrity

```bash
# Create hash
sha256sum file.txt > file.txt.sha256
gpg --sign file.txt.sha256

# Verify later
gpg --verify file.txt.sha256.asc
sha256sum --check file.txt.sha256
```

---

## Best Practices

### 1. Key Security
- ✅ Gunakan password yang kuat (min 12 karakter)
- ✅ Backup secret key di tempat aman (offline)
- ✅ Gunakan key dengan ukuran 4096-bit
- ❌ Jangan share secret key dengan siapapun
- ❌ Jangan upload secret key ke internet

### 2. Key Expiration
- ✅ Set expiration date (1-2 tahun)
- ✅ Renew key sebelum expired
- ✅ Keep track of key expiration

### 3. Trust & Verification
- ✅ Verify key fingerprint via trusted channel
- ✅ Sign key dari people yang Anda percaya
- ✅ Use Web of Trust
- ❌ Jangan trust key tanpa verify

### 4. Daily Operations
- ✅ Encrypt sensitive data sebelum share
- ✅ Sign penting messages
- ✅ Backup keys secara berkala
- ❌ Jangan simpan passphrase di plain text

### 5. Backup & Recovery
```bash
# Complete backup
tar czf gpg-backup.tar.gz ~/.gnupg/

# Encrypt backup
gpg --symmetric --cipher-algo AES256 gpg-backup.tar.gz

# Restore
tar xzf gpg-backup.tar.gz -C ~/
```

---

## Troubleshooting

### Lupa Passphrase
❌ **Tidak ada cara untuk recover passphrase**
- ✅ Solusi: Generate key baru, atau restore dari backup

### Key Expired

```bash
# Extend expiration
gpg --edit-key budi@example.com
# Ketik: expire
# Masukkan durasi baru
# Ketik: save
```

### Cannot Encrypt (Key Not Found)

```bash
# Verify key exists
gpg --list-keys budi@example.com

# Jika tidak ada, import atau generate baru
gpg --gen-key
```

### Permission Denied

```bash
# Fix permission ~/.gnupg
chmod 777 ~/.gnupg
chmod 777 ~/.gnupg/private-keys-v1.d/*
```

---

## Quick Reference

| Task | Command |
|------|---------|
| Generate key | `gpg --gen-key` |
| List keys | `gpg --list-keys` |
| Encrypt | `gpg --encrypt --recipient email@com file.txt` |
| Decrypt | `gpg --decrypt file.gpg` |
| Sign | `gpg --sign file.txt` |
| Verify | `gpg --verify file.asc` |
| Export public | `gpg --armor --export email@com > key.asc` |
| Import | `gpg --import key.asc` |
| Edit key | `gpg --edit-key email@com` |
| Delete key | `gpg --delete-key email@com` |

---

## Kesimpulan

GPG adalah tools powerful untuk security. Dengan memahami konsep-konsep di atas, Anda dapat:
- 🔐 Melindungi data sensitif
- ✍️ Membuktikan identitas digital
- 🔑 Mengelola kunci dengan aman
- 📦 Berbagi file terenkripsi dengan aman

Praktikkan langkah demi langkah dan selalu ingat: **Security adalah prioritas!**


#### *Follow Me :*

- [Twitt-X](https://x.com/ALIF101XL)
- [Instagram](https://instagram.com/alif101xl)
- [Facebook](https://facebook.com/ALIF101XL)
- [TikTok](https://tiktok.com/@alif101xl)
- [GitHub Pages](https://alif101xl.github.io)
