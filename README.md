# Fieldwise — collateral intelligence v0.3

An interactive client demonstration and a separate, connected local workspace for property reviews. **The authenticated workflow is implemented; production deployment and trained AI predictions remain unfinished.** Fieldwise is a provisional product name.

Public synthetic demo: https://fieldwise-client-preview-h7q2.sibaaturrehman.chatgpt.site

Private workspace features now include engineer assignment and pickup, vendor query tracking, monthly activity exports, dated local map sources, versioned scorecards and named in-app delivery. [Current implementation and release requirements](docs/IMPLEMENTATION-STATUS.md) · [Verification](docs/QA.md)

## Show the app

Open this `property-intelligence` folder in VS Code. Use one launcher at a time because both frontend modes use port 5173.

| Mode | Launcher | What opens |
| --- | --- | --- |
| Client demonstration | `./start.command` | Synthetic cases, village/team/vendor screens, local imports/backups and scroll animations |
| Connected workspace | `./start-fullstack.command` | Sign-in, server-persisted cases, private evidence, report checks and independent review |

Open **http://127.0.0.1:5173/** and keep the launcher terminal open. Control+C stops its servers. Finder can also open these `.command` files. These are local addresses, not links a remote client can use.

The connected workspace needs its backend dependencies once:

```sh
cd backend
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
cd ..
./setup-account.command
./start-fullstack.command
```

Account setup requests a private password; there are no default credentials. Create separate engineer and reviewer accounts with the same organization/branch names. A creator cannot approve their own case. The launcher runs local migrations and binds Django to 127.0.0.1:8000; Vite proxies `/api` to it. It does not seed fictional records into the authenticated workspace.

Frontend dependencies are already installed in this working copy. On another computer, install Node.js 24 and pnpm 11.25.0, then `pnpm install --frozen-lockfile`. Launchers can use the existing bundled Codex Node runtime on this Mac. `fieldwise.code-workspace` opens the VS Code workspace.

## Implemented workflows

**Connected workspace:** cookie-based sign-in/sign-out, organization/branch/role access, case creation and search, evidence and comparable editing, private PDF/JPEG/PNG uploads/downloads, stale-version rejection, approval/reopen/change requests, persisted audit events and approval snapshots. Engineers must submit changed verified evidence for re-review. Approval requires original report/photo attachments and the provisional evidence/comparable gates. A report export is available through the review interface.

**Document checks:** saved PDFs can run the supported text-template parser from the evidence screen. It extracts structured fields, checks arithmetic and returns review suggestions with source pages, parser version and checksum. Execution is bounded; unsupported or failed inputs have explicit states. Cached results never automatically verify evidence, modify a valuation or approve a case. There is no OCR or trained model behind these checks.

**Synthetic demo:** responsive overview, due-date review queue, case import/filter/sort, illustrative village profiles, engineer/vendor counts, reports, readiness checklist, historical CSV validation, and inspect/merge/replace case backups. Scroll effects respect reduced motion. CSV validation separates appraisal, transaction and asking-price labels; files stay in browser memory and do not train a model. Demo case changes use browser storage; evidence previews are temporary.

## Boundaries and data separation

The demo starts with fictional properties, people, valuations and village statistics. Maps are SVG illustrations. Its evidence percentage measures completion, not property quality or confidence. Engineer/vendor counts are not approved productivity or bias scores.

Current valuations use selected comparable rates, area and a reviewer adjustment. The displayed range is not a calibrated prediction interval. The minimum three comparables and ±15% adjustment are demonstration policy awaiting client approval. No independent AVM, image-defect model, NRV/recovery predictor, live geographic feed, VMS integration or scheduled scorecard distribution is active.

The local backend uses SQLite and private filesystem storage. PostgreSQL configuration exists but has not been deployed or certified. Production still needs hosting, account lifecycle, private object storage, malware scanning, backup/restore drills, operational monitoring, client-approved policy, model evaluation and acceptance. See [client handoff](docs/CLIENT-HANDOFF.md) for owners, dependencies and conditional estimates.

**Never include real reports/photos, database files, secrets, private uploads or client training data in the public demo package.** The shareable preview contains synthetic frontend assets only. Use client-approved private storage and access controls for actual records. A source-code build or local launcher does not constitute a public deployment.

## Project layout

```text
src/App.tsx                 browser-only synthetic demonstration
src/ServerApp.tsx           authenticated workspace and session lifecycle
src/api.ts                 validated API client, versions and CSRF handling
src/Review.tsx              evidence, comparable and review interface
src/ReportAnalysis.tsx      saved PDF checks and human-review results
src/Pages.tsx               demo cases, villages, scorecards and readiness
src/DataIntake.tsx          local historical-data validation
src/WorkspaceBackup.tsx     local backup inspection and restoration
backend/core/views.py       authoritative case/document/review API
backend/core/domain.py      server validation and provisional review rules
backend/core/analysis.py    bounded deterministic PDF parser process
backend/core/analysis_views.py authenticated cached analysis API
ai/                        reference-format parser and its tests
```

## Checks and next release gate

```sh
pnpm test
pnpm build
backend/.venv/bin/python backend/manage.py test core
backend/.venv/bin/python backend/manage.py check
```

Run Django tests from `backend/` if module discovery in your environment requires it. Frontend builds perform strict TypeScript checks. The frontend uses React/TypeScript/Vite/Motion; the backend uses Django 5.2 and pypdf. See [verification record](docs/QA.md) and [implemented API contract](docs/API-CONTRACT.md).

The next dependency is a representative de-identified client dataset plus its dictionary and reviewer labels, followed by full historical data. Agree evaluation targets before model promises. [Client data requirements](docs/CLIENT-DATA.md) and [current handoff](docs/CLIENT-HANDOFF.md) distinguish training needs, acceptance gates, stack and remaining work.
