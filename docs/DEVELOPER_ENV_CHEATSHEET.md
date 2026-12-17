# Developer Environment Cheatsheet

Private working reference for starting a fresh local Laminas environment.

Copy the values below into a private `.env` file. Do not commit the completed
file or send its contents through chat.

## Minimum `.env` values

```dotenv
APP_IMAGE=<approved ECR image tag>

DB_NAME=horsesns_safari
DB_USER=horsesns_safari
DB_PASSWORD=<new local database password>
DB_ROOT_PASSWORD=<new local MariaDB administrator password>

EMAIL_ADDRESS=<sender mailbox>
EMAIL_PASSWORD=<sender mailbox password>
EMAIL_SERVER_HOST=mail.horses-n-stuff.com
EMAIL_SERVER_PORT=465
EMAIL_SERVER_ENCRYPTION=ssl
```

These values can normally remain as follows:

```dotenv
DB_HOST=db
APP_BASE_PATH=/
EMAIL_NAME=Safari Run
EMAIL_SERVER_NAME=mail.horses-n-stuff.com
```

## Important reminders

- `DB_PASSWORD` is the local application database password.
- `DB_ROOT_PASSWORD` is the local MariaDB administrator password used when
  creating a fresh database volume.
- `EMAIL_PASSWORD` is the password for the sender mailbox, obtained or reset
  in cPanel. It is not the database password.
- `APP_IMAGE` changes when a new ECR release is selected.
- AWS authentication is required separately to pull the private ECR image; it
  is not stored in `.env`.
- CAPTCHA and Mercury values are only needed when testing those features.
- Never run `docker compose down -v` unless the local database volume may be
  deleted or has already been backed up.

## Private checklist

- [ ] Copy `.env.example` to `.env`.
- [ ] Enter the approved `APP_IMAGE`.
- [ ] Choose and record the two local database passwords.
- [ ] Enter the SMTP mailbox address and password.
- [ ] Authenticate to AWS and pull the private ECR image.
- [ ] Restore the approved development database dump.
- [ ] Test login and password-reset email.

