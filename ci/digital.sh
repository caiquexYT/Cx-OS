#!/bin/sh
# D-09: o fprintd com o leitor virtual do libfprint, para conferir o que ele escreve e como responde.
pacman -Sy --noconfirm fprintd python >/dev/null 2>&1
mkdir -p /run/dbus && dbus-daemon --system --fork
/usr/lib/polkit-1/polkitd --no-debug >/dev/null 2>&1 &
sleep 1
export FP_VIRTUAL_DEVICE_STORAGE=/tmp/fp.sock
/usr/lib/fprintd -t >/tmp/fprintd.log 2>&1 &
sleep 2
cat > /tmp/dedo.py <<'P'
import socket, sys, time
for cmd in sys.argv[1:]:
    for _ in range(50):
        try:
            s = socket.socket(socket.AF_UNIX); s.connect("/tmp/fp.sock"); break
        except OSError: time.sleep(0.2)
    s.sendall(cmd.encode()); s.close(); time.sleep(0.5)
P
echo "--- lista antes"; fprintd-list root; echo "codigo=$?"
echo "--- cadastrar"; timeout 40 stdbuf -oL fprintd-enroll root & p=$!; sleep 3
python3 -I /tmp/dedo.py "SCAN dedo1" "SCAN dedo1" "SCAN dedo1" "SCAN dedo1" "SCAN dedo1" "SCAN dedo1"; wait $p; echo "codigo=$?"
echo "--- lista depois"; fprintd-list root; echo "codigo=$?"
echo "--- conferir certo"; timeout 30 stdbuf -oL fprintd-verify root & p=$!; sleep 3; python3 -I /tmp/dedo.py "SCAN dedo1"; wait $p; echo "codigo=$?"
echo "--- conferir errado"; timeout 30 stdbuf -oL fprintd-verify root & p=$!; sleep 3; python3 -I /tmp/dedo.py "SCAN outro"; wait $p; echo "codigo=$?"
echo "--- apagar"; fprintd-delete root; fprintd-list root
echo "--- registro"; tail -n 20 /tmp/fprintd.log
