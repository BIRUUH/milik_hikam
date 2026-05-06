# MySQL Dump Commands

Contoh command backup schema + data:

```bash
mysqldump -h 127.0.0.1 -P 3306 -u root -p --single-transaction --routines --triggers nozatasleep_v2 > nozatasleep_v2_full_backup.sql
```

Hanya schema (tanpa data):

```bash
mysqldump -h 127.0.0.1 -P 3306 -u root -p --no-data nozatasleep_v2 > nozatasleep_v2_schema_only.sql
```

Hanya data:

```bash
mysqldump -h 127.0.0.1 -P 3306 -u root -p --no-create-info nozatasleep_v2 > nozatasleep_v2_data_only.sql
```

Restore:

```bash
mysql -h 127.0.0.1 -P 3306 -u root -p nozatasleep_v2 < nozatasleep_v2_full_backup.sql
```
