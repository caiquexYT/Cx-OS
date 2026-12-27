#!/bin/sh
# Roda num contêiner do Arch (docker), com os mesmos pacotes que vão no Cx OS.
# D-26: um certificado A1 de teste (.pfx) entra no perfil do Firefox e é usado para entrar num site que o exige
# e para assinar um PDF. Nada é real: a autoridade e a pessoa são inventadas aqui.
set -e
pacman -Sy --noconfirm firefox nss openssl poppler >/dev/null 2>&1
pacman -Q firefox nss poppler
mkdir -p /tmp/c/perfil && cd /tmp/c && : > resultado.log
openssl req -x509 -newkey rsa:2048 -nodes -days 2 -subj "/CN=AC de Teste do Cx OS" -keyout ac.key -out ac.pem 2>/dev/null
openssl req -newkey rsa:2048 -nodes -subj "/CN=PESSOA DE TESTE:00000000000" -keyout p.key -out p.csr 2>/dev/null
printf 'extendedKeyUsage=clientAuth,emailProtection\nkeyUsage=digitalSignature,nonRepudiation,keyEncipherment\n' > p.ext
openssl x509 -req -in p.csr -CA ac.pem -CAkey ac.key -CAcreateserial -days 2 -extfile p.ext -out p.pem 2>/dev/null
openssl pkcs12 -export -inkey p.key -in p.pem -certfile ac.pem -name teste-a1 -passout pass:teste123 -out a1.pfx
openssl req -newkey rsa:2048 -nodes -subj "/CN=localhost" -keyout s.key -out s.csr 2>/dev/null
printf 'basicConstraints=CA:FALSE\nsubjectAltName=DNS:localhost\nextendedKeyUsage=serverAuth\n' > s.ext
openssl x509 -req -in s.csr -CA ac.pem -CAkey ac.key -CAcreateserial -days 2 -extfile s.ext -out s.pem 2>/dev/null
certutil -N -d sql:perfil --empty-password
pk12util -i a1.pfx -d sql:perfil -W teste123 >/dev/null
certutil -A -d sql:perfil -n actest -t "CT,C,C" -i ac.pem
certutil -L -d sql:perfil
printf 'user_pref("security.default_personal_cert", "Select Automatically");\n' > perfil/user.js
openssl s_server -accept 4433 -cert s.pem -key s.key -Verify 1 -CAfile ac.pem -verify_return_error -www > servidor.log 2>&1 &
sleep 2
HOME=/tmp/c timeout 90 firefox --headless --no-remote --profile /tmp/c/perfil --screenshot /tmp/c/site.png https://localhost:4433/ >firefox.log 2>&1 || true
grep -E "depth=0|verify return|subject=" servidor.log | head -5
if grep -q "depth=0 CN *= *PESSOA DE TESTE" servidor.log; then echo "PASSOU D-26: o Firefox entregou o certificado A1 ao site que exige"; else echo "FALHOU D-26: certificado no site" | tee resultado.log; head -n 40 servidor.log; head -n 20 firefox.log; fi
# Assinar um PDF com o mesmo certificado (o motor de assinatura dos leitores de PDF).
python3 - <<'P' 2>/dev/null || pacman -S --noconfirm python >/dev/null 2>&1
P
python3 - <<'P'
o=[b"<</Type/Catalog/Pages 2 0 R>>",b"<</Type/Pages/Kids[3 0 R]/Count 1>>",b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 200 200]>>"]
d=b"%PDF-1.6\n"; x=[]
for i,c in enumerate(o,1): x.append(len(d)); d+=b"%d 0 obj\n%s\nendobj\n"%(i,c)
s=len(d); d+=b"xref\n0 4\n0000000000 65535 f \n"+b"".join(b"%010d 00000 n \n"%p for p in x)+b"trailer\n<</Size 4/Root 1 0 R>>\nstartxref\n%d\n%%%%EOF\n"%s
open("doc.pdf","wb").write(d)
P
pdfsig -nssdir sql:/tmp/c/perfil doc.pdf assinado.pdf -add-signature -nick teste-a1 || { pdfsig -h; exit 1; }
pdfsig -nssdir sql:/tmp/c/perfil assinado.pdf | tee ver.log
if grep -q "Signature is Valid" ver.log && grep -q "PESSOA DE TESTE" ver.log; then echo "PASSOU D-26: PDF assinado com o A1 e assinatura válida"; else echo "FALHOU D-26: assinatura do PDF" | tee -a resultado.log; fi
! grep -q FALHOU resultado.log
