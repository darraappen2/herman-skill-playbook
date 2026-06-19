# Skill Eksekusi - Herman's Playbook

## 🎯 Prinsip Utama

1. **🔥 LOAD SKILL DULU, baru eksekusi** - WAJIB pakai `skill_view(name='...')` SEBELUM jalankan task. Skill kasih knowledge & workflow yang benar. Jangan langsung `execute_code`/`terminal` tanpa panduan.
2. **Eksekusi dulu, diskusi belakangan** - Jalankan command, lihat hasil, baru koreksi
3. **Cek dulu sebelum install** - Inspect repo/file sebelum eksekusi
4. **Backup sebelum ubah** - Selalu backup config/DB sebelum modifikasi
5. **Verify after execution** - Pastikan hasil akurat sebelum kabarkan

### ⚠️ Kapan pakai Skill vs Execute Code

| Situasi | Gunakan | Contoh |
|---------|---------|--------|
| Analisa data, download, ETL | **skill_view** dulu → `terminal`/`execute_code` | `skill_view('gdrive-csv-duckdb')` lalu query |
| Install tool/plugin dari GitHub | **skill_view** dulu → `terminal` | `skill_view('github-repo-management')` |
| Setup service (9Router, dll) | **skill_view** dulu → `terminal` | `skill_view('service-management')` |
| Task ad-hoc, script sekali jalan | `execute_code` langsung | Hitung ringkas, convert format |
| Query sederhana 1 baris | `terminal` langsung | `duckdb db.duckdb -c "SELECT 1"` |

**Rule: Kalau ada skill yang relevan, WAJIB load dulu. Skill = knowledge base agent. Tanpa skill, agent cuma nebak.**

---

## 🛠️ Skill Inventory

### 1. GitHub Skill Installation
```bash
# Inspect repo structure
python -c "import urllib.request, json; url='https://api.github.com/repos/<owner>/<repo>/contents/'; req=urllib.request.Request(url, headers={'User-Agent':'Mozilla/5.0'}); data=json.load(urllib.request.urlopen(req)); print('\n'.join(item['name']+'|'+item['type'] for item in data))"

# Clone & install
git clone --depth 1 <repo-url> /tmp/<repo-name>
cp -r /tmp/<repo-name>/skills/<skill-name> ~/.hermes/skills/
```

### 2. Plugin Installation (Platform/Adapter)
```bash
# For Hermes plugins (not skills)
cp -r /tmp/<repo>/kirimchat-platform /usr/local/lib/hermes-agent/plugins/
# Verify structure
ls -la /usr/local/lib/hermes-agent/plugins/<plugin-name>/
```

### 3. Service Management
```bash
# Start in background with persistence
terminal(background=true, notify_on_complete=false) <command>

# Check status
process(action='poll', session_id='proc_xxx')

# Health check
curl -s http://localhost:<port>/ | head -c 200
ss -ltnp | rg ':<port>'
```

### 4. Database Operations
```bash
# DuckDB analysis
duckdb /path/to/db.duckdb -c "SELECT * FROM table LIMIT 5"

# Backup before reimport
cp /path/to/db.duckdb /path/to/db.duckdb.bak.$(date +%Y%m%d)

# CSV import
duckdb /path/to/db.duckdb -c "CREATE TABLE IF NOT EXISTS data AS SELECT * FROM read_csv_auto('/path/to/file.csv')"
```

### 5. API Configuration
```bash
# Set config via hermes CLI
hermes config set <key> <value>

# Example: 9Router integration
hermes config set model.provider ''
hermes config set model.base_url 'http://localhost:20128/v1'
hermes config set model.api_key '<api-key>'
hermes config set model.default '<provider>/<model-id>'
```

### 6. Data Analysis (DuckDB)
```bash
# Quick query
duckdb /path/to/db.duckdb -c "SELECT column, count(*) as cnt FROM table GROUP BY column ORDER BY cnt DESC"

# Analisis per divisi/bulan/department/outlet
duckdb /path/to/db.duckdb -c "
  SELECT
    bulan,
    divisi,
    department,
    outlet,
    count(*) as transaksi,
    sum(nominal) as total_nominal
FROM data
GROUP BY bulan, divisi, department, outlet
ORDER BY bulan, total_nominal DESC
"

# Export hasil analisis ke CSV
duckdb /path/to/db.duckdb -c "
  COPY (SELECT * FROM analysis_table) TO '/path/output.csv' (HEADER, DELIMITER ',');
"

# Analisis dari Python (execute_code)
import duckdb
con = duckdb.connect('/path/to/db.duckdb')
df = con.execute("""
  SELECT bulan, divisi, count(*) as cnt, sum(nominal) as total
  FROM data GROUP BY bulan, divisi ORDER BY bulan, total DESC
""").fetchdf()
print(df)
con.close()
```

### 7. Memory Management (Hermes Memory Tool)
```
# Simpan fakta penting (persistent, cross-session)
memory(action='add', target='memory', content='User ingin backup DB setiap jam 2 WIB')
memory(action='add', target='user', content='User suka bahasa kasual Indonesia, panggil PakBos')

# Update fakta yang sudah ada
memory(action='replace', target='memory', old_text='backup DB setiap jam 2', content='backup DB setiap jam 3 WIB')

# Hapus fakta yang sudah tidak relevan
memory(action='remove', target='memory', old_text='backup DB setiap jam')

# Yang HARUS di-save ke memory:
# - Nama user / preferensi komunikasi
# - Password/credential pattern (jangan plaintext!)
# - Path project yang sering dipakai
# - Konvensi kerja (bahasa, format output)
# - Kesalahan yang pernah terjadi & cara fix

# Yang TIDAK boleh di-save:
# - Status task sementara (pakai todo/session_search)
# - Data yang akan stale dalam 7 hari
# - Proses/log hasil kerja
```

