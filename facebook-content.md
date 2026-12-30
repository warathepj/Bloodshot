# Facebook Content — Bloodshot × OpenCode

## โพสต์หลัก (Long-form)

🎬 **Bloodshot: เขียนวิดีโอ 3D ด้วยโค้ด แทนการคลิก 5 โปรแกรม — และให้ AI Agent เรนเดอร์ตรวจงานเองได้**

หลายคนอาจเคยได้ยินชื่อ **Bloodshot** (`anomalyco/bloodshot`) โปรเจกต์ Code-first Film Studio โอเพนซอร์ส (MIT) จากทีมเดียวกับ **OpenCode** (Anomaly) ที่เพิ่งเปิดตัวช่วงปลายธันวาคม 2026

แนวคิดคือ: แทนที่จะนั่งคลิกใน 5 โปรแกรมแยกกัน เราเขียน "หนัง" เป็นโค้ดภาษา **Blood** (`blood-lang.org`) แล้ว compile ออกมาเป็น native binary เดียวขนาดเล็ก (~5 MB) ที่เรนเดอร์ภาพและเสียงได้ deterministic ทุกเฟรม

✨ **จุดเด่นที่น่าสนใจ**
• **Deterministic Rendering** — ทุกเฟรมเรนเดอร์แยกกันได้ ผลเหมือนกันทุกเครื่อง แบ่งเฟรมไปเรนเดอร์หลายเครื่อง (sharding) หรือสั่งเฉพาะเฟรมที่อยากเช็กได้ทันที
• **All-in-one Pipeline** — 3D modeling & textures (Lathe, Sweep, Loft, SDF, PBR, glTF/GLB), Path Tracing & Shading (MetalRT บน Apple Silicon, CPU/WGSL บน Linux, OpenPBR, Subsurface, Dispersion, AgX/OCIO), Simulation & FX (ของเหลว ไฟ ควัน แตกหัก ผม พืช พาร์ติเคิล rigging + lip-sync), 2D/Editing/Audio (Kinetic Typography, Timeline, LUTs, H.264/HEVC/ProRes/EXR, BeatGrid)
• **ออกแบบมาเพื่อ AI Agent** — มี CLI ให้ agent ค้นหา API (`catalog`), ตรวจคุณภาพ (`verify`, `measure`, `qa`), ปรับพารามิเตอร์แบบไม่ต้อง recompile (`--set`), ส่องค่าพิกเซล (`--pick`) และมี `SKILL.md` ให้โหลดเข้า OpenCode ได้ตรง ๆ

🤖 **ทำไม Bloodshot + OpenCode ถึงเข้ากันมาก**
ทั้งสองมาจากทีมเดียวกัน ทำให้ตั้งค่าให้ OpenCode เห็น skill `bloodshot`, รู้จักคำสั่ง `catalog`/`verify`/`measure`/`qa` และวนลูปทำงานเองได้:
1. `catalog` หา API/contract ก่อนเขียน
2. เขียนซีนใน `src/examples/studies/`
3. `verify` จนได้ `CLEAN`
4. ปรับแสง/สีด้วย `--set`, `--stills`, `--pick`, `measure`, `qa`
5. ค่อยเรนเดอร์วิดีโอจริงหลังภาพนิ่งผ่าน

