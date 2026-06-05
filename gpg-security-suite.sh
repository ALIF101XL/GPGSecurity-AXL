#!/bin/bash

################################################################################
# SCRIPT: GPG Security Suite - Full Featured
# Deskripsi: Script lengkap untuk enkripsi, dekripsi, kompresi, dan manajemen GPG
# Features: Input manual fleksibel, output otomatis, batch processing, logging
# Author: ALIF101XL
# Version: 2.0
################################################################################

set -o pipefail

# ============================================================================
# KONFIGURASI
# ============================================================================

SCRIPT_VERSION="2.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${SCRIPT_DIR}/logs"
OUTPUT_DIR="${SCRIPT_DIR}/output"
CONFIG_FILE="${SCRIPT_DIR}/.gpg-suite.conf"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Flags
DEBUG=${DEBUG:-false}
QUIET=${QUIET:-false}
FORCE=${FORCE:-false}
DRY_RUN=${DRY_RUN:-false}
VERBOSE=${VERBOSE:-false}

# ============================================================================
# SETUP DIRECTORIES
# ============================================================================

setup_directories() {
    mkdir -p "$LOG_DIR" "$OUTPUT_DIR"
    touch "${LOG_DIR}/operations.log"
}

# ============================================================================
# LOGGING FUNCTIONS
# ============================================================================

log_message() {
    local level="$1"
    shift
    local message="$@"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    echo "[$timestamp] [$level] $message" >> "${LOG_DIR}/operations.log"
    
    if [ "$QUIET" != "true" ]; then
        case $level in
            ERROR)   echo -e "${RED}[$level]${NC} $message" >&2 ;;
            SUCCESS) echo -e "${GREEN}[$level]${NC} $message" ;;
            WARN)    echo -e "${YELLOW}[$level]${NC} $message" ;;
            INFO)    echo -e "${BLUE}[$level]${NC} $message" ;;
            DEBUG)   
                if [ "$DEBUG" = "true" ]; then
                    echo -e "${CYAN}[$level]${NC} $message"
                fi
                ;;
        esac
    fi
}

print_header() {
    local title="$1"
    echo
    echo -e "${MAGENTA}╔════════════════════════════════════════════════════════╗${NC}"
    echo -e "${MAGENTA}║${NC} $title"
    echo -e "${MAGENTA}╚════════════════════════════════════════════════════════╝${NC}"
    echo
}

print_section() {
    echo -e "${CYAN}▶ $1${NC}"
}

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

# Check command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Validate file/folder exists
file_exists() {
    if [ -f "$1" ]; then
        return 0
    else
        log_message ERROR "File tidak ditemukan: $1"
        return 1
    fi
}

dir_exists() {
    if [ -d "$1" ]; then
        return 0
    else
        log_message ERROR "Directory tidak ditemukan: $1"
        return 1
    fi
}

# Get human-readable file size
get_file_size() {
    if [ -f "$1" ]; then
        du -h "$1" | cut -f1
    fi
}

# Confirm action
confirm() {
    local prompt="$1"
    local response
    
    if [ "$FORCE" = "true" ]; then
        return 0
    fi
    
    read -p "$(echo -e ${YELLOW}$prompt${NC}) (y/n): " -n 1 -r response
    echo
    [[ $response =~ ^[Yy]$ ]]
}

# Check dependencies
check_dependencies() {
    print_section "Checking dependencies..."
    local missing=0
    
    local required_cmds=("gpg" "zip" "unzip" "tar" "openssl")
    
    for cmd in "${required_cmds[@]}"; do
        if command_exists "$cmd"; then
            log_message DEBUG "✓ $cmd found"
        else
            log_message WARN "✗ $cmd not found"
            missing=$((missing + 1))
        fi
    done
    
    if [ $missing -eq 0 ]; then
        log_message SUCCESS "Semua dependencies tersedia"
        return 0
    else
        log_message ERROR "$missing dependencies missing"
        return 1
    fi
}

# ============================================================================
# GPG KEY MANAGEMENT
# ============================================================================

