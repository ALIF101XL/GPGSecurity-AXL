#!/bin/bash

################################################################################
# SCRIPT: Kompresi Folder & Enkripsi dengan GPG
# Deskripsi: Script untuk mengompresi folder ke ZIP dan mengenkripsi dengan GPG
# Author: Bash Security
# Version: 1.0
################################################################################

# Color codes untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================================
# FUNGSI HELPER
# ============================================================================

# Fungsi untuk print dengan warna
print_header() {
    echo -e "${BLUE}===============================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}===============================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# ============================================================================
# FUNGSI VALIDASI
# ============================================================================

# Check apakah command tersedia
check_command() {
    if ! command -v "$1" &> /dev/null; then
        print_error "Command '$1' tidak ditemukan. Silakan install terlebih dahulu."
        exit 1
    fi
}

# Check apakah folder exists
check_folder_exists() {
    if [ ! -d "$1" ]; then
        print_error "Folder '$1' tidak ditemukan!"
        return 1
    fi
    return 0
}

# Check apakah file exists
check_file_exists() {
    if [ ! -f "$1" ]; then
        print_error "File '$1' tidak ditemukan!"
        return 1
    fi
    return 0
}

# ============================================================================
# FUNGSI GPG KEY
# ============================================================================

# Generate GPG Key baru
generate_gpg_key() {
    print_header "Generate GPG Key Baru"
    
    read -p "Nama: " gpg_name
    read -p "Email: " gpg_email
    read -sp "Passphrase: " gpg_pass
    echo
    
    if [ -z "$gpg_name" ] || [ -z "$gpg_email" ] || [ -z "$gpg_pass" ]; then
        print_error "Semua field harus diisi!"
        return 1
    fi
    
    print_info "Generating GPG key (proses ini bisa memakan waktu 1-5 menit)..."
    
    gpg --batch --generate-key <<EOF
Key-Type: RSA
Key-Length: 4096
Name-Real: $gpg_name
Name-Email: $gpg_email
Expire-Date: 1y
Passphrase: $gpg_pass
%commit
%echo done
EOF
    
    if [ $? -eq 0 ]; then
        print_success "GPG key berhasil dibuat!"
        print_info "Key ID untuk email: $gpg_email"
        gpg --list-keys "$gpg_email"
    else
        print_error "Gagal membuat GPG key"
        return 1
    fi
}

# List GPG Keys
list_gpg_keys() {
    print_header "Daftar GPG Keys"
    gpg --list-keys --with-subkey-fingerprint
    echo
}

# ============================================================================
# FUNGSI KOMPRESI
# ============================================================================

# Kompresi folder ke ZIP
compress_folder() {
    local folder_path="$1"
    local output_file="$2"
    
    if ! check_folder_exists "$folder_path"; then
        return 1
    fi
    
    print_info "Mengompresi folder: $folder_path"
    print_info "Output file: $output_file"
    
    # Kompresi dengan best compression
    zip -r -q -9 "$output_file" "$folder_path"
    
    if [ $? -eq 0 ]; then
        local file_size=$(du -h "$output_file" | cut -f1)
        print_success "Folder berhasil dikompres: $output_file (Ukuran: $file_size)"
        return 0
    else
        print_error "Gagal mengompresi folder"
        return 1
    fi
}

# ============================================================================
# FUNGSI ENKRIPSI
# ============================================================================

# Enkripsi file dengan GPG
encrypt_file() {
    local file_path="$1"
    local recipient="$2"
    local output_file="${3:-${file_path}.gpg}"
    
    if ! check_file_exists "$file_path"; then
        return 1
    fi
    
    print_info "Enkripsi file: $file_path"
    print_info "Recipient: $recipient"
    print_info "Output: $output_file"
    
    # Enkripsi dengan trust model always
    gpg --trust-model always \
        --encrypt \
        --recipient "$recipient" \
        --output "$output_file" \
        "$file_path"
    
    if [ $? -eq 0 ]; then
        local file_size=$(du -h "$output_file" | cut -f1)
        print_success "File berhasil dienkripsi: $output_file (Ukuran: $file_size)"
        
        # Hapus file original (optional)
        read -p "Hapus file original? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -f "$file_path"
            print_success "File original dihapus"
        fi
        
        return 0
    else
        print_error "Gagal mengenkripsi file"
        return 1
    fi
}

# Enkripsi dengan armor format (text-based)
encrypt_file_armor() {
    local file_path="$1"
    local recipient="$2"
    local output_file="${3:-${file_path}.asc}"
    
    if ! check_file_exists "$file_path"; then
        return 1
    fi
    
    print_info "Enkripsi file (Armor format): $file_path"
    print_info "Recipient: $recipient"
    print_info "Output: $output_file"
    
    gpg --trust-model always \
        --armor \
        --encrypt \
        --recipient "$recipient" \
        --output "$output_file" \
        "$file_path"
    
    if [ $? -eq 0 ]; then
        print_success "File berhasil dienkripsi: $output_file"
        return 0
    else
        print_error "Gagal mengenkripsi file"
        return 1
    fi
}

# ============================================================================
# FUNGSI DEKRIPSI
# ============================================================================

# Dekripsi file dengan GPG
decrypt_file() {
    local encrypted_file="$1"
    local output_file="$2"
    
    if ! check_file_exists "$encrypted_file"; then
        return 1
    fi
    
    print_info "Dekripsi file: $encrypted_file"
    
    # Jika output_file tidak ditentukan, gunakan nama file tanpa extension
    if [ -z "$output_file" ]; then
        output_file="${encrypted_file%.gpg}"
        output_file="${output_file%.asc}"
    fi
    
    print_info "Output: $output_file"
    
    gpg --output "$output_file" --decrypt "$encrypted_file"
    
    if [ $? -eq 0 ]; then
        print_success "File berhasil didekripsi: $output_file"
        return 0
    else
        print_error "Gagal mendekripsi file"
        return 1
    fi
}

# ============================================================================
# FUNGSI FLOW UTAMA
# ============================================================================

# Flow: Kompresi Folder -> Enkripsi
compress_and_encrypt() {
    local folder_path="$1"
    local recipient="$2"
    local use_armor="${3:-false}"
    
    # Validasi folder
    if ! check_folder_exists "$folder_path"; then
        return 1
    fi
    
    # Generate nama output
    local folder_name=$(basename "$folder_path")
    local zip_file="${folder_name}_$(date +%Y%m%d_%H%M%S).zip"
    
    # Step 1: Kompresi
    print_header "STEP 1: Kompresi Folder"
    if ! compress_folder "$folder_path" "$zip_file"; then
        return 1
    fi
    
    echo
    
    # Step 2: Enkripsi
    print_header "STEP 2: Enkripsi ZIP"
    if [ "$use_armor" = "true" ]; then
        local encrypted_file="${zip_file}.asc"
        if ! encrypt_file_armor "$zip_file" "$recipient" "$encrypted_file"; then
            return 1
        fi
    else
        local encrypted_file="${zip_file}.gpg"
        if ! encrypt_file "$zip_file" "$recipient" "$encrypted_file"; then
            return 1
        fi
    fi
    
    echo
    print_header "SELESAI"
    print_success "Folder berhasil dikompres dan dienkripsi"
    print_info "File akhir: $encrypted_file"
    
    return 0
}

# Flow: Dekripsi dan Extract
decrypt_and_extract() {
    local encrypted_file="$1"
    local extract_dir="${2:-.}"
    
    if ! check_file_exists "$encrypted_file"; then
        return 1
    fi
    
    # Step 1: Dekripsi
    print_header "STEP 1: Dekripsi File"
    local zip_file="${encrypted_file%.gpg}"
    zip_file="${zip_file%.asc}"
    
    if ! decrypt_file "$encrypted_file" "$zip_file"; then
        return 1
    fi
    
    echo
    
    # Step 2: Extract
    print_header "STEP 2: Extract ZIP"
    print_info "Extract ke: $extract_dir"
    
    if unzip -q "$zip_file" -d "$extract_dir"; then
        print_success "Folder berhasil diekstrak"
        
        # Hapus ZIP file (optional)
        read -p "Hapus ZIP file? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -f "$zip_file"
            print_success "ZIP file dihapus"
        fi
        
        return 0
    else
        print_error "Gagal mengekstrak ZIP"
        return 1
    fi
}

# ============================================================================
# MENU INTERAKTIF
# ============================================================================

show_menu() {
    echo
    print_header "MENU UTAMA"
    echo "1. Generate GPG Key Baru"
    echo "2. Lihat Daftar GPG Keys"
    echo "3. Kompresi Folder"
    echo "4. Enkripsi File"
    echo "5. Dekripsi File"
    echo "6. Kompresi Folder + Enkripsi (Binary)"
    echo "7. Kompresi Folder + Enkripsi (Armor)"
    echo "8. Dekripsi + Extract Folder"
    echo "9. Keluar"
    echo
    read -p "Pilih menu (1-9): " choice
}

# ============================================================================
# MAIN PROGRAM
# ============================================================================

main() {
    # Check required commands
    check_command "gpg"
    check_command "zip"
    check_command "unzip"
    
    print_header "SCRIPT KOMPRESI & ENKRIPSI GPG"
    print_info "Versi 1.0"
    
    while true; do
        show_menu
        
        case $choice in
            1)
                generate_gpg_key
                ;;
            2)
                list_gpg_keys
                ;;
            3)
                read -p "Path folder: " folder_path
                read -p "Nama file output (default: folder.zip): " output_name
                output_name=${output_name:-folder.zip}
                compress_folder "$folder_path" "$output_name"
                ;;
            4)
                read -p "Path file untuk enkripsi: " file_path
                read -p "Recipient (email): " recipient
                read -p "Nama file output (leave empty untuk default): " output_name
                encrypt_file "$file_path" "$recipient" "$output_name"
                ;;
            5)
                read -p "Path file terenkripsi: " encrypted_file
                read -p "Nama file output (leave empty untuk default): " output_file
                decrypt_file "$encrypted_file" "$output_file"
                ;;
            6)
                read -p "Path folder: " folder_path
                read -p "Recipient (email): " recipient
                compress_and_encrypt "$folder_path" "$recipient" "false"
                ;;
            7)
                read -p "Path folder: " folder_path
                read -p "Recipient (email): " recipient
                compress_and_encrypt "$folder_path" "$recipient" "true"
                ;;
            8)
                read -p "Path file terenkripsi: " encrypted_file
                read -p "Path extract (default: .): " extract_dir
                extract_dir=${extract_dir:-.}
                decrypt_and_extract "$encrypted_file" "$extract_dir"
                ;;
            9)
                print_info "Terima kasih. Sampai jumpa!"
                exit 0
                ;;
            *)
                print_error "Pilihan tidak valid!"
                ;;
        esac
        
        echo
        read -p "Tekan Enter untuk lanjut..."
    done
}

# Run main program
main "$@"
