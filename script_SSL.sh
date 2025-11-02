#! /bin/bash

set -euo pipefail

echo "Starting SSL setup..."

echo "------------------------------"
echo "Generating a private key for the Root CA..."
openssl genrsa -aes256 -out myRootCA.key 4096

echo "------------------------------"
echo "Creating a self-signed Root CA certificate..."
openssl req -x509 -new -nodes -key myRootCA.key -sha256 -days 1824 -out tls.crt
echo "------------------------------"

echo "Please copy or send the 'tls.crt' certificate to the client."
echo "For Windows clients, double-click the .crt file and follow the prompts to install it in the 'Trusted Root Certification Authorities' store."
echo "For Ubuntu clients, run the following commands:"
echo "  sudo apt install ca-certificates"
echo "  sudo cp tls.crt /usr/local/share/ca-certificates"
echo "  sudo update-ca-certificates"

sudo apt install ca-certificates
sudo cp tls.crt /usr/local/share/ca-certificates
sudo update-ca-certificates
echo "------------------------------"

echo "Generating a private key and CSR for the server..."
openssl req -new -nodes -out democom.csr -newkey rsa:4096 -keyout democom.key

cat > democom.v3.ext << EOF
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment
subjectAltName = @alt_names
[alt_names]
DNS.1 = *.demo.com
EOF
echo "------------------------------"

echo "Signing the server CSR with the Root CA..."
openssl x509 -req -in ./democom.csr -CA tls.crt -CAkey myRootCA.key -CAcreateserial -out democom.crt -days 730 -sha256 -extfile ./democom.v3.ext
