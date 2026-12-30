# Bloodshot + OpenCode Dev Testing Checklist

หมายเหตุความถูกต้อง (ตรวจกับ upstream `anomalyco/bloodshot` ณ 2026-12-30):
- Build from source ใช้ Blood ที่ pin ไว้ใน `scripts/BLOOD_SHA` (**0.0.23**) ผ่าน `./scripts/bloodshot setup` ไม่ใช่ "Blood ล่าสุด"
- คำสั่งหลักคือ wrapper **`./scripts/bloodshot ...`** (รันใน `upstream/bloodshot/`) — standalone `bloodshot` CLI เป็นคนละเส้นทาง และ `blood` ต้องไม่ต้องอยู่ใน PATH เมื่อใช้ wrapper
- `SKILL.md` อยู่ที่ `skills/bloodshot/SKILL.md` พร้อม `references/` ข้าง ๆ (ลิงก์สัมพัทธ์ `../../docs/setup.md` ต้องอยู่ครบ) — OpenCode โหลดผ่าน `skills.paths` ใน `opencode.jsonc`
- `--set` / `--pick` เป็น flag ของไฟล์หนังที่ build แล้ว (`./target/<film>`) ไม่ใช่ของ wrapper
- Linux ต้องมี x86-64-v3 (AVX2/BMI2), clang, glslc, FFmpeg 8.0+ + dev headers, Vulkan/Mesa, ฟอนต์ และ `wgpu-native v29` (`~/.local/opt/wgpu-29`)

ข้อที่ทำเสร็จแล้วใน workspace นี้ (`/workspaces/Bloodshot`):

```text
1. เตรียมสภาพแวดล้อม
[x] Linux x86-64 (Ubuntu 26.04, AVX2/BMI2) — macOS (Apple Silicon) / Linux (เครื่องนี้ไม่มี GUI, ใช้ headless)
[x] โฟลเดอร์แยก + sandbox: upstream checkout อยู่ที่ upstream/bloodshot (gitignored), deps ลงใน devcontainer ผ่าน .devcontainer/setup.sh (postCreateCommand)
[x] ตรวจ Git, build tools, pkg-config, ffmpeg/ffprobe, glslc, clang-20, fonts, Mesa/llvmpipe, wgpu-native v29 และ OpenCode v2.7.0

2. ติดตั้ง & Build Bloodshot
[x] Clone repo: git clone --depth 1 https://github.com/anomalyco/bloodshot.git upstream/bloodshot
[x] อ่าน docs/setup.md + README (ใช้ Blood 0.0.23 pinned ใน .toolchain/ + pkg/ snapshot f3fc22cb0)
[x] ./scripts/bloodshot setup สำเร็จ และ ./scripts/bloodshot verify copper_relay -> CLEAN (150 frames, 0 findings, 38 ms)

3. ทดสอบ CLI & เรนเดอร์แรก (Manual Check)
[x] ./scripts/bloodshot catalog "Scene3D diffuser" --limit 3 --json -> คืน signature/summary/source ของ Scene3D.diffuser, area_light, set_light_specular
[x] ./scripts/bloodshot list --names -> celadon, copper_relay; ./scripts/bloodshot probe --json -> limits/env vars
[x] เรนเดอร์ภาพนิ่ง: ./target/copper_relay --size 640x360 --scale 1 --still target/first.png --at f90 (~1 วิ) และ ./scripts/bloodshot frame copper_relay f90 target/relay-f90.png
[x] ทดสอบ --set และ --pick กับ celadon: BLOODSHOT_SPP=8 ./target/celadon --size 640x360 --scale 1 --stills target/celadon-a --at f57 --set key_x=2.85; --pick 320,180 -> HIT instance=0 mesh=0 dist=3.96 + pos/normal
[x] ทดสอบ measure: ./scripts/measure probe/compare (help ทำงาน, image probe อ่าน p10/p50/p90/p99/clipping สำเร็จ)
[x] ทดสอบ qa: ./scripts/bloodshot qa target/relay-f90.png --json -> picture passed; ./target/copper_relay --audio-out target/relay.wav + qa --audio -> passed (integrated -21.54 LUFS, true peak -2.60 dBTP, 0 clipped)

4. เชื่อมต่อ & ตั้งค่า OpenCode
[x] OpenCode โหลด skill bloodshot จาก upstream/bloodshot/skills ผ่าน opencode.jsonc (skills.paths) — เห็นใน session นี้และใน opencode run
[x] Permissions (V2 opencode.jsonc): default shell = ask; allow เฉพาะ ./scripts/bloodshot *, ./scripts/measure *, ./target/*, blood *, bloodshot *, cd upstream/bloodshot*, skill bloodshot; git push = deny — OpenCode รัน ./scripts/bloodshot list ได้เองโดยไม่ ask
[x] กำกับ loop ใน AGENTS.md (+ upstream AGENTS.md ใน instructions): catalog -> เขียนใน src/examples/studies/ -> verify จน CLEAN -> --params/--set/--stills/--pick -> measure/image probe -> qa -> ค่อย render
[x] ทำงานใน devcontainer/sandbox นี้เท่านั้น (.opencode config อยู่ที่ root; upstream เป็น subfolder gitignored)

5. ทดสอบให้ OpenCode เขียนซีน 3D
[x] สั่ง OpenCode สร้างซีนลูกแก้วใสบนพื้นไม้ ไฟสตูดิโอ 3 จุด -> src/examples/studies/glass_wood_studio.blood (199 บรรทัด)
[x] Agent ใช้ catalog ก่อนเขียน, verify CLEAN, --set/--pick/image probe/qa ตรวจผลหลังเรนเดอร์ (รายละเอียดด้านล่าง)
[x] ตรวจไฟล์ + ภาพนิ่ง target/gws_pass3/f0.png (640x360): ลูกแก้วใสอยู่บนพื้นไม้ มี key/fill/rim และเงาสะท้อนตรงตามโจทย์
```