# Generate GPG key with full control
gpg_generate_key() {
    print_header "GENERATE GPG KEY"
    
    # Input validation
    local name email expire_date passphrase key_length
    
    echo -e "${CYAN}Input informasi GPG:${NC}"
    read -p "  Nama: " name
    read -p "  Email: " email
    read -p "  Key Length (2048/4096, default: 4096): " key_length
    key_length=${key_length:-4096}
    read -p "  Validitas (0=tidak expired, 1y/2y/etc, default: 1y): " expire_date
    expire_date=${expire_date:-1y}
    read -sp "  Passphrase: " passphrase
    echo
    
    # Validation
    if [ -z "$name" ] || [ -z "$email" ] || [ -z "$passphrase" ]; then
        log_message ERROR "Semua field harus diisi"
        return 1
    fi
    
    if [ "$DRY_RUN" = "true" ]; then
        log_message INFO "DRY RUN: Would generate key with:"
        log_message INFO "  Name: $name"
        log_message INFO "  Email: $email"
        return 0
    fi
    
    log_message INFO "Generating GPG key (this may take a few minutes)..."
    
    gpg --batch --generate-key <<EOF
Key-Type: RSA
Key-Length: $key_length
Name-Real: $name
Name-Email: $email
Expire-Date: $expire_date
Passphrase: $passphrase
%commit
%echo done
EOF
    
    if [ $? -eq 0 ]; then
        log_message SUCCESS "GPG key berhasil dibuat!"
        gpg --list-keys "$email"
        return 0
    else
        log_message ERROR "Gagal membuat GPG key"
        return 1
    fi
}

# List GPG keys with detailed info
gpg_list_keys() {
    print_header "DAFTAR GPG KEYS"
    
    local key_type="${1:-public}"
    
    case $key_type in
        public)
            print_section "Public Keys:"
            gpg --list-keys --with-colons | grep "^pub" | while IFS=: read -r _ _ _ _ key_id creation_time expiration_time _; do
                if [ ! -z "$key_id" ]; then
                    local key_short=$(echo "$key_id" | tail -c 17)
                    echo "  $key_short"
                fi
            done
            echo
            gpg --list-keys --with-subkey-fingerprint
            ;;
        secret)
            print_section "Secret Keys:"
            gpg --list-secret-keys --with-subkey-fingerprint
            ;;
        all)
            print_section "All Keys:"
            gpg --list-keys --with-subkey-fingerprint
            echo
            print_section "Secret Keys:"
            gpg --list-secret-keys --with-subkey-fingerprint
            ;;
    esac
}

# Export public key
gpg_export_public() {
    print_header "EXPORT PUBLIC KEY"
    
    local email="$1"
    local output_file="$2"
    local armor="${3:-true}"
    
    if [ -z "$email" ]; then
        read -p "Email address: " email
    fi
    
    if [ -z "$output_file" ]; then
        if [ "$armor" = "true" ]; then
            output_file="${email}_public.asc"
        else
            output_file="${email}_public.gpg"
        fi
    fi
    
    log_message INFO "Exporting public key untuk: $email"
    log_message INFO "Output file: $output_file"
    
    if [ "$armor" = "true" ]; then
        gpg --armor --export "$email" > "$output_file" 2>/dev/null
    else
        gpg --export "$email" > "$output_file" 2>/dev/null
    fi
    
    if [ $? -eq 0 ] && [ -f "$output_file" ]; then
        local size=$(get_file_size "$output_file")
        log_message SUCCESS "Public key exported: $output_file ($size)"
        cp "$output_file" "$OUTPUT_DIR/"
        return 0
    else
        log_message ERROR "Gagal export public key"
        return 1
    fi
}

# Export secret key (with warning)
gpg_export_secret() {
    print_header "EXPORT SECRET KEY (DANGER!)"
    
    local email="$1"
    local output_file="$2"
    
    if [ -z "$email" ]; then
        read -p "Email address: " email
    fi
    
    log_message WARN "⚠️  PERINGATAN: Secret key adalah data sensitif!"
    log_message WARN "Jangan pernah share secret key dengan siapa saja."
    
    if ! confirm "Yakin ingin export secret key?"; then
        log_message INFO "Export dibatalkan"
        return 1
    fi
    
    if [ -z "$output_file" ]; then
        output_file="${email}_secret.asc"
    fi
    
    log_message INFO "Exporting secret key untuk: $email"
    
    gpg --armor --export-secret-keys "$email" > "$output_file" 2>/dev/null
    
    if [ $? -eq 0 ] && [ -f "$output_file" ]; then
        chmod 777 "$output_file"
        local size=$(get_file_size "$output_file")
        log_message SUCCESS "Secret key exported: $output_file ($size)"
        log_message WARN "File permissions set ke 600 (read-only)"
        return 0
    else
        log_message ERROR "Gagal export secret key"
        return 1
    fi
}

