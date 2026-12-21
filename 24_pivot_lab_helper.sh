#!/usr/bin/env bash

echo "[*] Pivot lab setup guidance"

echo "Topology:"
echo "
Kali (attacker) ----> Victim 1 ----> Victim 2 (hidden subnet)
"

echo "Recommended setup:"

echo "VM1 (Kali):"
echo "  Adapter1: Host-only (192.168.56.x)"

echo "VM2 (Victim1):"
echo "  Adapter1: Host-only"
echo "  Adapter2: Internal network (pivot_net)"

echo "VM3 (Victim2):"
echo "  Adapter1: Internal network (pivot_net)"

echo "
Then practice:
- SSH tunneling
- Proxychains
- Meterpreter pivot
- chisel / ligolo-ng
"

echo "[✔] Pivot lab instructions ready"
