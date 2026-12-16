# Private Source Repository TODO Checklist

This checklist prepares the latest Laminas application source from the shared
DEV server for a private GitHub repository and an initial Git-based deployment
to DEV and Production.

The immediate goal is source control and repeatable Git deployment. Building
Docker images, publishing to ECR, creating QA profiles, and replacing the
existing deployment process are future work and are intentionally outside this
checklist.

## Current first gate

For the initial repository creation, the only required objective is safe source
handling: real secrets and sensitive runtime data must remain outside Git. The
later deployment and runtime checks remain in this document for follow-up work,
but they are not blockers for creating the private repository.

## Agreed scope

- [ ] Use the latest approved application source from DEV.
- [ ] Create a private GitHub repository for the application source.
- [ ] Keep the deployment project separate from the application source.
- [ ] Plan deployment by selecting and recording a Git commit.
- [ ] Preserve the existing DEV and Production environment boundary.
- [ ] Keep real configuration and secrets on the servers, outside Git.

## 1. Freeze and obtain the source

- [ ] Agree on a short source freeze window with the team.
- [ ] Confirm that the latest DEV source has been copied or archived.
- [ ] Record when the source was obtained and who approved it.
- [ ] Preserve the current DEV source separately until the first repository
      version has been verified.
- [ ] Confirm whether any files are generated, temporary, or maintained only
      by the hosting provider.

## 2. Inspect before committing

- [ ] Search the source for passwords, API keys, private keys, tokens, and
      environment-specific credentials.
- [ ] Exclude the real `config/autoload/local.php` and `defines.local.php` from
      Git if they contain database, SMTP, CAPTCHA, Mercury, or other secrets.
- [ ] Remove or exclude database dumps, generated documents, logs, caches,
      archives, uploaded files, and local IDE files.
- [ ] Check for customer or production data embedded in fixtures, exports,
      test files, or example files.
- [ ] Review payment response samples and diagnostic files for sensitive data.
- [ ] Obtain a second-person review of the proposed initial repository
      contents before the first push.

## 3. Preserve safe configuration templates

- [ ] Create a safe configuration example containing variable names and
      placeholders, but no real values.
- [ ] Document which values must be supplied separately for DEV and Production:
      database connection, SMTP, CAPTCHA, Mercury configuration, base URLs,
      and document paths.
- [ ] Document that DEV and Production use their own existing
      `local.php`/`defines.local.php` values outside Git.
- [ ] Confirm that CAPTCHA keys remain server-side and are not intended for
      local development.
- [ ] Document that payment behavior continues to be controlled by the
      existing `DEMO_MODE` configuration.
- [ ] Document the DEV and Production payment return URLs without committing
      credentials or private configuration.

## 4. Later: Resolve the Composer PSR-4 findings

Composer previously reported warnings during optimized autoload generation for
legacy files such as:

- PHPMailer classes stored below the application namespace tree;
- filenames containing spaces; and
- incorrectly named files or classes such as `InventooryItem1.php`.

These warnings caused Composer to skip the affected files. This deployment
project did not author a dedicated cleanup of those legacy files. Therefore:

- [ ] Run Composer autoload generation against the latest DEV source.
- [ ] Record the exact warnings, if any.
- [ ] Determine whether each warning concerns active application code or an
      unused legacy/tutorial/backup file.
- [ ] Preserve any cleanup already present in the latest DEV source.
- [ ] If an active class still produces a warning, correct its filename,
      namespace, class name, or autoload configuration before committing.
- [ ] If an unused legacy file produces a warning, remove it from the source
      repository or exclude it from the relevant autoload scope.
- [ ] Repeat Composer autoload generation and record a clean result or an
      explicitly accepted list of harmless warnings.

The goal is not to redesign the application. The goal is to ensure that the
source repository does not silently omit active classes during dependency
installation.

## 5. Create the private GitHub repository

- [ ] Create the repository under the business GitHub account or organization.
- [ ] Set repository visibility to **Private**.
- [ ] Add the business description and ownership information.
- [ ] Add approved collaborators or teams with the minimum required access.
- [ ] Enable branch protection for the default branch.
- [ ] Require pull requests and review before merging, where practical.
- [ ] Enable secret scanning and push protection if available under the GitHub
      plan.
- [ ] Do not upload `.env` files, server configuration, database dumps, or
      credentials while creating the repository.

## 6. Prepare the initial repository contents

- [ ] Add a source-focused `.gitignore`.
- [ ] Add a `README.md` describing the application and the DEV/Production
      configuration boundary.
- [ ] Add safe configuration examples.
- [ ] Add the approved application source from DEV.
- [ ] Do not add the deployment project's Dockerfile, Compose files, Terraform,
      AWS policies, or ECR workflow unless separately approved.
- [ ] Review `git status` and the complete file list before committing.
- [ ] Commit with a message identifying the source snapshot and DEV date.
- [ ] Have the initial commit reviewed before pushing it.

## 7. Later: Test Git-based DEV deployment

- [ ] Back up the current DEV source and configuration before changing it.
- [ ] Record the current DEV version or file state for rollback.
- [ ] Clone or fetch the private repository on the DEV server using an
      approved authentication method.
- [ ] Check out the reviewed commit explicitly.
- [ ] Restore the DEV-only configuration outside the repository.
- [ ] Install or verify dependencies using the documented DEV procedure.
- [ ] Clear application caches as required.
- [ ] Verify Apache rewrite rules and writable directories.
- [ ] Test the home page, login, password reset, email delivery, and a waiver
      workflow when test events are available.
- [ ] Confirm the SOAP endpoints used by the franchise integration programs
      still respond as expected.
- [ ] Record the deployed commit and test results.

## 8. Later: Define the first Production Git deployment

- [ ] Identify the Production maintenance window and approval authority.
- [ ] Confirm the Production server has a safe rollback copy.
- [ ] Confirm Production configuration remains outside Git.
- [ ] Confirm database backups and rollback procedures are current.
- [ ] Check out the exact commit that passed DEV testing.
- [ ] Do not deploy uncommitted files or a newer untested branch.
- [ ] Clear only the caches that require clearing.
- [ ] Run the agreed Production smoke test.
- [ ] Record the deployed commit, deployment time, operator, and result.

## 9. Initial repository acceptance criteria

The initial private repository task is complete when:

- [ ] The latest approved DEV source is in a private GitHub repository.
- [ ] No secrets, credentials, database dumps, or unapproved customer data are
      present.
- [ ] DEV and Production configuration remain outside Git.
- [ ] The initial repository commit has been reviewed.

The following are later deployment-readiness criteria, not blockers for the
initial private repository:

- [ ] DEV has been deployed successfully from a selected Git commit.
- [ ] The DEV commit and test results are recorded.
- [ ] Production can be deployed from that same reviewed commit.
- [ ] A rollback commit or known-good source copy is available.

## Deferred work

The following are intentionally not blockers for creating the private source
repository:

- [ ] Docker image construction and ECR publication.
- [ ] Automated GitHub Actions deployment.
- [ ] Additional QA or Integration environment profiles.
- [ ] A local CAPTCHA implementation or local CAPTCHA keys.
- [ ] A Mercury mock adapter.
- [ ] Formal approval or distribution of a development database dump.
- [ ] Replacing the existing DEV/Production hosting arrangement.

Those items can be planned after source control and the basic Git deployment
process are working.
