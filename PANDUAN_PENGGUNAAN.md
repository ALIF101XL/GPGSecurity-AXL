# Panduan Lengkap Penggunaan Script Bash GPG & Enkripsi

## 📋 Daftar File

| File | Deskripsi |
|------|-----------|
| `TUTORIAL_GPG_LENGKAP.md` | Tutorial detail tentang GPG |
| `gpg-zip-encryption.sh` | Script interaktif untuk kompresi + enkripsi |
| `gpg-security-suite.sh` | Script ultra lengkap dengan CLI dan batch processing |

---

## ⚡ Mulai Cepat

### 1. Buat Script Executable

```bash
chmod +x gpg-zip-encryption.sh
chmod +x gpg-security-suite.sh
```

### 2. Jalankan Script
```bash
# Interactive menu (mudah)
./gpg-zip-encryption.sh

# Atau advanced CLI
./gpg-security-suite.sh
./gpg-security-suite.sh interactive
```

---

## 📖 SCRIPT 1: gpg-zip-encryption

Script ini cocok untuk pemula. Interface menu yang user-friendly.

### Setup

```bash
chmod +x gpg-zip-encryption.sh
./gpg-zip-encryption.sh
```

### Menu Options

#### 1. Generate GPG Key Baru

```
Script akan meminta:
- Nama: Budi Santoso
- Email: budi@example.com
- Passphrase: (password rahasia)

Tunggu 1-5 menit hingga key generate selesai
```

#### 2. Lihat Daftar GPG Keys

```
Menampilkan semua public keys yang tersimpan
```

#### 3. Kompresi Folder

```
Input:
- Path folder: /home/user/documents
- Nama file output: documents.zip

Output: documents.zip
```

#### 4. Enkripsi File

```
Input:
- Path file: document.pdf
- Recipient: budi@example.com
- Nama output: (kosongkan untuk default)

Output: document.pdf.gpg
```

#### 5. Dekripsi File

```
Input:
- Path encrypted file: document.pdf.gpg
- Nama output: (kosongkan untuk default)

Output: document.pdf
```

#### 6. Kompresi + Enkripsi (Binary Format)

```
Input:
- Path folder: /path/to/folder
- Recipient: budi@example.com

Process:
1. folder dikompres ke ZIP
2. ZIP dienkripsi dengan GPG

Output: folder_YYYYMMDD_HHMMSS.zip.gpg
```

#### 7. Kompresi + Enkripsi (Armor Format)
Sama seperti #6, tapi output dalam format ASCII (text-based)

```
Output: folder_YYYYMMDD_HHMMSS.zip.asc
```

#### 8. Dekripsi + Extract Folder

```
Input:
- Path encrypted file: folder.zip.gpg
- Path untuk extract: ./

Output: Folder ekstrak di directory
```

### Contoh Skenario Lengkap

**Skenario: Backup folder penting dan enkripsi**

```bash
# Terminal 1: Jalankan script
./gpg-zip-encryption.sh

# Menu: Pilih 1 (Generate key jika belum punya)
# Input nama, email, passphrase

# Menu: Pilih 6 (Kompresi + Enkripsi)
# Input: /home/user/backup
# Input: user@example.com

# Hasil: backup_20240115_143022.zip.gpg

# Untuk kemudian membuka:
# Menu: Pilih 8 (Dekripsi + Extract)
# Input: backup_20240115_143022.zip.gpg
```

---

## 🚀 SCRIPT 2: gpg-security-suite.sh

Script advanced dengan CLI dan batch processing. Lebih powerful!

### Setup

```bash
chmod +x gpg-security-suite.sh

# Jalankan tanpa argument = interactive mode
./gpg-security-suite.sh

# Atau gunakan command langsung
./gpg-security-suite.sh gpg-gen
./gpg-security-suite.sh encrypt /path/to/file user@example.com
```

### Mode 1: Interactive Mode

```bash
./gpg-security-suite.sh
# atau
./gpg-security-suite.sh interactive
```

Menu akan menampilkan 20 pilihan operasi.