🧪 **สิ่งที่เราทดสอบจริงในโปรเจกต์นี้**
• ติดตั้ง build-from-source บน Linux x86-64 (Ubuntu) ด้วย Blood 0.0.23 pinned ผ่าน `./scripts/bloodshot setup`
• `verify copper_relay` → **CLEAN (150 frames, 0 findings)**
• ทดสอบ `catalog`, `list`, `probe`, เรนเดอร์ภาพนิ่ง, `--set key_x=2.85`, `--pick 320,180` → HIT, `measure`, `image probe`, `qa` ภาพ/เสียงผ่าน
• ตั้งค่า OpenCode V2 (`opencode.jsonc`): โหลด skill จาก `upstream/bloodshot/skills`, อนุญาต shell เฉพาะคำสั่ง `./scripts/bloodshot *`, `./scripts/measure *`, `./target/*`, `blood *`, `bloodshot *` — คำสั่งอื่น ask, `git push` deny
• สั่ง OpenCode สร้างซีน **"ลูกแก้วใสบนพื้นไม้ ไฟสตูดิโอ 3 จุด"** → `src/examples/studies/glass_wood_studio.blood`
  – ลูกแก้ว IOR 1.515 transmission 1.0, พื้นไม้ quartersawn oak, ไฟ 3 จุด (key 4700K / fill 7200K / rim 5600K + HDRI studio)
  – `verify` → **CLEAN (144 frames, 0 findings)**, `--lint` clean
  – `--pick` ตรวจแสงที่ลูกแก้ว/พื้น, `--set glass_roughness=0.08` เปลี่ยน 26.6% ของพิกเซล (PSNR 42 dB), `qa` ทุกเฟรมผ่าน
  – ภาพนิ่ง 640×360 SPP 32 ดูสะอาดขึ้นชัดเจนหลังปรับจาก SPP 8
  – พรีวิว 640×360 @30fps 72 เฟรม เรนเดอร์บน CPU/llvmpipe ~8.3 นาที

📌 **ข้อควรรู้ก่อนลอง**
• v0.1.0 เน้น macOS (Apple Silicon) และ Linux — Windows แนะนำ WSL2 หรือ Docker
• Linux ต้องมี clang, glslc, FFmpeg 8.0+, Vulkan/Mesa, wgpu-native v29 และ CPU x86-64-v3 (AVX2/BMI2)
• ยัง early release ไม่มี GUI/Visual Editor ทุกอย่างเป็นไฟล์ข้อความ (เหมาะกับ Git + AI agent มาก)
• ข้อจำกัดทางเทคนิค: `verify` ผ่านง่าย แต่ full repo gate `./scripts/bloodshot check` ใน container ที่ใช้ FFmpeg 8.0 ยังมี 28/3401 tests ล้มในหมวด video/encode (CI upstream ใช้ FFmpeg 8.1.3 pinned)

🔗 ลองเล่นเอง: `github.com/anomalyco/bloodshot` • `blood-lang.org`
📁 โปรเจกต์ทดสอบของเรา: `github.com/warathepj/Bloodshot`

#Bloodshot #OpenCode #Anomaly #BloodLang #CodeFirst #3D #AIAgent #PathTracing #DeveloperTools #OpenSource

---

## โพสต์สั้น (Short / Reels caption)

🎬 เขียนหนัง 3D ด้วยโค้ด แล้วให้ AI Agent เรนเดอร์+ตรวจภาพเองได้จริง!

Bloodshot (ทีมเดียวกับ OpenCode) คือ Code-first Film Studio ภาษา Blood — compile เป็น binary เดียว ~5 MB, เรนเดอร์ deterministic, ครบทั้ง 3D, path tracing, simulation, 2D, ตัดต่อ และเสียงในที่เดียว

เราลอง build บน Linux + ตั้ง OpenCode ให้โหลด skill `bloodshot` แล้วสั่งสร้างซีน "ลูกแก้วใสบนพื้นไม้ ไฟ 3 จุด" — agent ใช้ `catalog` หา API → `verify` จน CLEAN → `--set`/`--pick`/`qa` ตรวจงานเอง → เรนเดอร์พรีวิว 640×360 SPP 32 ได้ผลจริงใน ~8 นาทีบน CPU

early release แต่ทิศทางน่าสนใจมากสำหรับสาย AI-native creative coding 🚀

#Bloodshot #OpenCode #CodeFirst #3D #AIAgent #BloodLang

---

## Hashtags / Notes

- แหล่งข้อมูล: `docs/1.md`, `docs/2.md`, `docs/checklist.md`, `docs/media/glass_preview.mp4`
- รูป/คลิปประกอบ: `upstream/bloodshot/target/gws_pass3/f0.png` (still 640×360 SPP 32), `docs/media/glass_preview.mp4` (preview 30fps)
- ปรับโทนได้: สาย dev / สาย creative / สาย AI tools
