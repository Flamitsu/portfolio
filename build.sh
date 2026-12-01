#!/usr/bin/env bash
set -e
echo "Compiling with Zola"
zola build
echo "Deleting not used CSS"
npx -y purgecss --css public/css/styles.css --content "public/**/*.html" --output public/css/
echo "Minify all files"
if [ ! -f ./minify ]; then
  curl -sL https://github.com/tdewolff/minify/releases/download/v2.21.0/minify_linux_amd64.tar.gz | tar -xz minify
fi
./minify -r -o public/ public/
mkdir -p public/.well-known/matrix
echo '{"m.server": "matrix.flamitsu.com:443"}' > public/.well-known/matrix/server
echo '{"m.homeserver": {"base_url": "https://matrix.flamitsu.com"}}' > public/.well-known/matrix/client
cat > public/_headers <<'EOF'
/.well-known/matrix/*
  Content-Type: application/json
    Access-Control-Allow-Origin: *
    EOF
