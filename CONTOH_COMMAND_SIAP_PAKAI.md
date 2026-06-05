# Contoh Command Lengkap - Siap Pakai

Kumpulan command lengkap yang bisa langsung di-copy dan digunakan.

---

## 1️⃣ SETUP AWAL

### Install Dependencies

```bash
# Linux (Debian/Ubuntu)
sudo apt-get update
sudo apt-get install gnupg zip unzip tar

# Linux (RedHat/CentOS)
sudo yum install gnupg zip unzip tar

# macOS
brew install gnupg
```

### Buat Script Executable

```bash
chmod 777 gpg-zip-encryption.sh
chmod 777 gpg-security-suite.sh

# Test
./gpg-zip-encryption.sh --help 2>/dev/null || echo "Ready to use"
./gpg-security-suite.sh --help
```

### Create Working Directory

```bash
mkdir -p ~/gpg-work
cd ~/gpg-work

# Create subdirectories
mkdir -p {keys,encrypted,output,logs}
```

---

## 2️⃣ GENERATE FIRST KEY

### Method 1: Interactive (Easy)

```bash
./gpg-zip-encryption.sh
# Menu -> 1. Generate GPG Key Baru
# Follow prompts
```

### Method 2: Command Line (Advanced)

```bash
./gpg-security-suite.sh gpg-gen
# Atau langsung dengan batch
gpg --batch --generate-key <<EOF
Key-Type: RSA
Key-Length: 4096
Name-Real: Your Name
Name-Email: your.email@example.com
Expire-Date: 1y
Passphrase: YourSecurePassword123!
%commit
%echo done
EOF
```

### Verify Key Created

```bash
gpg --list-keys your.email@example.com
```

---

## 3️⃣ SIMPLE FILE ENCRYPTION

### Encrypt Single File

```bash
# Binary format (.gpg)
gpg --encrypt --recipient your.email@example.com document.pdf

# Result: document.pdf.gpg

# Or use script
./gpg-security-suite.sh encrypt document.pdf your.email@example.com
```

### Encrypt dengan Output Tertentu

```bash
gpg --encrypt --recipient your.email@example.com \
    --output secret.gpg document.pdf
```

### Encrypt dalam Format ASCII (Text-based)

```bash
gpg --armor --encrypt --recipient your.email@example.com document.pdf
# Result: document.pdf.asc (bisa di-paste ke text)
```

### Decrypt

```bash
# Binary format
gpg --decrypt --output document.pdf document.pdf.gpg

# Or with script
./gpg-security-suite.sh decrypt document.pdf.gpg

# View content tanpa save
gpg --decrypt document.pdf.gpg
```

---

## 4️⃣ FOLDER COMPRESSION & ENCRYPTION

### Method 1: Using gpg-zip-encryption

```bash
./gpg-zip-encryption.sh
# Menu 6: Kompresi Folder + Enkripsi (Binary)
# Input: /path/to/folder, recipient email

# Result: folder_YYYYMMDD_HHMMSS.zip.gpg
```

### Method 2: Using gpg-security-suite

```bash
# Compress + Encrypt (one command)
./gpg-security-suite.sh compress-encrypt ~/my-folder your.email@example.com

# Or with TAR.GZ format
./gpg-security-suite.sh compress-encrypt ~/my-folder your.email@example.com tar.gz
```

### Method 3: Manual (Step by Step)

```bash
# Step 1: Compress folder to ZIP
zip -r -9 backup.zip /path/to/folder/

# Step 2: Encrypt ZIP
gpg --encrypt --recipient your.email@example.com backup.zip

# Result: backup.zip.gpg

# Optional: Delete original files
rm -rf /path/to/folder/
rm backup.zip
```

### Decrypt & Extract

```bash
# Using script
./gpg-security-suite.sh decrypt-extract backup.zip.gpg

# Manual method:
# Step 1: Decrypt
gpg --decrypt --output backup.zip backup.zip.gpg

# Step 2: Extract
unzip backup.zip

# Optional: Cleanup
rm backup.zip.gpg backup.zip
```

---

## 5️⃣ BATCH OPERATIONS

### Encrypt Multiple Files

