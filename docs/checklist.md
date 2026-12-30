ต้องปรับครับ เพราะ **OpenCode** กับ **Bloodshot** มาจากทีมเดียวกัน (Anomaly) ทำให้ทำงานร่วมกันได้เนียนมาก แต่มีจุดสำคัญที่ต้องเพิ่มเข้าไปในเช็กลิสต์ 2–3 จุด เพื่อให้ OpenCode รู้จักคำสั่งและใช้งาน Bloodshot ได้เต็มที่โดยไม่หลงทาง:

### จุดที่ต้องปรับเพิ่มสำหรับ OpenCode

1. **ตำแหน่งไฟล์ `SKILL.md` / `AGENTS.md`:** ใน OpenCode จะโหลด context และคำสั่งเฉพาะทางจากไฟล์ `AGENTS.md` หรือโฟลเดอร์ `.opencode/` (หรือโหลด `SKILL.md` จาก repo `anomalyco/bloodshot` โดยตรง) ควรเช็กให้แน่ใจว่า OpenCode เห็นคำสั่งอย่าง `catalog`, `measure`, `qa`
2. **สิทธิการรันคำสั่ง (Permissions):** ต้องตั้งค่าให้ OpenCode รันคำสั่ง CLI ของ `bloodshot` และ `blood` ได้ในสภาพแวดล้อมที่แยกไว้ (เช่น ใน WSL2 หรือ Docker Sandbox) เพื่อไม่ให้ต้องมากดยืนยันทุกรอบเวลา Agent วนลูปเรนเดอร์เช็กผล
3. **Loop การทำงานของ Agent:** สั่งให้ Agent ใช้ `bloodshot --set` และ `--pick` เพื่อแก้พารามิเตอร์และตรวจสี/แสงเองก่อนจบงาน

---

นี่คือเช็กลิสต์ฉบับอัปเดตแบบ **Plain Text** สำหรับก๊อปปี้ไปใช้งานคู่กับ OpenCode ได้เลยครับ:

```text
Bloodshot + OpenCode Dev Testing Checklist

1. เตรียมสภาพแวดล้อม
[ ] เปิดใช้งาน Linux หรือ WSL2 (Ubuntu) — Bloodshot v0.1.0 เน้น macOS (Apple Silicon) และ Linux
[ ] เตรียมโฟลเดอร์โปรเจกต์แยก (หรือ Docker Sandbox) — แยกสภาพแวดล้อมและกัน dependencies ชนกับโปรเจกต์หลัก
[ ] ตรวจสอบ Git, เครื่องมือ build พื้นฐาน (git, curl, build-essential) และเช็กว่า OpenCode พร้อมใช้งานใน Terminal

2. ติดตั้ง & Build Bloodshot
[ ] Clone repo: anomalyco/bloodshot — git clone https://github.com/anomalyco/bloodshot.git && cd bloodshot
[ ] เช็ก README.md เพื่อดูวิธีติดตั้ง Blood compiler ล่าสุด (อ้างอิงจาก repo หรือ blood-lang.org)
[ ] ติดตั้ง Blood compiler และ build Bloodshot CLI — ทดสอบว่ารัน bloodshot --help ใน Terminal ได้

3. ทดสอบ CLI & เรนเดอร์แรก (Manual Check)
[ ] ทดสอบคำสั่ง bloodshot catalog — เช็ก API สำหรับ 3D primitives, shaders และ simulation
[ ] รันเรนเดอร์ภาพนิ่ง 1 เฟรมเพื่อเช็กความเร็วและผลลัพธ์ — ลองใช้ flag --set ปรับค่าและ --pick ตรวจค่าพิกเซล
[ ] ทดสอบคำสั่ง bloodshot measure และ bloodshot qa — ดู output ที่ AI Agent จะใช้ตรวจสอบคุณภาพ

4. เชื่อมต่อ & ตั้งค่า OpenCode
[ ] หาไฟล์ SKILL.md ใน repo ของ bloodshot แล้วเชื่อมเข้ากับ OpenCode (เช่น ใส่ใน AGENTS.md หรือ config skill ของโปรเจกต์)
[ ] ตรวจสอบสิทธิ์การรัน Terminal ใน OpenCode ให้สามารถเรียกใช้ bloodshot CLI และอ่านไฟล์ภาพ/log ผลลัพธ์ได้
[ ] ตั้งค่าให้ OpenCode ทำงานอยู่ภายในโฟลเดอร์ทดสอบหรือ Sandbox เท่านั้น

5. ทดสอบให้ OpenCode เขียนซีน 3D
[ ] สั่ง OpenCode สร้างซีนเล็กๆ เช่น "สร้างฉากลูกแก้วใสบนพื้นไม้ ใช้ไฟสตูดิโอ 3 จุด"
[ ] กำชับใน Prompt ให้ Agent ใช้ bloodshot catalog หา API ก่อนเขียน และใช้ --set / --pick / qa ตรวจเช็กผลหลังเรนเดอร์
[ ] ตรวจดูไฟล์โค้ดที่ได้และภาพผลลัพธ์สุดท้ายว่าตรงตามที่สั่งไหม

```