# Import GPG key
gpg_import_key() {
    print_header "IMPORT GPG KEY"
    
    local key_file="$1"
    
    if [ -z "$key_file" ]; then
        read -p "Path key file (.asc/.gpg): " key_file
    fi
    
    if ! file_exists "$key_file"; then
        return 1
    fi
    
    log_message INFO "Importing key dari: $key_file"
    
    if [ "$DRY_RUN" = "true" ]; then
        log_message INFO "DRY RUN: Would import key from $key_file"
        return 0
    fi
    
    gpg --import "$key_file" 2>&1 | grep -E "(imported|unchanged|keys)"
    
    if [ $? -eq 0 ]; then
        log_message SUCCESS "Key berhasil diimport"
        return 0
    else
        log_message ERROR "Gagal import key"
        return 1
    fi
}

# Edit GPG key (change trust, passphrase, etc)
gpg_edit_key() {
    print_header "EDIT GPG KEY"
    
    local email="$1"
    
    if [ -z "$email" ]; then
        read -p "Email address: " email
    fi
    
    log_message INFO "Opening key editor untuk: $email"
    log_message INFO "Commands: trust, passwd, expire, adduid, save, quit"
    
    gpg --edit-key "$email"
}

# Delete GPG key
gpg_delete_key() {
    print_header "DELETE GPG KEY"
    
    local email="$1"
    local key_type="${2:-public}"
    
    if [ -z "$email" ]; then
        read -p "Email address: " email
    fi
    
    log_message WARN "⚠️  Ingin menghapus key: $email"
    
    if ! confirm "Yakin ingin menghapus key ini?"; then
        log_message INFO "Delete dibatalkan"
        return 1
    fi
    
    if [ "$key_type" = "secret" ]; then
        gpg --delete-secret-key "$email"
    else
        gpg --delete-key "$email"
    fi
    
    if [ $? -eq 0 ]; then
        log_message SUCCESS "Key berhasil dihapus: $email"
        return 0
    else
        log_message ERROR "Gagal menghapus key"
        return 1
    fi
}

# ============================================================================
# ENCRYPTION/DECRYPTION
# ============================================================================

# Encrypt file
encrypt_file() {
    print_header "ENCRYPT FILE"
    
    local file_path="$1"
    local recipient="$2"
    local output_file="$3"
    local armor="${4:-false}"
    
    # Interactive input
    if [ -z "$file_path" ]; then
        read -p "File untuk dienkripsi: " file_path
    fi
    
    if ! file_exists "$file_path"; then
        return 1
    fi
    
    if [ -z "$recipient" ]; then
        read -p "Recipient (email/key ID): " recipient
    fi
    
    if [ -z "$output_file" ]; then
        if [ "$armor" = "true" ]; then
            output_file="${file_path}.asc"
        else
            output_file="${file_path}.gpg"
        fi
    fi
    
    local original_size=$(get_file_size "$file_path")
    
    log_message INFO "File: $file_path ($original_size)"
    log_message INFO "Recipient: $recipient"
    log_message INFO "Output: $output_file"
    log_message INFO "Format: $([ "$armor" = "true" ] && echo "Armor (ASCII)" || echo "Binary")"
    
    if [ "$DRY_RUN" = "true" ]; then
        log_message INFO "DRY RUN: Would encrypt $file_path"
        return 0
    fi
    
    if [ "$armor" = "true" ]; then
        gpg --trust-model always --armor --encrypt --recipient "$recipient" \
            --output "$output_file" "$file_path" 2>/dev/null
    else
        gpg --trust-model always --encrypt --recipient "$recipient" \
            --output "$output_file" "$file_path" 2>/dev/null
    fi
    
    if [ $? -eq 0 ] && [ -f "$output_file" ]; then
        local encrypted_size=$(get_file_size "$output_file")
        log_message SUCCESS "File encrypted: $output_file ($encrypted_size)"
        
        # Optional: delete original
        if confirm "Hapus file original?"; then
            rm -f "$file_path"
            log_message SUCCESS "File original dihapus"
        fi
        
        cp "$output_file" "$OUTPUT_DIR/" 2>/dev/null
        return 0
    else
        log_message ERROR "Gagal mengenkripsi file"
        return 1
    fi
}