### Mode 2: Command Line Interface

#### GPG Key Management

**Generate Key**

```bash
./gpg-security-suite.sh gpg-gen
```

**List Keys**

```bash
./gpg-security-suite.sh gpg-list
./gpg-security-suite.sh gpg-list public
./gpg-security-suite.sh gpg-list secret
./gpg-security-suite.sh gpg-list all
```

**Export Public Key**

```bash
# Prompt input
./gpg-security-suite.sh gpg-export-pub

# Langsung dengan argument
./gpg-security-suite.sh gpg-export-pub user@example.com
./gpg-security-suite.sh gpg-export-pub user@example.com my-key.asc
```

**Export Secret Key**

```bash
# Hati-hati! Secret key adalah sensitif
./gpg-security-suite.sh gpg-export-sec user@example.com secret-key.asc
```

**Import Key**

```bash
./gpg-security-suite.sh gpg-import public-key.asc
```

**Edit Key**

```bash
./gpg-security-suite.sh gpg-edit user@example.com
```

**Delete Key**

```bash
./gpg-security-suite.sh gpg-delete user@example.com
./gpg-security-suite.sh gpg-delete user@example.com secret
```

#### File Encryption/Decryption

**Encrypt File**

```bash
# Interactive
./gpg-security-suite.sh encrypt

# Direct
./gpg-security-suite.sh encrypt document.pdf user@example.com
./gpg-security-suite.sh encrypt document.pdf user@example.com output.gpg
```

**Decrypt File**

```bash
./gpg-security-suite.sh decrypt document.pdf.gpg
./gpg-security-suite.sh decrypt document.pdf.gpg output.pdf
```

#### Compression

**Compress to ZIP**

```bash
./gpg-security-suite.sh compress-zip /path/to/folder
./gpg-security-suite.sh compress-zip /path/to/folder output.zip
```

**Compress to TAR.GZ**

```bash
./gpg-security-suite.sh compress-tar /path/to/folder
./gpg-security-suite.sh compress-tar /path/to/folder output.tar.gz
```

**Extract Archive**

```bash
./gpg-security-suite.sh extract archive.zip
./gpg-security-suite.sh extract archive.zip /output/path
```

#### Combined Operations

**Compress & Encrypt**

```bash
./gpg-security-suite.sh compress-encrypt /path/to/folder user@example.com
./gpg-security-suite.sh compress-encrypt /path/to/folder user@example.com zip
./gpg-security-suite.sh compress-encrypt /path/to/folder user@example.com tar.gz
```

**Decrypt & Extract**

```bash
./gpg-security-suite.sh decrypt-extract archive.zip.gpg
./gpg-security-suite.sh decrypt-extract archive.zip.gpg /output/path
```

#### Batch Operations

**Batch Encrypt**

```bash
# Encrypt semua files di directory
./gpg-security-suite.sh batch-encrypt /path/to/folder user@example.com
./gpg-security-suite.sh batch-encrypt /path/to/folder user@example.com "*.pdf"
```

**Batch Decrypt**

```bash
# Decrypt semua .gpg files
./gpg-security-suite.sh batch-decrypt /path/to/folder
./gpg-security-suite.sh batch-decrypt /path/to/folder "*.asc"
```

#### Utilities

**File Info**

```bash
./gpg-security-suite.sh file-info document.pdf
```

**Help**

```bash
./gpg-security-suite.sh help
./gpg-security-suite.sh --help
```

### Advanced Options

**Debug Mode**

```bash
./gpg-security-suite.sh --debug compress-encrypt /folder user@example.com
```

**Quiet Mode** (no output)

```bash
./gpg-security-suite.sh --quiet encrypt document.pdf user@example.com
```

**Force Mode** (skip confirmations)

```bash
./gpg-security-suite.sh --force decrypt-extract archive.zip.gpg
```

**Dry Run** (preview without actual execution)

```bash
./gpg-security-suite.sh --dry-run compress-encrypt /folder user@example.com
```

**Verbose Mode** (detailed output)

