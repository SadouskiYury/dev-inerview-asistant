# Interview Prep

A local Rails trainer for backend interviews. Study Ruby and Rails, diagnose incidents, review proposed fixes, and practice behavioral answers in English.

## Run locally

Use Ruby 3.4.7 and the SQLite CLI with JSON support.

```sh
bundle install
bin/rails tailwindcss:build
bin/rails server -b 127.0.0.1 -p 3000
```

Open [Sign in](http://127.0.0.1:3000/login) to create the first administrator. This account owns any pre-existing local study data. Complete setup before sharing access. Use [Behavioral](http://127.0.0.1:3000/behavioral) to view your own questions and expand **My answers**.

This project is intended for local use. Private imports, recordings and account records are stored in the ignored storage directory. Do not publish that directory.

[Setup and tests](docs/APP.md) · [Course](docs/README.md) · [Changelog](CHANGELOG.md)