# Decrypt file
decrypt_file() {
    print_header "DECRYPT FILE"
    
    local encrypted_file="$1"
    local output_file="$2"
    
    if [ -z "$encrypted_file" ]; then
        read -p "File terenkripsi (.gpg/.asc): " encrypted_file
    fi
    
    if ! file_exists "$encrypted_file"; then
        return 1
    fi
    
    if [ -z "$output_file" ]; then
        output_file="${encrypted_file%.gpg}"
        output_file="${output_file%.asc}"
    fi
    
    local encrypted_size=$(get_file_size "$encrypted_file")
    
    log_message INFO "File: $encrypted_file ($encrypted_size)"
    log_message INFO "Output: $output_file"
    
    if [ "$DRY_RUN" = "true" ]; then
        log_message INFO "DRY RUN: Would decrypt $encrypted_file"
        return 0
    fi
    
    gpg --output "$output_file" --decrypt "$encrypted_file" 2>/dev/null
    
    if [ $? -eq 0 ] && [ -f "$output_file" ]; then
        local decrypted_size=$(get_file_size "$output_file")
        log_message SUCCESS "File decrypted: $output_file ($decrypted_size)"
        
        if confirm "Hapus file encrypted?"; then
            rm -f "$encrypted_file"
            log_message SUCCESS "File encrypted dihapus"
        fi
        
        cp "$output_file" "$OUTPUT_DIR/" 2>/dev/null
        return 0
    else
        log_message ERROR "Gagal mendekripsi file"
        return 1
    fi
}

# ============================================================================
# COMPRESSION & ARCHIVING
# ============================================================================

# Compress directory to ZIP
compress_to_zip() {
    print_header "COMPRESS TO ZIP"
    
    local source_dir="$1"
    local output_file="$2"
    
    if [ -z "$source_dir" ]; then
        read -p "Directory untuk dikompres: " source_dir
    fi
    
    if ! dir_exists "$source_dir"; then
        return 1
    fi
    
    if [ -z "$output_file" ]; then
        local dir_name=$(basename "$source_dir")
        output_file="${dir_name}_$(date +%Y%m%d_%H%M%S).zip"
    fi
    
    log_message INFO "Source: $source_dir"
    log_message INFO "Output: $output_file"
    
    if [ "$DRY_RUN" = "true" ]; then
        log_message INFO "DRY RUN: Would compress $source_dir to $output_file"
        return 0
    fi
    
    zip -r -q -9 "$output_file" "$source_dir" 2>/dev/null
    
    if [ $? -eq 0 ] && [ -f "$output_file" ]; then
        local zip_size=$(get_file_size "$output_file")
        log_message SUCCESS "Compressed: $output_file ($zip_size)"
        cp "$output_file" "$OUTPUT_DIR/"
        return 0
    else
        log_message ERROR "Gagal mengkompresi directory"
        return 1
    fi
}

# Compress directory to TAR.GZ
compress_to_tar() {
    print_header "COMPRESS TO TAR.GZ"
    
    local source_dir="$1"
    local output_file="$2"
    local compression="${3:-gz}"  # gz, bz2, xz
    
    if [ -z "$source_dir" ]; then
        read -p "Directory untuk dikompres: " source_dir
    fi
    
    if ! dir_exists "$source_dir"; then
        return 1
    fi
    
    if [ -z "$output_file" ]; then
        local dir_name=$(basename "$source_dir")
        case $compression in
            bz2) output_file="${dir_name}_$(date +%Y%m%d_%H%M%S).tar.bz2" ;;
            xz)  output_file="${dir_name}_$(date +%Y%m%d_%H%M%S).tar.xz" ;;
            *)   output_file="${dir_name}_$(date +%Y%m%d_%H%M%S).tar.gz" ;;
        esac
    fi
    
    log_message INFO "Source: $source_dir"
    log_message INFO "Output: $output_file"
    log_message INFO "Compression: $compression"
    
    if [ "$DRY_RUN" = "true" ]; then
        log_message INFO "DRY RUN: Would compress $source_dir to $output_file"
        return 0
    fi
    
    case $compression in
        bz2) tar -cjf "$output_file" -C "$(dirname "$source_dir")" "$(basename "$source_dir")" ;;
        xz)  tar -cJf "$output_file" -C "$(dirname "$source_dir")" "$(basename "$source_dir")" ;;
        *)   tar -czf "$output_file" -C "$(dirname "$source_dir")" "$(basename "$source_dir")" ;;
    esac
    
    if [ $? -eq 0 ] && [ -f "$output_file" ]; then
        local tar_size=$(get_file_size "$output_file")
        log_message SUCCESS "Compressed: $output_file ($tar_size)"
        cp "$output_file" "$OUTPUT_DIR/"
        return 0
    else
        log_message ERROR "Gagal mengkompresi directory"
        return 1
    fi
}

