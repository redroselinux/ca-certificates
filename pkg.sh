#!/bin/sh
set -e

pkgdir=$(mktemp -d .stage-XXXXXX)
output=$(mktemp cacert-XXXXXX.pem)

cleanup() {
    rm -f "$output"
    rm -rf "$pkgdir"
}
trap cleanup EXIT

echo "[1/5] Downloading certs from cURL"
wget https://curl.se/ca/cacert.pem -O "$output" -nv || (
    echo "[ERR] Failed to fetch"; exit 1
)

printf "[2/5] Getting package version: "
version=$(
    grep -m1 "Certificate data from Mozilla as of" "$output" |
    sed 's/.*as of: //' | tr ' ' '_'
)
echo "$version"

echo "[3/5] Setting up package staging"
echo "version $version" > "$pkgdir/car"
mkdir -p "$pkgdir/etc/ssl/certs/"

echo "[4/5] Copying the certificate file"
cp "$output" "$pkgdir/etc/ssl/certs/ca-certificates.crt"

echo "[5/5] Packing the created package"
fakeroot tar -I zstd -cf ca-certificates.tar.zst "$pkgdir"

printf "\n-> ca-certificates.tar.zst\n"
