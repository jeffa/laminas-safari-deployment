# Developer Runtime Preflight

Use this checklist before starting the Laminas application in a new Docker
Desktop environment.

The Docker image contains application code and runtime software. It does not
contain database passwords, SMTP passwords, AWS credentials, or other
environment-specific secrets. Those values belong in the Developer project's
local `.env` file and must never be committed.

## Values needed for the current Developer environment

| Value | Required now? | Where it comes from |
| --- | --- | --- |
| `APP_IMAGE` | Yes | The approved ECR image tag supplied with the release record |
| `DB_NAME` | Yes | Local Developer project settings; normally `horsesns_safari` |
| `DB_USER` | Yes | Local MariaDB application user |
| `DB_PASSWORD` | Yes | Local MariaDB application-user password; must match the existing local volume |
| `DB_ROOT_PASSWORD` | Fresh database only | A new local administrator password; it is not the DEV password |
| `EMAIL_ADDRESS` | Yes for email | The application sender mailbox, currently `no-reply@horses-n-stuff.com` |
| `EMAIL_PASSWORD` | Yes for email | Password for the sender mailbox; obtain or reset it in cPanel |
| `EMAIL_SERVER_NAME` | Yes for email | cPanel mail settings |
| `EMAIL_SERVER_HOST` | Yes for email | cPanel mail settings |
| `EMAIL_SERVER_PORT` | Yes for email | cPanel mail settings; currently `465` |
| `EMAIL_SERVER_ENCRYPTION` | Yes for email | cPanel mail settings; currently `ssl` |

For the password-reset workflow, the important mailbox is the account named by
`EMAIL_ADDRESS`. If its password is unknown, cPanel normally cannot reveal the
old password; reset the mailbox password and place the new value only in the
local `.env`.

The current application code uses `EMAIL_ADDRESS` and `EMAIL_PASSWORD` to
configure PHPMailer. If either is empty, SMTP setup is skipped and PHP may try
to use the local `sendmail` program instead.

## Values that are not normally retained

- The AWS SSO password and MFA code are entered through the browser and are
  not stored in the project.
- The ECR login token is generated when needed by `aws ecr get-login-password`.
- `DB_ROOT_PASSWORD` can be newly generated for a fresh local database.
- `APP_IMAGE` changes for each approved image and should be copied from the
  release record.

## Optional or environment-specific values

These are only needed when testing the corresponding feature:

- CAPTCHA keys: local CAPTCHA is not currently authorized; leave them blank
  unless a local policy is established.
- Mercury settings: payment behavior follows the existing `DEMO_MODE` policy
  and the database-backed application configuration.
- `SECURE_BASE_URL`: use a local-safe value for local testing; do not point
  local payment callbacks at shared DEV accidentally.
- Corporate email settings: supply them only when testing corporate email.

## Safe setup sequence

1. Copy or prepare the Developer project's local `.env`.
2. Fill in `APP_IMAGE` from the approved release record.
3. Preserve the existing local database values if the database volume already
   contains the development data.
4. Fill in the SMTP values before testing email.
5. Never paste passwords into GitHub, the source repository, Dockerfiles, or
   this documentation.
6. Start or recreate only the application container after changing runtime
   values:

   ```bash
   docker compose up -d --force-recreate app
   ```

7. Verify non-secret SMTP settings without displaying the password:

   ```bash
   docker compose exec app sh -c '
   printf "SMTP host: "; printenv EMAIL_SERVER_HOST
   printf "SMTP port: "; printenv EMAIL_SERVER_PORT
   printf "SMTP encryption: "; printenv EMAIL_SERVER_ENCRYPTION
   '
   ```

8. Run the password-reset smoke test.

Do not use `docker compose down -v` during normal troubleshooting. It removes
the local database volume and creates a second, unnecessary recovery task.