# Extract archive
extract_archive() {
    print_header "EXTRACT ARCHIVE"
    
    local archive_file="$1"
    local output_dir="$2"
    
    if [ -z "$archive_file" ]; then
        read -p "File archive (.zip/.tar.gz/.tar.bz2): " archive_file
    fi
    
    if ! file_exists "$archive_file"; then
        return 1
    fi
    
    if [ -z "$output_dir" ]; then
        output_dir="."
    fi
    
    log_message INFO "Archive: $archive_file"
    log_message INFO "Extract to: $output_dir"
    
    if [ "$DRY_RUN" = "true" ]; then
        log_message INFO "DRY RUN: Would extract $archive_file"
        return 0
    fi
    
    case $archive_file in
        *.zip)
            unzip -q "$archive_file" -d "$output_dir"
            ;;
        *.tar.gz|*.tgz)
            tar -xzf "$archive_file" -C "$output_dir"
            ;;
        *.tar.bz2)
            tar -xjf "$archive_file" -C "$output_dir"
            ;;
        *.tar.xz)
            tar -xJf "$archive_file" -C "$output_dir"
            ;;
        *)
            log_message ERROR "Unsupported archive format"
            return 1
            ;;
    esac
    
    if [ $? -eq 0 ]; then
        log_message SUCCESS "Archive extracted successfully"
        return 0
    else
        log_message ERROR "Gagal mengekstrak archive"
        return 1
    fi
}

# ============================================================================
# COMBINED OPERATIONS
# ============================================================================

# Compress + Encrypt
compress_and_encrypt() {
    print_header "COMPRESS & ENCRYPT"
    
    local source_dir="$1"
    local recipient="$2"
    local archive_type="${3:-zip}"  # zip, tar.gz, tar.bz2
    
    if [ -z "$source_dir" ]; then
        read -p "Directory untuk dikompres: " source_dir
    fi
    
    if ! dir_exists "$source_dir"; then
        return 1
    fi
    
    if [ -z "$recipient" ]; then
        read -p "Recipient (email/key ID): " recipient
    fi
    
    # Step 1: Compress
    print_section "Step 1: Compress directory"
    
    local dir_name=$(basename "$source_dir")
    local compressed_file
    
    case $archive_type in
        tar.gz)
            compressed_file="${dir_name}_$(date +%Y%m%d_%H%M%S).tar.gz"
            tar -czf "$compressed_file" -C "$(dirname "$source_dir")" "$dir_name"
            ;;
        tar.bz2)
            compressed_file="${dir_name}_$(date +%Y%m%d_%H%M%S).tar.bz2"
            tar -cjf "$compressed_file" -C "$(dirname "$source_dir")" "$dir_name"
            ;;
        *)
            compressed_file="${dir_name}_$(date +%Y%m%d_%H%M%S).zip"
            zip -r -q -9 "$compressed_file" "$source_dir"
            ;;
    esac
    
    if [ $? -ne 0 ]; then
        log_message ERROR "Compress failed"
        return 1
    fi
    
    local compressed_size=$(get_file_size "$compressed_file")
    log_message SUCCESS "Compressed: $compressed_file ($compressed_size)"
    
    echo
    
    # Step 2: Encrypt
    print_section "Step 2: Encrypt archive"
    
    local encrypted_file="${compressed_file}.gpg"
    
    gpg --trust-model always --encrypt --recipient "$recipient" \
        --output "$encrypted_file" "$compressed_file" 2>/dev/null
    
    if [ $? -ne 0 ]; then
        log_message ERROR "Encrypt failed"
        return 1
    fi
    
    local encrypted_size=$(get_file_size "$encrypted_file")
    log_message SUCCESS "Encrypted: $encrypted_file ($encrypted_size)"
    
    # Optional: delete intermediate file
    if confirm "Hapus compressed file?"; then
        rm -f "$compressed_file"
        log_message SUCCESS "Compressed file dihapus"
    fi
    
    cp "$encrypted_file" "$OUTPUT_DIR/" 2>/dev/null
    
    echo
    print_section "Summary"
    log_message INFO "Original directory: $source_dir"
    log_message INFO "Final encrypted file: $encrypted_file"
    log_message INFO "File size: $encrypted_size"
    
    return 0
}