### 8. Upload to Google Drive (rclone)
```bash
# Setup rclone (sudah terinstall, remote name: drive)
rclone listremotes  # cek remote name

# Upload file ke GDrive
rclone copy /path/to/local/file.csv drive:BackupFolder/ --progress

# Upload folder recursively
rclone copy /path/to/folder/ drive:TargetFolder/ --progress

# Upload dengan --fast-list (lebih cepat untuk banyak file)
rclone copy /path/to/big-folder/ drive:Target/ --fast-list --progress

# Sync (hapus file di remote yang tidak ada di local)
rclone sync /path/to/local/ drive:TargetFolder/ --progress

# Cek list file di remote
rclone ls drive:TargetFolder/ --max-depth 1

# Backup Hermes config (contoh)
rclone copy ~/.hermes/ drive:HermesBackups/ --fast-list --progress

# Download dari GDrive
rclone copy drive:SourceFolder/file.csv /path/to/local/ --progress
```

#### Backup Hermes via Cron
```python
# /root/.hermes/scripts/backup.sh (dijalankan cron)
#!/bin/bash
BACKUP_DIR="/tmp/hermes-backup-$(date +%Y%m%d)"
mkdir -p "$BACKUP_DIR"
cp -r ~/.hermes/skills/ "$BACKUP_DIR/skills/"
cp -r ~/.hermes/config.yaml "$BACKUP_DIR/"
cp -r ~/.hermes/memories/ "$BACKUP_DIR/"
tar czf "$BACKUP_DIR.tar.gz" -C /tmp "hermes-backup-$(date +%Y%m%d)"
rclone copy "$BACKUP_DIR.tar.gz" drive:HermesBackups/ --fast-list
rm -rf "$BACKUP_DIR" "$BACKUP_DIR.tar.gz"
```

---

## 🔄 Workflow Templates

### A. Install & Setup GitHub Repo
1. `git clone --depth 1 <repo>` ke `/tmp/`
2. Inspect struktur: `find /tmp/<repo> -maxdepth 2 -type f`
3. Tentukan tipe: skill atau plugin
4. Copy ke lokasi yang benar
5. Verifikasi dengan `skills_list` atau cek file
6. Test jika ada API/config

### B. Start Long-Running Service
1. Gunakan `terminal(background=true)`
2. Set `notify_on_complete=false` untuk server/daemon
3. Poll untuk status: `process(action='poll')`
4. Health check dengan `curl` atau `ss`
5. Log output ke file jika perlu

### C. Debug Service Failure
1. Cek process: `ps -ef | rg <service>`
2. Cek port: `ss -ltnp | rg ':<port>'`
3. Cek logs: `cat /tmp/<service>.log`
4. Test manual: `curl -sv http://localhost:<port>/`
5. Cek dependencies: `which <binary>`, `ldd <binary>`

---

## 💡 Tips & Pitfalls

### Yang Harus Dilakukan
- ✅ Selalu `git clone --depth 1` untuk hemat space
- ✅ Backup sebelum modifikasi DB/config
- ✅ Cek port yang sudah dipakai sebelum bind
- ✅ Gunakan `timeout` untuk test command yang mungkin hanging
- ✅ Log output ke file untuk background process

### Yang Harus Dihindari
- ❌ Jangan jalankan service panjang di foreground
- ❌ Jangan skip backup untuk file penting
- ❌ Jangan assume port tersedia tanpa cek
- ❌ Jangan gunakan `nohup`/`disown` di runtime Hermes (blocked)
- ❌ Jangan langsung trust output tanpa verifikasi

---

## 📝 Contoh Skill Execution

### Install External Skill
```bash
# User: "Install https://github.com/kirimchat/hermes"
# 1. Inspect repo
git clone --depth 1 https://github.com/kirimchat/hermes.git /tmp/kirimchat-hermes
find /tmp/kirimchat-hermes -maxdepth 3 -type d | sort

# 2. Check if it's skill or plugin
ls -la /tmp/kirimchat-hermes/kirimchat-platform/
cat /tmp/kirimchat-hermes/kirimchat-platform/plugin.yaml

# 3. Install as plugin
cp -r /tmp/kirimchat-hermes/kirimchat-platform /usr/local/lib/hermes-agent/plugins/kirimchat

# 4. Verify
ls -la /usr/local/lib/hermes-agent/plugins/kirimchat/
```

### Start 9Router Proxy
```bash
# User: "Start 9router"
# 1. Check if already running
pgrep -af 9router || true

# 2. Start in background
terminal(background=true, notify_on_complete=false) 9router -n --skip-update -l

# 3. Verify
sleep 4
curl -s http://localhost:20128/ | head -c 200
ss -ltnp | rg ':20128'
```

---

## 🔧 Command Reference

### File Operations
- `read_file(path, offset, limit)` - Read with line numbers
- `write_file(path, content)` - Overwrite file
- `patch(path, old_string, new_string)` - Targeted edit
- `search_files(pattern, target)` - Search files/content

### Terminal
- `terminal(command, background, timeout)` - Execute commands
- `process(action, session_id)` - Manage background processes

### Browser
- `browser_navigate(url)` - Open page
- `browser_click(ref)` - Click element
- `browser_type(ref, text)` - Type in field

### Skills
- `skills_list` - List available skills
- `skill_view(name)` - Load skill content
- `skill_manage(action, name)` - Create/update/delete skills

---

*Last updated: 2026-06-15 by Herman*
