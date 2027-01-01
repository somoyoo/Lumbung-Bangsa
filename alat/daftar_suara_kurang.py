#!/usr/bin/env python3
"""Mengumpulkan kalimat yang tampil sebagai teks saja (belum ada suaranya) ke SUARA_KURANG.md."""
import re, glob, os
A = os.path.dirname(os.path.abspath(__file__)); G = A + "/../game/"
urut = ["prolog", "bab1", "bab2", "bab3", "bab4", "bab5", "bab6", "penutup"]
ada = set(l.split("\t")[0][:-4] for l in open(G + "suara/daftar_suara.tsv", encoding="utf8") if ".ogg" in l)
o = ["# Kalimat yang belum bersuara", "", "Kalimat ini tampil sebagai teks saja di game. Kalau nanti direkam, kirim satu berkas .ogg per baris.", ""]
n = 0
for b in urut:
    s = open(G + f"bab/{b}.gd", encoding="utf8").read(); baris = []
    for k in re.findall(r'ucap\("([a-z0-9_]+)"', s):
        if k not in ada: print("SUARA TIDAK ADA:", b, k)
    for m in re.finditer(r'teks\("([^"]*)", "([^"]*)"|lihat\([^;\n]*?, "([^"]*)", "", "([^"]*)"', s):
        x = (m[1], m[2], "cerita") if m[1] is not None else ("BARA", m[4], "saat memeriksa: " + m[3])
        if x not in baris: baris.append(x)
    for x in re.findall(r'batas_teks = "([^"]*)"', s): baris.append(("BARA", x, "keluar kampung terlalu dini"))
    if baris:
        o += [f"## {b.capitalize()}", "", "| Tokoh | Kalimat | Kapan |", "|---|---|---|"] + [f"| {a} | {t} | {k} |" for a, t, k in baris] + [""]; n += len(baris)
o.append(f"Jumlah: {n} kalimat.")
open(A + "/../SUARA_KURANG.md", "w", encoding="utf8").write("\n".join(o) + "\n")
