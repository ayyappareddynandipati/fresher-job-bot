# Fresher Job Bot

A Telegram bot that finds new fresher software jobs in India and sends me the ones that fit my profile. It runs by itself on GitHub Actions about every 15 minutes, so it needs no server.

## How it works

```
GitHub Actions (about every 15 minutes)
  → collect jobs from job APIs and company career pages
  → score each job against my skills, cities and experience
  → skip duplicates and closed jobs
  → send the new matches to Telegram
  → save the encrypted database and update the website
```

1. **Collect:** reads job APIs such as Adzuna, Jooble and JSearch, plus company career pages on Greenhouse, Lever, Ashby, SmartRecruiters and Workday.
2. **Score:** adds points for matching roles, skills and cities, and removes points for senior roles.
3. **Check:** skips jobs already in the database, and jobs whose page says they are closed.
4. **Send:** each job arrives in Telegram with Apply, Save and Hide buttons.

## Tech stack

Node.js 22, SQLite (built into Node.js), Telegram Bot API, GitHub Actions, GitHub Pages, and an Android app in Kotlin

## What's in this repo

This public repo only **runs** the bot. The source code and its tests are in a private repo, because they include personal job-search data.

| Path | What it is |
|---|---|
| `.github/workflows/job-bot.yml` | The scheduled run |
| `.github/workflows/build-web.yml` | Builds the website |
| `.github/workflows/build-apk.yml` | Builds the Android app |
| `.github/scripts/database.sh` | Saves and restores the encrypted database |
| `docs/` | The website, encrypted |

The encrypted database is kept in the `jobs-data` release, not in git, so the repo stays small.

## Security

- API keys and tokens are stored as GitHub Actions secrets, never in the code.
- The database and website data are encrypted with AES-256-GCM. The key is made from a password with PBKDF2 (200,000 rounds).
- The [website](https://ayyappareddynandipati.github.io/fresher-job-bot/) needs a password, because it shows my own job search.

## Contact

I'm happy to show the code and a live demo in an interview: [LinkedIn](https://www.linkedin.com/in/ayyappareddynandipati)
