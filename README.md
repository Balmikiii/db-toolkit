# DB Toolkit

DB Toolkit is a simple Bash toolkit for MySQL and MariaDB on Linux.

It helps you create databases, make backups, and restore them from one simple terminal menu. The goal is to save time and make common database tasks easier.

---

## Features

- Create a new database
- Backup MySQL and MariaDB databases
- Restore databases from `.sql` and `.sql.gz` files
- List available databases
- Compress backup files
- Show backup progress
- Simple terminal menu
- Works with MySQL and MariaDB

---

## Why This Project?

Managing databases from the terminal often means typing the same commands again and again.

This project was built to keep common database tasks in one place. Instead of remembering different commands, you can choose an option from the menu and complete the task quickly.

---

## Requirements

- Linux
- Bash
- MySQL or MariaDB
- mysqldump
- gzip
- pv

If a required package is missing, the toolkit will ask to install it.

---

## Installation

Clone the repository:

```bash
git clone https://github.com/balmikiii/db-toolkit.git
```

Open the project folder:

```bash
cd db-toolkit
```

Give execute permission:

```bash
chmod +x start.sh
```

Run the toolkit:

```bash
./start.sh
```

---

## Main Menu

```text
1. Backup Database
2. Restore Database
3. Exit
```

---

## Backup

- Select a database.
- Choose where to save the backup.
- Save as `.sql` or compressed `.sql.gz`.
- View backup progress while the file is being created.

---

## Restore

- Restore from `.sql` or `.sql.gz` files.
- Choose an existing database or create a new one.
- Restore your backup with a few simple steps.

---

## Project Structure

```text
db-toolkit/
│
├── start.sh
├── README.md
│
└── lib/
    ├── auth.sh
    ├── backup.sh
    ├── restore.sh
    ├── dependency.sh
    ├── create_db.sh
    ├── colors.sh
    └── utils.sh
```

---

## Contributing

If you find a bug or have an idea to improve the project, feel free to open an issue or submit a pull request.

---

## License

This project is licensed under the MIT License.