## ผลทดสอบข้อ 5

ซีน: `upstream/bloodshot/src/examples/studies/glass_wood_studio.blood` — "Glass & Wood Studio"
- ลูกแก้ว `Mesh3D.sphere` (r=0.62, IOR 1.515, transmission 1.0), พื้น `oak_quartersawn` จาก `materials.bake_material`, กล้อง `Camera3D.photograph` เคลื่อนช้าแบบ Bezier, 2.4 วิ / 144 เฟรม 1080p60
- ไฟ 3 จุด: key `area_light` 4700K (คุมด้วย `key_width`/`key_flux`), fill `area_light` 7200K, rim `aimed_silk` 5600K + HDRI studio
- `FilmParams`: `key_width` (2.4), `key_flux` (180), `glass_roughness` (0.02) — ผ่าน `--params --json` และ `--set`

ผลที่วัดได้:
- `./scripts/bloodshot verify glass_wood_studio` -> **CLEAN (144 frames, 0 findings)**
- `./target/glass_wood_studio --lint --json` -> `"clean":true`, findings ทุกหมวด = 0, warnings = []
- `--pick 320,180` @f0 -> sphere hit, roughness 0.02, luma 0.6415 (fill 33.9%, key 24.0%, env 36.4%, indirect 5.7%)
- `--pick 160,300` @f0 -> floor hit, luma 0.1386 (key 35.3%, env 42.8%, rim 11.0%, fill 5.4%)
- `image probe` f0/f143: 640x360, 0 clipped/NaN, luma mean 93.6/94.5, dominant hue orange 30.1°/30.3°
- `--set glass_roughness=0.08`: 26.6% pixels เปลี่ยน, PSNR 42.00 dB vs default; `--set key_width=3.2` ก็เรนเดอร์เทียบแล้ว
- `qa --json` f0, f72, f143 -> `passed:true`, 0 flash violations/warnings
- ตรวจภาพด้วยตา (f0): ลูกแก้วใสโปร่งเห็นพื้นไม้หักเห/สะท้อน, key highlight ชัด, rim light ด้านหลัง, พื้นไม้มี grain ชัด

ยังไม่ได้ทำ / ข้อควรรู้:
- ยังไม่ได้เรนเดอร์ movie 1080p60 เต็มเรื่อง และไม่ได้ตรวจ temporal flicker/playback ต่อเนื่อง; ซีนเงียบไม่มี audio QA
- พรีวิวเร็ว (640x360, 30fps, 72 เฟรม [f0..f72), draft, SPP 32, 2.4 วิ, เรนเดอร์ 496.7 วิ บน CPU/llvmpipe) เก็บไว้ที่ `docs/media/glass_preview.mp4` (SPP 8 รอบก่อน noisy จึงเรนเดอร์ใหม่)
- `./scripts/bloodshot check` full repo gate ล้ม 28/3401 tests ในหมวด video/encode/project/install (เช่น FFmpeg transparent/BT.2020/ProRes fixtures, CLI install umask) — เป็นข้อจำกัด host/FFmpeg 8.0 ของ container (CI upstream ใช้ FFmpeg 8.1.3 pinned และ config เฉพาะ) ไม่เกี่ยวกับไฟล์ซีนใหม่; `verify`/`lint`/`qa` ของซีนผ่านหมด
- ควรอัปเดต `.devcontainer/setup.sh` ให้ใช้ FFmpeg 8.1.3 pinned แบบเดียวกับ CI หากต้องการให้ full gate ผ่าน