```bash
./gpg-security-suite.sh --verbose batch-encrypt /folder user@example.com
```

### Kombinasi Options

```bash
# Debug + Force + Verbose
./gpg-security-suite.sh --debug --force --verbose encrypt file.txt user@example.com

# Dry-run terlebih dahulu sebelum real execution
./gpg-security-suite.sh --dry-run compress-encrypt /folder user@example.com
./gpg-security-suite.sh compress-encrypt /folder user@example.com

# Quiet mode untuk automation/scripting
./gpg-security-suite.sh --quiet batch-decrypt /encrypted-files
```

---

## 📊 Contoh Use Cases Lengkap

### Use Case 1: Backup Folder Kerja Mingguan

```bash
# Setup sekali saja
./gpg-security-suite.sh gpg-gen
# Input: Nama, Email, Passphrase

# Backup mingguan
./gpg-security-suite.sh compress-encrypt ~/work user@example.com
# Output: work_20240115_143022.zip.gpg

# Simpan di cloud atau external drive

# Untuk restore kemudian:
./gpg-security-suite.sh decrypt-extract work_20240115_143022.zip.gpg ~/restore
```

### Use Case 2: Share File Terenkripsi dengan Rekan Kerja

```bash
# Ambil public key rekan
./gpg-security-suite.sh gpg-import colleague-public-key.asc

# Encrypt file dengan key rekan
./gpg-security-suite.sh encrypt confidential.pdf colleague@example.com

# Send confidential.pdf.gpg ke rekan

# Rekan dapat decrypt dengan private key mereka
./gpg-security-suite.sh decrypt confidential.pdf.gpg
```

### Use Case 3: Backup Banyak Folder Sekaligus

```bash
# Encrypt 10 folder PDF sekaligus
./gpg-security-suite.sh batch-encrypt ~/documents user@example.com "*.pdf"

# Hasil: semua .pdf files menjadi .gpg

# Atau compress dulu baru encrypt
for dir in ~/projects/*/; do
    ./gpg-security-suite.sh compress-encrypt "$dir" user@example.com
done
```

### Use Case 4: Dekripsi Batch Files

```bash
# Download encrypted files dari cloud
# Decrypt semuanya
./gpg-security-suite.sh batch-decrypt ~/downloads

# Extract semua zip sekaligus
for file in ~/downloads/*.zip; do
    ./gpg-security-suite.sh extract "$file" ~/extracted/
done
```

---

## 🔐 Best Practices

### 1. Key Management

```bash
# Backup secret key (jangan lupa!)
./gpg-security-suite.sh gpg-export-sec user@example.com ~/backup/secret-key.asc

# Backup di tempat aman (external drive, cloud pribadi)
# Buat multiple backups

# Jangan pernah share secret key!
# Jangan commit ke git!
```

### 2. Secure Password

```bash
# Saat generate key, gunakan password yang kuat:
# - Minimal 12 karakter
# - Mix dari uppercase, lowercase, numbers, special chars
# - Contoh: MyP@ssw0rd!2024
```

### 3. Testing First

```bash
# Sebelum production, test dengan --dry-run
./gpg-security-suite.sh --dry-run compress-encrypt ~/important user@example.com

# Cek output
ls -lh
```

### 4. Logging

```bash
# Script otomatis membuat log
cat logs/operations.log

# Buat backup log juga
cp logs/operations.log ~/backup/operations_$(date +%Y%m%d).log
```

### 5. Regular Cleanup

```bash
# Jangan leave encrypted files di desktop
# Organize dalam folder terstruktur
mkdir -p ~/encrypted/{archives,documents,backups}

# Move setelah encrypt
mv *.gpg ~/encrypted/backups/
```

---

## ⚠️ Troubleshooting

### Lupa Passphrase

```
❌ Tidak ada cara recover passphrase
✅ Solusi: Generate key baru atau restore dari backup
```

### Key Expired

```bash
# Edit key untuk extend expiration
./gpg-security-suite.sh gpg-edit user@example.com
# Di editor: ketik "expire" lalu ikuti instruksi
```

### Cannot Find Recipient

