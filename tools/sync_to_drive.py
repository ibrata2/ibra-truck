#!/usr/bin/env python3
"""ينسخ لعبة IBRA TRUCK إلى داخل IBRA DRIVE (مجلد truck/) كطور «أساطير الطرق».
الاستخدام: python3 tools/sync_to_drive.py <مسار ibra-drive>"""
import os, re, shutil, sys

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game")
DST = os.path.join(sys.argv[1], "truck")
DIRS = ["scripts", "shaders", "fonts", "models", "sounds", "murals"]

if os.path.isdir(DST):
    shutil.rmtree(DST)
for d in DIRS:
    for root, _, files in os.walk(os.path.join(SRC, d)):
        for f in files:
            if f.endswith(".import") or f.endswith(".uid") or ("cars" in root and f.endswith((".jpg", ".png"))):
                continue
            src = os.path.join(root, f)
            rel = os.path.relpath(src, SRC)
            dst = os.path.join(DST, rel)
            # تصاميم السيارات الموجودة أصلاً بمجلد IBRA DRIVE ما ننسخها مرتين
            if rel.startswith(os.path.join("models", "cars")) and os.path.exists(os.path.join(sys.argv[1], "models", f)):
                continue
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            if f.endswith((".gd", ".gdshader", ".gdshaderinc")):
                s = open(src, encoding="utf-8").read()
                for dd in DIRS:
                    s = s.replace('res://%s/' % dd, 'res://truck/%s/' % dd)
                # الـ autoload داخل IBRA DRIVE اسمه TGame (لأن Game محجوز للعبة الأم)
                s = re.sub(r'\bGame\.', 'TGame.', s)
                s = s.replace('class_name Game\n', '')
                open(dst, "w", encoding="utf-8").write(s)
            else:
                shutil.copy2(src, dst)
# أيقونة الطور
os.makedirs(os.path.join(DST, "icons"), exist_ok=True)
shutil.copy2(os.path.join(SRC, "icons", "icon_rounded_1024.png"), os.path.join(DST, "icons", "legends.png"))
print("synced ->", DST)