```bash
# Method 1: Loop
for file in ~/documents/*.pdf; do
    gpg --encrypt --recipient your.email@example.com "$file"
done

# Method 2: Using script
./gpg-security-suite.sh batch-encrypt ~/documents your.email@example.com

# Method 3: Specific pattern
./gpg-security-suite.sh batch-encrypt ~/documents your.email@example.com "*.txt"
```

### Decrypt Multiple Files

```bash
# Method 1: Loop
for file in ~/encrypted/*.gpg; do
    gpg --decrypt --output "${file%.gpg}" "$file"
done

# Method 2: Using script
./gpg-security-suite.sh batch-decrypt ~/encrypted
```

### Encrypt All Files in Subdirectories

```bash
# Recursive encryption
find ~/documents -type f ! -name "*.gpg" | while read file; do
    gpg --encrypt --recipient your.email@example.com "$file"
done
```

---

## 6️⃣ KEY MANAGEMENT

### List All Keys

```bash
# Public keys
gpg --list-keys

# Secret keys
gpg --list-secret-keys

# With script
./gpg-security-suite.sh gpg-list all
```

### View Specific Key Details

```bash
gpg --list-keys --with-subkey-fingerprint your.email@example.com

# Or with colors and detail
gpg --list-keys --with-colons your.email@example.com
```

### Export Public Key (Share with Others)

```bash
# ASCII format (recommended for sharing)
gpg --armor --export your.email@example.com > my-public-key.asc

# Or use script
./gpg-security-suite.sh gpg-export-pub your.email@example.com my-key.asc

# Check content
cat my-public-key.asc
```

### Export Secret Key (Backup Only!)

```bash
# ⚠️ DANGER! Keep this safe!
gpg --armor --export-secret-keys your.email@example.com > my-secret-key.asc

# Secure it
chmod 600 my-secret-key.asc

# Or use script
./gpg-security-suite.sh gpg-export-sec your.email@example.com

# Back up to external drive/cloud
cp my-secret-key.asc /external-drive/backup/
```

### Import Public Key from Others

```bash
# From file
gpg --import colleague-public-key.asc

# Or use script
./gpg-security-suite.sh gpg-import colleague-public-key.asc

# Verify import
gpg --list-keys colleague@example.com
```

### Import Secret Key (From Backup)

```bash
# Restore from backup
gpg --import my-secret-key.asc

# Verify
gpg --list-secret-keys your.email@example.com
```

### Edit Key (Trust, Expiration, etc)

```bash
# Interactive editor
gpg --edit-key your.email@example.com

# Commands:
# trust    - Change trust level
# expire   - Change expiration date
# passwd   - Change passphrase
# adduid   - Add user ID
# save     - Save changes

# Or use script
./gpg-security-suite.sh gpg-edit your.email@example.com
```

### Delete Key

```bash
# Delete public key
gpg --delete-key your.email@example.com

# Delete secret key
gpg --delete-secret-key your.email@example.com

# With script
./gpg-security-suite.sh gpg-delete your.email@example.com secret
```

---

## 7️⃣ SIGN & VERIFY (Digital Signature)

### Create Signature

```bash
# Detached signature (separate .asc file)
gpg --detach-sign --armor document.pdf
# Result: document.pdf.asc + document.pdf

# Cleartext signature (all in one file)
gpg --clear-sign document.txt
# Result: document.txt.asc
```

### Verify Signature

```bash
# Verify detached signature
gpg --verify document.pdf.asc document.pdf

# Output: "Good signature from..."
```

### Sign & Encrypt Together

```bash
gpg --sign --encrypt --recipient their@email.com --output secret.gpg document.pdf

# This signs with YOUR key and encrypts with THEIR key
```

---

## 8️⃣ ADVANCED SCENARIOS

### Scenario 1: Backup Weekly with Encryption

```bash
#!/bin/bash
# Weekly backup script

BACKUP_DIR="$HOME/backup_$(date +%Y%m%d_%H%M%S)"
EMAIL="your.email@example.com"
BACKUP_DEST="/external-drive/backups"

# Create backup
mkdir -p "$BACKUP_DIR"
cp -r ~/important-files/* "$BACKUP_DIR/"

# Compress
zip -r -9 "$BACKUP_DIR.zip" "$BACKUP_DIR"

# Encrypt
gpg --encrypt --recipient "$EMAIL" "$BACKUP_DIR.zip"

# Move to backup location
mv "$BACKUP_DIR.zip.gpg" "$BACKUP_DEST/"

# Cleanup
rm -rf "$BACKUP_DIR" "$BACKUP_DIR.zip"

echo "Backup completed: $BACKUP_DEST/$BACKUP_DIR.zip.gpg"
```