```bash
# Pastikan key sudah diimport
./gpg-security-suite.sh gpg-list public

# Jika tidak ada, import atau generate baru
./gpg-security-suite.sh gpg-import public-key.asc
```

### Permission Denied

```bash
# Fix permissions
chmod 777 ~/.gnupg
chmod 777 ~/.gnupg/private-keys-v1.d/*
```

### "Not Trusted" Warning

```bash
# Edit key dan set trust level
./gpg-security-suite.sh gpg-edit user@example.com
# Di editor: ketik "trust" dan pilih level
```

---

## 📈 Performance Tips

### Large Files

```bash
# Untuk file besar (>1GB), gunakan tar.bz2 (lebih kecil)
./gpg-security-suite.sh compress-tar /huge-folder tar.bz2

# Lalu encrypt
./gpg-security-suite.sh encrypt huge-folder.tar.bz2 user@example.com
```

### Batch Processing Banyak Files

```bash
# Gunakan loop untuk avoid memory issues
for file in /folder/file_*.txt; do
    ./gpg-security-suite.sh --quiet encrypt "$file" user@example.com
done
```

### Monitoring Progress

```bash
# Untuk batch ops, enable verbose
./gpg-security-suite.sh --verbose batch-encrypt /big-folder user@example.com

# Check logs real-time
tail -f logs/operations.log
```

---

## 🔄 Integration Contoh

### Dengan Cron (Automatic Backup)

```bash
# Add ke crontab
crontab -e

# Tambahkan:
# Backup setiap Minggu jam 2 pagi
0 2 * * 0 /home/user/gpg-security-suite.sh --quiet compress-encrypt /important user@example.com && mv *.gpg /backup/

# Cleanup old backups (keep last 4 weeks)
0 3 * * 0 find /backup -name "*.gpg" -mtime +28 -delete
```

### Dengan Find

```bash
# Encrypt semua .pdf files modified dalam 7 hari terakhir
find ~/documents -name "*.pdf" -mtime -7 | while read file; do
    ./gpg-security-suite.sh encrypt "$file" user@example.com
done
```

### Dengan Notification

```bash
# Encrypt dan send notification
./gpg-security-suite.sh compress-encrypt ~/backup user@example.com && \
echo "Backup encrypted successfully!" | mail -s "Backup Status" user@example.com
```

---

## 📝 Cheat Sheet

| Task | Command |
|------|---------|
| Generate key | `./gpg-zip-encryption.sh` → Menu 1 |
| Encrypt file | `./gpg-security-suite.sh encrypt file.txt user@com` |
| Decrypt file | `./gpg-security-suite.sh decrypt file.gpg` |
| Kompresi+Encrypt | `./gpg-security-suite.sh compress-encrypt /folder user@com` |
| Decrypt+Extract | `./gpg-security-suite.sh decrypt-extract archive.gpg` |
| List keys | `./gpg-security-suite.sh gpg-list` |
| Export key | `./gpg-security-suite.sh gpg-export-pub user@com` |
| Batch encrypt | `./gpg-security-suite.sh batch-encrypt /dir user@com` |
| Dry run | `./gpg-security-suite.sh --dry-run compress-encrypt /dir user` |
| Help | `./gpg-security-suite.sh help` |

---

## 🎓 Kesimpulan

Gunakan script ini untuk:
- ✅ Secure backup
- ✅ Share file terenkripsi
- ✅ Batch processing
- ✅ Automation dengan cron/script lain
- ✅ Key management

Jangan:
- ❌ Share secret key
- ❌ Lupa passphrase (tidak ada recovery)
- ❌ Simpan encrypted files tanpa backup
- ❌ Gunakan weak password

**Happy encrypting! 🔐**

#### *Follow Me :*

- [Twitt-X](https://x.com/ALIF101XL)
- [Instagram](https://instagram.com/alif101xl)
- [Facebook](https://facebook.com/ALIF101XL)
- [TikTok](https://tiktok.com/@alif101xl)
- [GitHub Pages](https://alif101xl.github.io)