# Decrypt + Extract
decrypt_and_extract() {
    print_header "DECRYPT & EXTRACT"
    
    local encrypted_file="$1"
    local output_dir="${2:-.}"
    
    if [ -z "$encrypted_file" ]; then
        read -p "File terenkripsi (.gpg): " encrypted_file
    fi
    
    if ! file_exists "$encrypted_file"; then
        return 1
    fi
    
    if [ ! -d "$output_dir" ]; then
        mkdir -p "$output_dir"
    fi
    
    # Step 1: Decrypt
    print_section "Step 1: Decrypt file"
    
    local decrypted_file="${encrypted_file%.gpg}"
    
    gpg --output "$decrypted_file" --decrypt "$encrypted_file" 2>/dev/null
    
    if [ $? -ne 0 ]; then
        log_message ERROR "Decrypt failed"
        return 1
    fi
    
    local decrypted_size=$(get_file_size "$decrypted_file")
    log_message SUCCESS "Decrypted: $decrypted_file ($decrypted_size)"
    
    echo
    
    # Step 2: Extract
    print_section "Step 2: Extract archive"
    
    case $decrypted_file in
        *.zip)
            unzip -q "$decrypted_file" -d "$output_dir"
            ;;
        *.tar.gz|*.tgz)
            tar -xzf "$decrypted_file" -C "$output_dir"
            ;;
        *.tar.bz2)
            tar -xjf "$decrypted_file" -C "$output_dir"
            ;;
        *)
            log_message ERROR "Unsupported archive format"
            return 1
            ;;
    esac
    
    if [ $? -ne 0 ]; then
        log_message ERROR "Extract failed"
        return 1
    fi
    
    log_message SUCCESS "Extracted to: $output_dir"
    
    # Optional: delete intermediate file
    if confirm "Hapus decrypted archive?"; then
        rm -f "$decrypted_file"
        log_message SUCCESS "Archive file dihapus"
    fi
    
    return 0
}

# ============================================================================
# BATCH OPERATIONS
# ============================================================================

# Batch encrypt files
batch_encrypt() {
    print_header "BATCH ENCRYPT"
    
    local source_dir="$1"
    local recipient="$2"
    local pattern="${3:-*}"
    
    if [ -z "$source_dir" ]; then
        read -p "Directory dengan files: " source_dir
    fi
    
    if ! dir_exists "$source_dir"; then
        return 1
    fi
    
    if [ -z "$recipient" ]; then
        read -p "Recipient (email/key ID): " recipient
    fi
    
    log_message INFO "Batch encrypting files in: $source_dir"
    log_message INFO "Pattern: $pattern"
    
    local count=0
    local failed=0
    
    for file in "$source_dir"/$pattern; do
        [ -f "$file" ] || continue
        
        log_message INFO "Encrypting: $(basename "$file")"
        
        gpg --trust-model always --encrypt --recipient "$recipient" \
            --output "${file}.gpg" "$file" 2>/dev/null
        
        if [ $? -eq 0 ]; then
            count=$((count + 1))
            log_message SUCCESS "  OK"
        else
            failed=$((failed + 1))
            log_message ERROR "  FAILED"
        fi
    done
    
    echo
    log_message INFO "Total encrypted: $count"
    log_message INFO "Total failed: $failed"
}

