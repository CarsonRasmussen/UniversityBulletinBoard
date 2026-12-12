# University Bulletin Board

A campus bulletin board for university students to share events, clubs, announcements, and discussions.

**Author:** Carson Rasmussen  
**Course:** CS 408 — Full Stack Web Development  
**Application address:** http://18.237.129.155/

Checkpoint 7 completes validation, dependency fixes, and documentation. It was
deployed to EC2 on December 4, 2026, including an explicit `ruby-vips` dependency
and an image-processing regression test. Public pages, services, and preserved
data were verified. Automatic startup after reboot was verified for Checkpoint 6
on November 20, 2026.

## Tech stack

Ruby on Rails, SQLite, ERB, Bootstrap, and AWS EC2 (Ubuntu), with nginx and systemd for hosting.

## Checkpoints

Each Git tag is a snapshot of the entire project at that checkpoint.

| Checkpoint | Features |
| --- | --- |
| [cp1](https://github.com/CarsonRasmussen/UniversityBulletinBoard/tree/cp1) | Rails setup, SQLite, Bootstrap, homepage, shared header, footer, and navigation. |
| [cp2](https://github.com/CarsonRasmussen/UniversityBulletinBoard/tree/cp2) | Database tables, student registration, university email verification, login/logout, basic EC2 deployment, and initial startup scripts. |
| [cp3](https://github.com/CarsonRasmussen/UniversityBulletinBoard/tree/cp3) | Create posts, optional JPEG/PNG/WebP uploads, public posts list and details, and recent homepage posts. |
| [cp4](https://github.com/CarsonRasmussen/UniversityBulletinBoard/tree/cp4) | Edit and delete your own posts, with controller permissions and optional image replacement/removal. |
| [cp5](https://github.com/CarsonRasmussen/UniversityBulletinBoard/tree/cp5) | Search, category filters, comments, likes, popular posts, and personal saved/liked lists. |
| `cp6` | Installation/configuration scripts, protected production settings, deployment backups, and verified EC2 startup after reboot. |
| `cp7` | Final automated validation, browser coverage, dependency security updates, CI fixes, and installation/configuration documentation. |

The current version includes Checkpoints 1–7. The homepage shows the four most-liked posts, with newer posts first when like counts tie.

## Run locally

### Ubuntu

Use Ubuntu 24.04 x86_64 with Git, internet access, and a user who can run
`sudo` for missing system packages. After cloning, the only startup command is
`./start.sh`. Run it as your normal user.

```bash
git clone https://github.com/CarsonRasmussen/UniversityBulletinBoard.git
cd UniversityBulletinBoard
./start.sh
```

Open **http://localhost:3000**. Press **Ctrl + C** to stop the server.

On the first run, the script checks Ubuntu packages and uses APT to install
missing build tools, libraries, SQLite, and libvips. Enter your sudo password if
prompted. It checks Ruby against `.ruby-version` (4.0.2). If needed, it downloads
the official source, checks the SHA-256 digest, and builds Ruby under
`~/.local/share/university-bulletin-board/` (or `$XDG_DATA_HOME` if set).
Compilation can take several minutes. The system Ruby stays in place.

The script installs Bundler 4.0.6 from the version recorded in `Gemfile.lock`
if needed, installs missing gems into `vendor/bundle` by default, prepares SQLite,
and starts Rails on the loopback interface. Later runs reuse installed packages,
Ruby, Bundler, and gems and apply pending migrations. If a step fails, fix the
reported problem and rerun `./start.sh`. The script does not change your shell
profile or configure production services.

### Windows Git Bash

Install Git for Windows and RubyInstaller **Ruby+Devkit 4.0.2 x64**. Enable Ruby
on `PATH` and complete the MSYS2/MinGW toolchain setup with `ridk install`.
In a RubyInstaller command prompt, install Bundler and the UCRT64 libvips package
if missing.

```powershell
gem install bundler -v 4.0.6
ridk exec pacman -S --needed mingw-w64-ucrt-x86_64-libvips
```

Open a new **Git Bash** terminal, clone the repository as above, and run
`./start.sh` from the project root. The script checks Ruby and Bundler, installs
missing application gems, prepares SQLite, and starts Rails. Windows system
dependencies are installed manually. The optional real email launcher uses PowerShell.

### Local options

No SMTP credentials are needed for local file delivery. Internet access is needed
for the Bootstrap stylesheet. Node.js is not required.

If port 3000 is occupied, run `PORT=3100 ./start.sh` in Bash. The server and
local verification links will both use port 3100.

To inspect a previous checkpoint, use `git checkout cp1` through `git checkout cp6`
with a clean working tree. Return with `git switch main`. Each tag contains its own
application and README. The instructions below describe the current working version.

## Student accounts

1. Open `/signup` and enter an `@boisestate.edu` or `@u.boisestate.edu` email address.
2. Choose a password of at least 12 characters and confirm it.
3. Open the verification link and click **Verify email**.
4. Sign in at `/login`. Use **Log out** to end the session.

Passwords are stored as bcrypt hashes. Unverified accounts cannot log in. Verification links expire after 24 hours and become invalid after verification. The login page includes a **Resend verification** form.

### Test verification locally without SMTP credentials

By default, development writes verification messages to `tmp/mails` instead of sending them. Open the generated message, copy its URL into your browser, and confirm verification.

This lets reviewers test the account flow without email credentials. It does not prove mailbox ownership; production is configured to use SMTP delivery.

### Optional real email delivery on Windows

Use a Gmail account you control. Enable 2-Step Verification and create an [app password](https://myaccount.google.com/apppasswords). See [Google's requirements](https://support.google.com/mail/answer/185833).

Stop the existing Rails server. In **PowerShell**, from the project directory, run:

```powershell
.\script\start-with-email.ps1 -MailFrom "youraddress@gmail.com"
```

Enter the app password in the private credential prompt. The launcher uses Gmail SMTP with STARTTLS and passes credentials through process environment variables rather than saving them in the repository.

Open **http://localhost:3100**. Verification links use the same port. To choose another port:

```powershell
.\script\start-with-email.ps1 -MailFrom "youraddress@gmail.com" -Port 3200
```

Register or request a new verification email. Existing files in `tmp/mails` are not sent automatically. Open local verification links on the computer running Rails.

## Automated tests

After the first successful startup, stop Rails with Ctrl+C. Install Python 3.12+
for deployment tests and Chrome for browser tests. Selenium downloads a matching
driver on first use. Run all three suites in Bash (Git Bash on Windows).

```bash
bash test.sh
```

From another directory, use `bash "/path/to/UniversityBulletinBoard/test.sh"`.
The script prepares the test database, then runs Rails tests, headless Chrome
tests, and Python deployment tests in order. It stops at the first failure and
prints **All tests passed!** only when all three succeed.

Optional style and security checks run separately. On Ubuntu, first select the
same Ruby and gems for direct Bundler commands in the current shell.

```bash
required_ruby=4.0.2
source script/ubuntu-ruby.sh
use_user_bundler
```

```bash
bundle exec rubocop
bundle exec brakeman --no-pager
bundle exec bundler-audit check --update
bundle exec ruby bin/importmap audit
```

Both Rails suites use `storage/test.sqlite3`. Tests default
to one worker to avoid concurrent SQLite writes. They use synthetic accounts and
test email delivery; they do not send real messages or access EC2. Browser tests
use headless Chrome and save failure screenshots in `tmp/screenshots`.

### Checkpoint 7 validation (December 3–4, 2026)

- All 49 Rails integration/controller tests passed: **778 assertions**, including
  actual image analysis and resizing with libvips.
- The headless Chrome student journey passed: **1 test / 21 assertions**, covering
  signup, signed email confirmation, login, image upload/display, likes, saves,
  comments, editing, search/filtering, canceling and confirming deletion, and logout.
- All **13 isolated deployment tests** passed.
- RuboCop passed; Brakeman reported no security warnings. Updated locked gems
  passed `bundler-audit`; the importmap audit reported no vulnerable packages.
- A source copy without existing databases, credentials, or uploads successfully
  ran `./start.sh` and served the empty posts page. An isolated production copy
  prepared its databases, compiled assets, served health and HTTPS page requests,
  enforced HTTPS redirects, and loaded the queue schema.
- The CI workflow now covers `main` pushes, uses portable Ruby/Bundler commands,
  and runs deployment tests in addition to Rails and browser tests. Its hosted
  GitHub Actions execution has not been verified for these unpushed changes.

Rails was updated to 8.1.4.1 and affected dependencies were refreshed within the
application's supported versions. Image processing moved to the patched 2.2 series;
see the [maintainer's advisory](https://github.com/janko/image_processing/security/advisories/GHSA-jm85-wxjw-3vv5).
Keep `Gemfile.lock` with the source so reviewers install the tested versions.

The automated suites ran locally. The December 4 EC2 deployment also verified
public page responses, running Rails/nginx/queue services, the deployed dependency
lockfile, and existing data against its backup. Real SMTP delivery and authenticated
live-site flows were not retested. No commit, push, or checkpoint tag is created
automatically by testing or deployment.

Tests cover student accounts, email delivery failures, post creation permissions, required fields, category validation, image uploads and retrieval, invalid images, escaped post content, and pagination. Checkpoint 4 adds direct-request authorization checks, successful and failed edits, image retention/replacement/removal, and deletion with dependent-record and upload cleanup. Tests do not send real emails.

Checkpoint 3 local validation: **27 tests, 456 assertions, 0 failures, 0 errors**.

Checkpoint 4 local validation: **38 tests, 588 assertions, 0 failures, 0 errors**.

Checkpoint 5 local validation: **48 tests, 774 assertions, 0 failures, 0 errors**.
New coverage includes combined search/filter pagination, literal wildcard searches,
like-based ranking, comment validation and escaping, verified-account enforcement,
author spoofing prevention, duplicate likes/saves, and private saved/liked lists.
Ruby style checks passed (51 files); Brakeman reported no security warnings.

Additional local checks used an isolated source copy without existing databases,
uploads, or credentials: `./start.sh` prepared the database and served `/posts`;
the full tests passed; upgrading populated Checkpoint 2 tables preserved the
account, post, and legacy image value. A saved upload survived extracting a
deployment package over the app and starting a new Rails process. Production
`db:prepare`, asset compilation, and boot passed with test-only environment
settings. These checks ran on Windows with Git Bash; they do not establish
successful deployment or email delivery on EC2.

## Campus posts (Checkpoint 3)

1. Browse `/posts` to see the newest posts, 12 per page. Open a title to read the full post.
2. Log in with a verified student account, then choose **Create Post**.
3. Enter a title (up to 150 characters), description (up to 10,000 characters), and category.
4. Optionally choose a JPG, PNG, or WebP image up to 5 MB, then click **Create post**.

Errors preserve your text; choose the image again after a failed submission.
Posts display the author's name rather than their email address. Only verified,
logged-in accounts can publish; visitors can browse. Images use Rails Active
Storage and remain in `storage/` across application restarts. Back up this folder
along with the database. The old text image column is preserved as `legacy_image`;
new uploads use Active Storage attachments.

Categories are **Events**, **Clubs**, **Announcements**, and **Discussions**.
The homepage retains its existing layout and showed the four newest database
posts in the Checkpoint 3 snapshot. Checkpoint 5 adds search, filters, comments,
likes, and saves, and ranks homepage posts by likes.

Run `bundle exec rails db:prepare` after updating to install the new tables.

## Manage your posts (Checkpoint 4)

1. Log in with the verified account that created the post and open its detail page.
2. Choose **Edit post** to update the title, description, or category. Leave the
   image field blank to keep the current image, select a replacement, or check
   **Remove current image**. A replacement takes priority if both are selected.
3. Choose **Save changes**. Validation errors keep entered text and leave the
   saved post and its original image intact. Reselect a replacement file after
   an invalid submission. **Cancel** returns to the post without saving.
4. Choose **Delete post** and confirm the browser prompt to permanently delete
   the post. Deletion also removes dependent comments, likes, and saves. Active
   Storage queues cleanup of the uploaded image through the configured job adapter.

   In production, run a Solid Queue worker for image analysis and cleanup.
   On the existing single-server EC2 setup, add `SOLID_QUEUE_IN_PUMA=true` to
   `/etc/bulletin-board.env`, then restart `bulletin-board`. The existing Puma
   configuration starts the worker when that setting is enabled.

Only the author sees these controls. The controller also blocks another user's
direct edit, update, or delete requests with a 403 response. Guests and accounts
whose email verification has been revoked must log in with a verified account.
Authors cannot be changed through submitted parameters. Browsing stays public.
Checkpoint 4 requires no additional database migrations.

To manually check permissions, create a post with one account, then sign in
with a second verified account and try opening `/posts/POST_ID/edit`. It should
be forbidden. Try editing with a missing required field to confirm the original
post is preserved, then save a valid change and delete a test post.

## Discover and interact (Checkpoint 5)

- Search titles and descriptions from the homepage or **Search** navigation link.
  Searches match a literal phrase (up to 200 characters); ordinary English text
  matches regardless of capitalization. `%` and `_` are treated as literal text.
- Choose **Events**, **Clubs**, **Announcements**, or **Discussions** to filter.
  Search and category can be combined; **All posts** clears the category while
  keeping the search. Clear the search field and submit to remove the search.
  Results are newest first, 12 per page, and filters persist across pages.
- The homepage shows four **Popular on campus** posts ranked by total likes.
  Ties use newest creation time, then post ID. Posts with no likes remain eligible.
- Open a post and log in with a verified student account to comment (1 to 2,000
  characters), like/unlike, or save/unsave it. Comments are publicly visible in
  creation order and display names rather than email addresses. Invalid comments
  show errors and preserve entered text. User content is rendered as text.
- **Saved** and **Liked** in the navigation show only your own collection, newest
  posts first, 12 per page. Open a post to remove its like or save. These actions
  never remove another account's like or save. Repeated requests do not add duplicates.
- Guests can browse/search and read comments; interacting and viewing personal
  lists requires verified login. Comment authors come from the session and post
  IDs from the route, not submitted identity fields.

This checkpoint uses existing tables and requires no new migrations or services.
Existing upload storage, email settings, and deployment scripts remain applicable.

Run all suites with `bash test.sh`. To run only the Checkpoint 5 tests, use

```bash
bundle exec rails test test/integration/post_discovery_test.rb test/integration/post_interactions_test.rb
```

For a manual check, run `./start.sh` in Bash, create posts in two categories,
search by a word in a description, and combine the search with a category. Log in,
comment and like/save a post, then check **Saved**, **Liked**, and the homepage.
Use a second account to confirm its personal lists are separate. Unlike/unsave
and confirm the first account's other records remain intact. Log out and verify
browsing still works while interaction controls request login.

For EC2, follow the existing update instructions below, then perform these same
checks on the live site. The Checkpoint 6 deployment includes these features;
live email delivery still needs a manual check. Checkpoint tagging remains separate.

## EC2 deployment

The scripts target Ubuntu with an `ubuntu` user and install the app at `/var/www/university-bulletin-board`.
For an existing server, use the update steps below. Setup and configuration preserve
an existing nginx site and environment file; initial setup only installs nginx's
provided HTTP site when no app site exists. The scripts target x86_64 Ubuntu EC2.

### Checkpoint 6 scripts and validation

- `setup-ec2.sh` installs dependencies, Ruby 4.0.2, and Bundler 4.0.6. The Ruby
  archive is checked against the [official release checksum](https://www.ruby-lang.org/en/news/2026/03/16/ruby-4-0-2-released/).
- `configure-ec2.sh` installs the application and preparation services, enables
  Rails/nginx at boot, and preserves existing nginx/HTTPS and email settings.
- `prepare.sh` validates production settings, installs locked gems, prepares
  all production databases, and compiles assets. It runs as `ubuntu` through
  `bulletin-board-prepare.service`, with systemd loading the same root-owned
  environment file as the running application. Do not source that file as shell code.
- The application service validates settings before boot and enables the Puma
  Solid Queue worker for image analysis and cleanup. It restarts after a failure.
- `deploy.sh` tests locally, packages code, and serializes server updates. It
  stops Rails before backing up the application and storage, then extracts code,
  updates service definitions, prepares the application, starts Rails, and checks
  local/public health. Existing nginx/HTTPS settings are not replaced.
- `verify-ec2.sh` checks that Rails and nginx are enabled at boot, nginx is active,
  and Rails responds at `/up`. With a previous boot ID argument, it also requires
  the boot ID to have changed. It does not reboot the server itself.

Local validation: **48 Rails tests / 774 assertions passed**, **13 deployment tests
passed**, and Ruby style checks passed (52 files). An isolated production copy
successfully prepared databases, compiled assets, booted Rails, served `/up`
without an HTTPS redirect, redirected normal HTTP pages to HTTPS, served `/posts`
over HTTPS, and loaded the queue schema. Synthetic settings were used; no email
was sent. These Windows checks do not exercise Ubuntu installation, actual systemd
services, or the running Solid Queue worker.

Run the isolated deployment tests with Python 3.12+, Ruby, and Bash (Git Bash on Windows):

```bash
python -m unittest discover -s test -p deployment_test.py -v
```

The tests mock privileged/server commands; they never connect to EC2. They cover
configuration validation without secret output, backup/preparation failures,
deployment ordering and locking, packaging/storage preservation, preserving nginx
and environment settings, and the reboot-ID check.

EC2 deployment and reboot verification succeeded on November 20, 2026:

- A stopped-application backup was retained at
  `/var/backups/bulletin-board/app-20261120-223817-105896.tar.gz`.
- Production database preparation and asset compilation completed. A Ruby version
  check initially rejected the `ruby-` prefix in `.ruby-version`; it was corrected,
  regression-tested, and uploaded before preparation resumed successfully.
- After one reboot, the boot ID changed and Rails, nginx, and the Solid Queue
  supervisor/worker started automatically without a manual service start.
- Public health, homepage, posts, search, login, signup, and the existing post detail
  page responded successfully. Eight public assets were unchanged after reboot.
  No uploaded image was present on the public post, so live image retrieval was not tested.
- Existing account, post, comment, like, and save data matched the backup, excluding
  update timestamps that can be touched by image analysis. Stored file bytes matched.

A fresh Ubuntu installation was not performed. Real email delivery, new uploads, and authenticated
create/edit/delete/comment/like/save browser flows were not retested during this
deployment; their automated Rails tests passed. Deployment and Git publishing are separate steps.

### First-time server setup

1. Allow SSH from your IP and web traffic on the required HTTP/HTTPS ports.
2. From the local project directory in Bash, upload a package that excludes local
   databases, uploads, and secrets. Replace the key path and hostname:

   ```bash
   bash deploy/package.sh /tmp/bulletin-board-setup.tar.gz
   scp -i /path/to/key.pem /tmp/bulletin-board-setup.tar.gz ubuntu@YOUR_EC2_HOST:bulletin-board-setup.tar.gz
   ssh -i /path/to/key.pem ubuntu@YOUR_EC2_HOST
   ```

   In that SSH session, extract the setup source and install server prerequisites:

   ```bash
   mkdir -p ~/bulletin-board-setup
   tar -xzf ~/bulletin-board-setup.tar.gz -C ~/bulletin-board-setup
   cd ~/bulletin-board-setup
   sudo bash deploy/setup-ec2.sh
   ```

   This installs Ruby, Bundler, system dependencies, nginx, and the systemd service, and enables startup at boot.

3. Edit the server environment file:

   ```bash
   sudoedit /etc/bulletin-board.env
   ```

   Preserve the generated `SECRET_KEY_BASE` and add the settings from `deploy/bulletin-board.env.example`. Set `APP_HOST` to the public hostname or IP without a scheme or path. Configure the sender and SMTP credentials. Local email settings do not transfer automatically to EC2.

4. Configure a valid TLS certificate and nginx HTTPS support before setting `APP_PROTOCOL=https`. The included nginx configuration serves HTTP only. The current class demo uses HTTP: use a unique test password, and enable HTTPS before collecting real account credentials.

5. Exit SSH and run the deployment command from the local project directory:

   ```bash
   bash deploy/deploy.sh -h YOUR_EC2_HOST -i /path/to/key.pem
   ```

   Setup enables the services but does not start an unconfigured Rails app.
   Deployment installs the application into `/var/www/university-bulletin-board`,
   prepares it, and starts it. Keep the SSH key outside the repository.

### Update an existing EC2 installation for Checkpoints 3–6

1. Connect to the server:

   ```bash
   ssh -i /path/to/key.pem ubuntu@YOUR_EC2_HOST
   ```

2. The deployment script now creates a stopped-application backup automatically
   in `/var/backups/bulletin-board/app-TIMESTAMP-PID.tar.gz`. It contains code,
   databases, and uploaded images; gems, logs, and temporary files are excluded.
   Keep sufficient free disk space and retain backups until the update is verified.
   For an additional manual storage backup:

   ```bash
   sudo install -d -m 700 /var/backups/bulletin-board
   sudo systemctl stop bulletin-board
   sudo tar -czf "/var/backups/bulletin-board/storage-$(date +%Y%m%d-%H%M%S).tar.gz" \
     -C /var/www/university-bulletin-board storage
   sudo systemctl start bulletin-board
   ```

   If the backup fails, fix it before deploying. Keep the existing
   `/etc/bulletin-board.env` and `SECRET_KEY_BASE`.

   Use `sudoedit /etc/bulletin-board.env` to check the example's required settings.
   `APP_HOST` must match the public hostname/IP, `APP_PROTOCOL` must match the site's
   HTTP/HTTPS configuration, and `SOLID_QUEUE_IN_PUMA=true` enables background jobs.
   The service defaults the worker setting to true if it is absent. Keep settings
   as `KEY=value` lines (systemd syntax), without `export` or shell substitutions.

3. On EC2, run `sudoedit /etc/nginx/sites-available/bulletin-board` and add
   `client_max_body_size 6m;` inside the app's existing server block (including
   its HTTPS server block, if configured). Preserve its other settings:

   ```bash
   sudo nginx -t
   sudo systemctl reload nginx
   ```

4. From the local project directory in Bash, deploy the reviewed working version:

   ```bash
   git status --short
   bash deploy/deploy.sh -h YOUR_EC2_HOST -i /path/to/key.pem
   ```

   The script uploads the working directory. Review `git status --short` first;
   a checkpoint tag is not created by deployment. It prepares the test database,
   runs tests, uploads code, backs up the stopped app, installs service definitions
   and gems, applies migrations, compiles assets, restarts Rails, and checks `/up`.
   No pushes or checkpoint tags are created. Expect downtime during preparation.

   A successful health check does not confirm email delivery. Test signup,
   verification, login, and logout on the live site after deployment.

5. Browse `/posts` as a visitor, then log in with a verified student account.
   Create one post without an image and one with an image. Confirm the author,
   category, creation date, text, image, and homepage links. Restart the service
   and verify that the uploaded image is still visible. Check it again after
   the next deployment.

   For Checkpoint 4, edit a post as its author and confirm a second account
   cannot edit it. Delete a test post and confirm it disappears from the list,
   homepage, and detail URL. These live checks have not been performed here.

The archive is built by `deploy/package.sh`. It excludes local `storage/`,
databases, logs, temporary files, environment files, AWS configuration, and keys.
Extraction updates the existing app directory without deleting server storage.
The production disk service uses that same `storage/` directory, so both uploads
and SQLite databases survive normal restarts and these in-place deployments.
This does not protect against replacing the EC2 disk or deleting storage; keep
backups. Local changes do not update EC2 automatically.

To inspect a package without deploying:

```bash
bash deploy/package.sh /tmp/bulletin-board-review.tar.gz
tar -tzf /tmp/bulletin-board-review.tar.gz
```

### Server checks

Run on EC2:

```bash
sudo systemctl status bulletin-board --no-pager
sudo journalctl -u bulletin-board -n 50 --no-pager
```

After changing the environment file, restart Rails:

```bash
sudo systemctl restart bulletin-board
```

To verify a reboot, first save the current boot ID in your notes:

```bash
cat /proc/sys/kernel/random/boot_id
sudo reboot
```

SSH disconnecting is expected. Wait for the instance to return, reconnect, then run:

```bash
cd /var/www/university-bulletin-board
bash deploy/verify-ec2.sh PREVIOUS_BOOT_ID
curl --fail http://127.0.0.1:3000/up
```

Replace `PREVIOUS_BOOT_ID` with the saved value. Do not manually start Rails before
this check: the goal is to prove systemd started it at boot. Check the public site
from your own computer as well. Verify signup/email links, login, post images,
editing, comments, likes, and saved posts, and confirm a previously uploaded image
survived. Confirm image cleanup jobs finish after deleting a disposable image post.

If you stop/start the EC2 instance instead of rebooting it, its public address may
change unless an Elastic IP is assigned. Update the host configuration if needed.

### Failed deployment recovery

If backup creation fails before code changes, deployment attempts to restart the
old service. If code extraction or preparation fails, it leaves the application
stopped and prints the backup path; it does not guess whether database rollback
is safe. Inspect these services without printing the environment file:

```bash
sudo journalctl -u bulletin-board-prepare -u bulletin-board -n 50 --no-pager
```

For a configuration/dependency issue, correct it and rerun deployment, or after
fixing the server settings run:

```bash
sudo systemctl start bulletin-board-prepare
sudo systemctl reset-failed bulletin-board
sudo systemctl start bulletin-board
bash deploy/verify-ec2.sh
```

If rolling back instead, stop Rails and restore matching code **and storage** from
the same backup, preserving the failed state separately first. Reinstall the
matching version's gems and service definition before restarting. Do not restore
an old database into a running application or delete server storage to fix startup.
Automatic rollback is deliberately not performed after migrations. If only the
public health check fails, Rails may already be running: check nginx, TLS, and EC2
network rules before deciding to restore a backup.

## Configuration and data

| Setting | Local development | EC2 production |
| --- | --- | --- |
| `RAILS_ENV` | Defaults to `development` | Set to `production` by systemd |
| `PORT` / `APP_PORT` | Defaults to `3000`; `start.sh` keeps email link port aligned | Rails listens on loopback port 3000 behind nginx; public links use the host/protocol |
| `APP_HOST` | Defaults to `localhost` | Required public hostname or IP, without scheme/path/port |
| `APP_PROTOCOL` | Local links use HTTP | `http` or `https`, matching nginx |
| `MAIL_FROM` | Only needed for SMTP | Required sender address |
| `SMTP_ADDRESS`, `SMTP_PORT` | Unset address uses files in `tmp/mails`; SMTP port defaults to 587 | Required SMTP host/port |
| `SMTP_USERNAME`, `SMTP_PASSWORD` | Set by the private email launcher when used | Required in root-owned `/etc/bulletin-board.env` |
| `SECRET_KEY_BASE` | Managed by Rails locally | Generated by setup; preserve across deployments |
| `SOLID_QUEUE_IN_PUMA` | Not needed for basic local use | `true`; defaulted by the provided service |

The app does not automatically load `.env` files. Set process environment variables
locally or use the provided launcher. On EC2, systemd loads `/etc/bulletin-board.env`.

- Keep `/etc/bulletin-board.env` root-owned with permissions `600`.
- Never commit app passwords, `.env` files, SSH private keys, or `config/master.key`.
- Exclude these files from shared ZIP archives too; `.gitignore` does not control manually created ZIPs.
- Back up `storage/` before migrations or deployment changes that affect data.
- Local and EC2 databases are separate. Local accounts do not automatically appear on the live site.

## Troubleshooting and final review

| Symptom | What to check |
| --- | --- |
| Ruby version mismatch | Run `ruby --version` in the same terminal and install the version in `.ruby-version`. |
| Port occupied or server already running | Stop the earlier Rails process with Ctrl+C, or use `PORT=3100 ./start.sh`. Do not stop unrelated processes. |
| No local verification message in the inbox | Without SMTP, read `tmp/mails`; file delivery does not send mail. |
| SMTP authentication failure | Confirm the sender/username match and use the provider's app password; restart Rails after changing settings. |
| Verification link points to localhost on EC2 | Correct `APP_HOST` and `APP_PROTOCOL`, restart the service, and request a new link. |
| Upload rejected | Use JPEG, PNG, or WebP, no larger than 5 MB; select the file again after a validation error. |
| nginx rejects an upload | Check `client_max_body_size 6m` in the active HTTP/HTTPS server block, then validate and reload nginx. |
| SQLite locked while testing | Stop overlapping test runs and run the suites sequentially. Do not delete a database to fix a lock. |
| Browser test cannot start | Install Chrome and allow Selenium's initial driver download; inspect `tmp/screenshots` and test output. |
| EC2 preparation or startup fails | Follow the failed-deployment recovery steps above; preserve backups and the environment file. |

Before final submission, run all validation commands, then check real email
delivery and one image post on the intended submission site. Verify both accepted
university domains, signed-out permissions, edit/delete ownership, search, comments,
likes, and saves. Commit the reviewed changes, create the required checkpoint tag,
and push the commit and tag when ready. Publishing Git changes does not deploy EC2.