Save as: `backup.sh`

```bash
chmod +x backup.sh
./backup.sh

# Schedule with cron (daily at 2 AM)
(crontab -l 2>/dev/null; echo "0 2 * * * $HOME/backup.sh") | crontab -
```

### Scenario 2: Share Encrypted File with Team

```bash
# 1. Get team member's public key
gpg --import john-public-key.asc
gpg --import jane-public-key.asc

# 2. Encrypt for multiple recipients
gpg --encrypt \
    --recipient john@company.com \
    --recipient jane@company.com \
    --output confidential.gpg \
    confidential.pdf

# 3. Send encrypted file
scp confidential.gpg john@server.com:/downloads/

# Recipients can decrypt with their private keys
gpg --decrypt confidential.gpg
```

### Scenario 3: Encrypt Entire Project Folder

```bash
# Method 1: Using script
cd /path/to/project
/path/to/gpg-security-suite.sh compress-encrypt . your@email.com

# Method 2: Manual
cd /path/to
zip -r -9 project.zip project/
gpg --encrypt --recipient your@email.com project.zip
rm -r project/ project.zip

# Result: project.zip.gpg (fully encrypted)
```

### Scenario 4: Batch Encrypt Files from Cloud Download

```bash
# You receive 50 encrypted files from cloud
cd ~/Downloads

# Decrypt all at once
for file in *.gpg; do
    echo "Decrypting $file..."
    gpg --decrypt --output "${file%.gpg}" "$file"
done

# Extract all ZIP files
for file in *.zip; do
    unzip "$file" -d "${file%.zip}/"
done

# Cleanup
rm *.gpg *.zip
```

---

## 9️⃣ ADVANCED FLAGS & OPTIONS

### Encryption Options

```bash
# Trust without warning
gpg --trust-model always --encrypt --recipient email@com file.txt

# Specify algorithm
gpg --cipher-algo AES256 --encrypt --recipient email@com file.txt

# Compression level (0-9, 9=best)
gpg --compress-level 9 --encrypt --recipient email@com file.txt

# Combine multiple options
gpg --trust-model always \
    --cipher-algo AES256 \
    --compress-level 9 \
    --armor \
    --encrypt \
    --recipient email@com \
    --output secret.asc \
    file.txt
```

### Using Script with Flags

```bash
# Dry run (preview without executing)
./gpg-security-suite.sh --dry-run compress-encrypt ~/folder your@email.com

# Debug mode
./gpg-security-suite.sh --debug encrypt file.txt your@email.com

# Force (skip confirmations)
./gpg-security-suite.sh --force batch-decrypt /folder

# Quiet (minimal output)
./gpg-security-suite.sh --quiet encrypt file.txt your@email.com

# Combine flags
./gpg-security-suite.sh --dry-run --debug --force compress-encrypt ~/data your@email.com
```

---

## 🔟 TROUBLESHOOTING COMMANDS

### Check Installation

```bash
gpg --version
zip --version
unzip --version
tar --version
```

### Fix GPG Home Permissions

```bash
chmod 777 ~/.gnupg
chmod 777 ~/.gnupg/private-keys-v1.d/*
chmod 777 ~/.gnupg/pubring.gpg*
```

### Clear GPG Cache

```bash
# Clear GPG agent cache
gpgconf --kill gpg-agent

# Restart
gpg --version
```

### Check File Type

```bash
# Verify what kind of file
file document.pdf.gpg
file backup.zip.asc
file archive.tar.gz

# View GPG packets
gpg --list-packets document.gpg | head -20
```

### Find Unencrypted Files

```bash
# Find all files that are NOT encrypted
find ~/documents -type f ! -name "*.gpg" ! -name "*.asc" -ls

# Count them
find ~/documents -type f ! -name "*.gpg" ! -name "*.asc" | wc -l
```

### List Large Encrypted Files

```bash
find . -name "*.gpg" -size +100M -exec ls -lh {} \;
```

---

## 1️⃣1️⃣ ONE-LINER COMMANDS

### Quick Encrypt