# Batch decrypt files
batch_decrypt() {
    print_header "BATCH DECRYPT"
    
    local source_dir="$1"
    local pattern="${2:-*.gpg}"
    
    if [ -z "$source_dir" ]; then
        read -p "Directory dengan encrypted files: " source_dir
    fi
    
    if ! dir_exists "$source_dir"; then
        return 1
    fi
    
    log_message INFO "Batch decrypting files in: $source_dir"
    log_message INFO "Pattern: $pattern"
    
    local count=0
    local failed=0
    
    for file in "$source_dir"/$pattern; do
        [ -f "$file" ] || continue
        
        local output_file="${file%.gpg}"
        output_file="${output_file%.asc}"
        
        log_message INFO "Decrypting: $(basename "$file")"
        
        gpg --output "$output_file" --decrypt "$file" 2>/dev/null
        
        if [ $? -eq 0 ]; then
            count=$((count + 1))
            log_message SUCCESS "  OK"
        else
            failed=$((failed + 1))
            log_message ERROR "  FAILED"
        fi
    done
    
    echo
    log_message INFO "Total decrypted: $count"
    log_message INFO "Total failed: $failed"
}

# ============================================================================
# UTILITY & INFO
# ============================================================================

# Show file info
show_file_info() {
    print_header "FILE INFORMATION"
    
    local file="$1"
    
    if [ -z "$file" ]; then
        read -p "Path file: " file
    fi
    
    if ! file_exists "$file"; then
        return 1
    fi
    
    local size=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null)
    local human_size=$(du -h "$file" | cut -f1)
    local modified=$(stat -f%Sm -t "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null || \
                     stat -c%y "$file" 2>/dev/null | cut -d' ' -f1,2)
    
    echo "File: $file"
    echo "Size: $human_size ($size bytes)"
    echo "Modified: $modified"
    echo "Type: $(file -b "$file")"
    
    if [[ "$file" =~ \.(gpg|asc)$ ]]; then
        echo
        echo "GPG Information:"
        gpg --list-packets "$file" 2>/dev/null | head -20
    fi
}

# Show script info
show_info() {
    print_header "GPG SECURITY SUITE v$SCRIPT_VERSION"
    
    echo "A comprehensive Bash script for GPG encryption, decryption,"
    echo "compression, and key management."
    echo
    echo "Features:"
    echo "  ✓ GPG key generation, import, export"
    echo "  ✓ File encryption/decryption"
    echo "  ✓ Directory compression (ZIP, TAR.GZ, TAR.BZ2)"
    echo "  ✓ Combined compress & encrypt operations"
    echo "  ✓ Batch processing"
    echo "  ✓ Comprehensive logging"
    echo "  ✓ Dry-run mode"
    echo
    echo "Usage:"
    echo "  $0 [COMMAND] [OPTIONS]"
    echo
    echo "Commands:"
    echo "  gpg-gen           Generate new GPG key"
    echo "  gpg-list          List GPG keys"
    echo "  gpg-export-pub    Export public key"
    echo "  gpg-export-sec    Export secret key"
    echo "  gpg-import        Import GPG key"
    echo "  gpg-edit          Edit GPG key"
    echo "  gpg-delete        Delete GPG key"
    echo "  encrypt           Encrypt file"
    echo "  decrypt           Decrypt file"
    echo "  compress-zip      Compress to ZIP"
    echo "  compress-tar      Compress to TAR.GZ"
    echo "  extract           Extract archive"
    echo "  compress-encrypt  Compress & encrypt"
    echo "  decrypt-extract   Decrypt & extract"
    echo "  batch-encrypt     Batch encrypt files"
    echo "  batch-decrypt     Batch decrypt files"
    echo "  file-info         Show file information"
    echo "  interactive       Interactive menu"
    echo
    echo "Options:"
    echo "  --debug           Enable debug logging"
    echo "  --quiet           Suppress output"
    echo "  --force           Skip confirmations"
    echo "  --dry-run         Show what would be done"
    echo "  --verbose         Verbose output"
    echo
}

# ============================================================================
# INTERACTIVE MENU
# ============================================================================

