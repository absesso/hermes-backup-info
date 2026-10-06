# Vealo Hermes Backup — public information

This repository contains only the public description and privacy notice for a private Google Drive backup integration. It is independent of the vealo.pl website and its repository.

## Files

- `index.html`: application description, purpose and requested OAuth scope.
- `privacy.html`: Google API data use, Limited Use, sharing, protection, retention, deletion and contact.
- `style.css`: local stylesheet; no third-party assets, JavaScript or analytics.
- `.nojekyll`: publishes the static files without Jekyll processing.

The application name matches the Google OAuth consent screen: **Vealo Hermes Backup**. The workflow uses only `https://www.googleapis.com/auth/drive.file` and is intended for the operator's own encrypted backups. It is not a public sign-in or backup service.

## Publication

On GitHub Pages, publish the `main` branch from `/` (root). The actual Pages URL must be verified after publication before entering it in Google Auth Platform. The privacy notice is at `privacy.html` relative to the home page.

No archives, OAuth credentials, client JSON, keys, tokens, sessions, server addresses or Hermes source code belong in this repository. Do not copy files from a private profile here.

Publishing the information pages does not mean the Google Drive integration is authorized, running, or independently verified by Google. Do not claim completion of the backup without its own upload, download and recovery tests.