```bash
gpg --encrypt --recipient your@email.com file.txt && rm file.txt
```

### Quick Decrypt

```bash
gpg --decrypt file.gpg > file.txt
```

### Encrypt to Clipboard (macOS)

```bash
cat file.txt | gpg --encrypt --armor --recipient your@email.com | pbcopy
```

### Decrypt from Clipboard (macOS)

```bash
pbpaste | gpg --decrypt > file.txt
```

### Encrypt Directory

```bash
tar czf - folder/ | gpg --encrypt --recipient your@email.com --output folder.tar.gz.gpg
```

### Decrypt Directory

```bash
gpg --decrypt folder.tar.gz.gpg | tar xzf -
```

### Count Files in Encrypted Archive

```bash
gpg --decrypt archive.tar.gz.gpg | tar tzf - | wc -l
```

### Find Password in Encrypted File

```bash
gpg --decrypt passwords.asc | grep -i "gmail"
```

---

## 1️⃣2️⃣ BACKUP STRATEGY

### Full Key Backup

```bash
# Backup directory
mkdir -p ~/secure-backup/gpg-keys

# Export everything
gpg --armor --export-secret-keys > ~/secure-backup/gpg-keys/secret.asc
gpg --armor --export > ~/secure-backup/gpg-keys/public.asc

# Backup entire .gnupg directory
tar czf ~/secure-backup/gpg-keys/gnupg-full.tar.gz ~/.gnupg/

# Copy to external drive
cp -r ~/secure-backup/gpg-keys/ /external-drive/backup/

# Verify integrity
md5sum ~/secure-backup/gpg-keys/* > ~/secure-backup/gpg-keys/CHECKSUMS
```

### Restore from Backup

```bash
# Restore keys
gpg --import ~/secure-backup/gpg-keys/secret.asc
gpg --import ~/secure-backup/gpg-keys/public.asc

# Or restore full backup
tar xzf ~/secure-backup/gpg-keys/gnupg-full.tar.gz -C ~/

# Verify restored keys
gpg --list-secret-keys
```

---

## 1️⃣3️⃣ PERFORMANCE TIPS

### For Large Files (> 1GB)

```bash
# Use BZIP2 compression (better ratio)
tar cjf large-backup.tar.bz2 /huge-folder/

# Then encrypt
gpg --encrypt --recipient your@email.com large-backup.tar.bz2

# For faster but larger: use GZIP
tar czf large-backup.tar.gz /huge-folder/
```

### For Many Small Files

```bash
# Tar them first (faster than zipping many files)
tar cf files.tar /folder/with/many/files/

# Then encrypt
gpg --encrypt --recipient your@email.com files.tar
```

### Parallel Encryption (if you have multiple cores)

```bash
# Use GNU Parallel
find ~/documents -type f ! -name "*.gpg" | \
    parallel gpg --encrypt --recipient your@email.com {}
```

---

## ✅ CHECKLIST SEBELUM PRODUCTION

- [ ] Install GPG, zip, tar
- [ ] Generate test key
- [ ] Test encrypt file
- [ ] Test decrypt file
- [ ] Test compress + encrypt
- [ ] Test decrypt + extract
- [ ] Backup secret key
- [ ] Test restore from backup
- [ ] Create backup script
- [ ] Schedule with cron
- [ ] Test automated backup
- [ ] Verify log files
- [ ] Document process
- [ ] Train team members

---

## 📝 QUICK NOTES

- **Passphrase adalah key**: Jangan lupa! Tidak ada recovery!
- **Secret Key**: Jangan pernah share, backup di tempat aman
- **Expiration**: Set untuk 1-2 tahun, then renew
- **Trust Level**: Verify fingerprint sebelum trust
- **Backup**: Regular backup secret keys (offline)
- **Testing**: Always test dengan --dry-run dulu
- **Logging**: Check logs untuk audit trail
- **Performance**: TAR lebih cepat dari ZIP untuk banyak files

---

**Happy Encrypting! 🔐**

#### *Follow Me :*

- [Twitt-X](https://x.com/ALIF101XL)
- [Instagram](https://instagram.com/alif101xl)
- [Facebook](https://facebook.com/ALIF101XL)
- [TikTok](https://tiktok.com/@alif101xl)
- [GitHub Pages](https://alif101xl.github.io)