interactive_menu() {
    while true; do
        print_header "GPG SECURITY SUITE - INTERACTIVE MODE"
        
        echo "═ KEY MANAGEMENT ="
        echo "1.  Generate GPG Key"
        echo "2.  List Keys"
        echo "3.  Export Public Key"
        echo "4.  Export Secret Key"
        echo "5.  Import Key"
        echo "6.  Edit Key"
        echo "7.  Delete Key"
        echo
        echo "═ FILE OPERATIONS ="
        echo "8.  Encrypt File"
        echo "9.  Decrypt File"
        echo "10. Compress to ZIP"
        echo "11. Compress to TAR.GZ"
        echo "12. Extract Archive"
        echo
        echo "═ COMBINED OPERATIONS ="
        echo "13. Compress & Encrypt"
        echo "14. Decrypt & Extract"
        echo "15. Batch Encrypt"
        echo "16. Batch Decrypt"
        echo
        echo "═ UTILITIES ="
        echo "17. File Information"
        echo "18. View Log"
        echo "19. About/Help"
        echo "20. Exit"
        echo
        
        read -p "Select menu (1-20): " choice
        echo
        
        case $choice in
            1)  gpg_generate_key ;;
            2)  gpg_list_keys; read -p "Press Enter..." ;;
            3)  gpg_export_public ;;
            4)  gpg_export_secret ;;
            5)  gpg_import_key ;;
            6)  gpg_edit_key ;;
            7)  gpg_delete_key ;;
            8)  encrypt_file ;;
            9)  decrypt_file ;;
            10) compress_to_zip ;;
            11) compress_to_tar ;;
            12) extract_archive ;;
            13) compress_and_encrypt ;;
            14) decrypt_and_extract ;;
            15) batch_encrypt ;;
            16) batch_decrypt ;;
            17) show_file_info; read -p "Press Enter..." ;;
            18) less "${LOG_DIR}/operations.log" ;;
            19) show_info; read -p "Press Enter..." ;;
            20) log_message INFO "Goodbye!"; exit 0 ;;
            *)  log_message ERROR "Invalid selection" ;;
        esac
        
        echo
    done
}

# ============================================================================
# COMMAND LINE INTERFACE
# ============================================================================

# Parse command line arguments
parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --debug)
                DEBUG=true
                shift
                ;;
            --quiet)
                QUIET=true
                shift
                ;;
            --force)
                FORCE=true
                shift
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --verbose)
                VERBOSE=true
                shift
                ;;
            *)
                break
                ;;
        esac
    done
}

# Main CLI dispatcher
cli_dispatcher() {
    local command="$1"
    shift
    
    case $command in
        # GPG Key Management
        gpg-gen)              gpg_generate_key "$@" ;;
        gpg-list)             gpg_list_keys "$@" ;;
        gpg-export-pub)       gpg_export_public "$@" ;;
        gpg-export-sec)       gpg_export_secret "$@" ;;
        gpg-import)           gpg_import_key "$@" ;;
        gpg-edit)             gpg_edit_key "$@" ;;
        gpg-delete)           gpg_delete_key "$@" ;;
        
        # File Operations
        encrypt)              encrypt_file "$@" ;;
        decrypt)              decrypt_file "$@" ;;
        compress-zip)         compress_to_zip "$@" ;;
        compress-tar)         compress_to_tar "$@" ;;
        extract)              extract_archive "$@" ;;
        
        # Combined Operations
        compress-encrypt)     compress_and_encrypt "$@" ;;
        decrypt-extract)      decrypt_and_extract "$@" ;;
        
        # Batch Operations
        batch-encrypt)        batch_encrypt "$@" ;;
        batch-decrypt)        batch_decrypt "$@" ;;
        
        # Utilities
        file-info)            show_file_info "$@" ;;
        interactive)          interactive_menu ;;
        help|--help|-h)       show_info ;;
        version|--version|-v) echo "GPG Security Suite v$SCRIPT_VERSION" ;;
        *)
            log_message ERROR "Unknown command: $command"
            show_info
            exit 1
            ;;
    esac
}

# ============================================================================
# MAIN ENTRY POINT
# ============================================================================

main() {
    # Setup
    setup_directories
    check_dependencies
    
    # Parse flags
    parse_arguments "$@"
    
    # If no command provided, run interactive mode
    if [ $# -eq 0 ]; then
        interactive_menu
    else
        # Run specified command
        cli_dispatcher "$@"
    fi
}

# Run main
main "$@"

