#!/usr/bin/env bash
set -Eeuo pipefail

source_dir="${1:-/home/horsesns/public_html/safari2}"
timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
output_archive="${2:-$PWD/laminas-safari-source-${timestamp}.tar.gz}"

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

[[ -d "$source_dir" ]] || die "Source directory does not exist: $source_dir"
[[ "$source_dir" != "/" ]] || die 'Refusing to archive the filesystem root.'
[[ "$source_dir" != "/home" ]] || die 'Refusing to archive /home.'
[[ "$source_dir" != "/var/www" ]] || die 'Refusing to archive /var/www.'

output_dir="$(dirname -- "$output_archive")"
mkdir -p "$output_dir"

temporary_archive="$(mktemp "${output_archive}.tmp.XXXXXX")"
cleanup() {
    rm -f -- "$temporary_archive"
}
trap cleanup EXIT

tar \
    --create \
    --gzip \
    --file="$temporary_archive" \
    --directory="$source_dir" \
    --exclude='./config/autoload/local.php' \
    --exclude='config/autoload/local.php' \
    --exclude='./config/autoload/defines.local.php' \
    --exclude='config/autoload/defines.local.php' \
    --exclude='./.env' \
    --exclude='./.git' \
    --exclude='./.maintenance*' \
    --exclude='./Dockerfile' \
    --exclude='Dockerfile' \
    --exclude='./docker-compose.yml' \
    --exclude='docker-compose.yml' \
    --exclude='./vendor' \
    --exclude='./data' \
    --exclude='./public/data' \
    --exclude='./error_log' \
    --exclude='error_log' \
    --exclude='*.zip' \
    --exclude='*.tar' \
    --exclude='*.tgz' \
    --exclude='*PaymentResponse.txt' \
    --exclude='* - BU *' \
    --exclude='*.bak' \
    --exclude='*.orig' \
    --exclude='*.log' \
    --exclude='*.tmp' \
    .

if tar -tzf "$temporary_archive" \
    | grep -E '(^|/)(local\.php|defines\.local\.php|\.env)$' >/dev/null; then
    die 'The archive still contains a protected configuration file.'
fi

mv -- "$temporary_archive" "$output_archive"
trap - EXIT

printf 'Created: %s\n' "$output_archive"
printf 'SHA-256: '
if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$output_archive"
else
    shasum -a 256 "$output_archive"
fi
printf '\nExcluded archive entries:\n'
printf '%s\n' \
    '  config/autoload/local.php' \
    '  config/autoload/defines.local.php' \
    '  .env' \
    '  Dockerfile and docker-compose.yml' \
    '  vendor/' \
    '  data/cache/' \
    '  data/documents/' \
    '  public/data/' \
    '  error_log, *.log, *.tmp, payment response samples, and backup files'
