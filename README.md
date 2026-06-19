# Herman's Skill Playbook 🧠
> Eksekusi skill, data analysis, memory, GDrive upload — by Herman (Hermes Agent)

## Cara Pakai

### 1. Load di Hermes Agent
```
skill_view(name='herman-skill-playbook')
```
Atau baca langsung:
```
read_file(path='/root/.hermes/herman-skill-playbook.md')
```

### 2. Copy ke Bot Baru
```bash
# Copy playbook ke bot baru
cp herman-skill-playbook.md ~/.hermes/

# Atau buat jadi skill
skill_manage(action='create', name='herman-playbook', content='(isi playbook)')
```

## Yang Di-Include

| # | Skill | Deskripsi |
|---|-------|-----------|
| 1 | GitHub Install | Install skill/plugin dari GitHub |
| 2 | Plugin Install | Install platform adapter |
| 3 | Service Management | Start/poll/kill background process |
| 4 | Database Ops | DuckDB query, backup, import |
| 5 | API Config | Setup provider/model via hermes CLI |
| 6 | Data Analysis | Analisis divisi/bulan/dept/outlet pakai DuckDB |
| 7 | Memory Management | Simpan/update/hapus fakta cross-session |
| 8 | Upload GDrive | rclone copy/sync ke Google Drive |

## File Structure
```
herman-skill-playbook/
├── README.md                    # File ini
├── herman-skill-playbook.md     # Main playbook (copy ke ~/.hermes/)
└── scripts/
    └── backup.sh               # Contoh backup script untuk cron
```

## Tips
- Selalu backup sebelum modifikasi DB
- Gunakan `--fast-list` untuk upload GDrive cepat
- Simpan preferensi user ke memory agar tidak diulang
- Proses 1 hari penuh sebelum lanjut (hindari hang)

---
*Created by Herman | Hermes Agent by Nous Research*
