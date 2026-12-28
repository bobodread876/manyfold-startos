<p align="center">
  <img src="icon.svg" alt="Manyfold Logo" width="21%">
</p>

# Manyfold on StartOS

> Everything not listed in this document should behave the same as upstream Manyfold.
> If a feature, setting, or behavior is not mentioned here, the upstream
> documentation is accurate and fully applicable — see the Documentation section of
> `instructions.md` for links.

## Table of Contents

- [Image and Container Runtime](#image-and-container-runtime)
- [Volume and Data Layout](#volume-and-data-layout)
- [File Models](#file-models)
- [Dependencies](#dependencies)
- [Network Access and Interfaces](#network-access-and-interfaces)
- [Installation and First-Run Flow](#installation-and-first-run-flow)
- [Actions](#actions)
- [Tasks](#tasks)
- [Health Checks](#health-checks)
- [Backups and Restore](#backups-and-restore)
- [Limitations and Differences](#limitations-and-differences)
- [Quick Reference for AI Consumers](#quick-reference-for-ai-consumers)

## Image and Container Runtime

The package uses the official [Manyfold Solo](https://github.com/manyfold3d/manyfold) image from GHCR, pinned by tag and multi-platform digest for ARM64 and x86_64. The Dockerfile identifies the Solo release and installs verified dependency updates without network access. See UPDATING.md for staging instructions. The icon comes from the same project.

The temporary `setup` container prepares the database and runs the administrator action with a temporary loopback Redis instance. It opens no web port. The long-running `manyfold` container runs `/opt/startos/start.sh` as PID 1. The script verifies the original administrator, installs a local Redis startup command and hands control to Solo's `/init`. The upstream supervisor starts Rails, two job workers and Redis. Setup prepares permissions as root. The application runs as UID and GID 1000. Puma uses one process and two to five request threads.

## Volume and Data Layout

| Volume | Path | Contents |
| --- | --- | --- |
| store | StartOS only | Service settings and the Rails signing secret |
| config | /config | SQLite database, account records, model metadata and plugin directory |
| models | /models | Original files and other material in the Models library |
| queue | /var/lib/redis | Redis append-only data for background jobs |

Both containers mount config and models read/write and package assets read-only at `/opt/startos`. Only the running service mounts queue, read/write.

## File Models

StartOS initializes `store/settings.json` with a random signing secret. The password action records the original owner's database ID. The URL action records an optional HTTPS address. These actions merge changes into the file. Manual changes may invalidate access and are unsupported. Manyfold manages its own settings in SQLite. StartOS never stores the generated password in its settings.

## Dependencies

None. Solo includes its database and job queue.

## Network Access and Interfaces

The **Manyfold** web interface serves the UI and application endpoints through StartOS. It forwards to HTTP on internal port 3214. Use HTTPS and keep a working HTTPS address enabled. The primary address sets the public host and port for generated links. Redis listens only on loopback. SQLite has no network listener.

Registration is off by default. Federation is disabled. The app can fetch external content for features such as imports from links. Do not give untrusted people administrative or import privileges. Review the visibility settings before granting remote access.

## Installation and First-Run Flow

StartOS generates a signing secret. Leave the package stopped and run **Set admin password**. Save the returned credentials before closing the action. This creates the original account and a default library called Models before the web interface opens. Start the package and sign in. See [instructions.md](instructions.md).

## Actions

- **Set admin password** (`set-password`) runs only while stopped. Each run generates a replacement, verifies it with Manyfold and shows the login once. It targets the original account by ID and requires that account to remain an administrator. Database preparation can take a few minutes on first use. A lost action response can be recovered by running it again.
- **Set primary URL** (`set-primary-url`) picks an enabled HTTPS address and restarts the running app when the address changes. Select the same address again to keep it. Wait for uploads to finish first.

## Tasks

**Set admin password** is critical until the original owner's ID is recorded. A successful password action clears the task. The service also checks for that ID during startup.

## Health Checks

**Model library** checks for a Redis PONG and an HTTP response from `/health`. Allow four minutes for startup and migrations. For a persistent failure, inspect the package logs, available memory, free space and permissions on the three mounted data volumes. If the administrator or database is missing, recover from a known good backup. A healthy response does not validate individual model previews or job completion.

## Backups and Restore

StartOS copies all four volumes with `ofVolumes`. Finish uploads and jobs before backing up. The backup contains private files, account data and secrets. Protect it accordingly. Incomplete browser uploads and temporary container caches are outside the recovery guarantee.

Restore through StartOS, open the current HTTPS address and use the credentials in effect at backup time. Check the primary URL if the address changed. Confirm that a private model still opens and its parts download.

## Limitations and Differences

1. The package uses Solo with local SQLite and bundled Redis. It has no external database configuration or shared-volume import.
2. Keep the original administrator. Password recovery through StartOS is tied to that account. Outbound email is unconfigured.
3. Only the Models volume is intended for local library files. Other paths may be ephemeral.
4. The browser needs working WebGL to render interactive previews. Large meshes also consume device memory.

---

## Quick Reference for AI Consumers

```yaml
package_id: manyfold
image: ghcr.io/manyfold3d/manyfold-solo
architectures: [aarch64, x86_64]
subcontainers: [manyfold, setup]
volumes: {store: internal, config: /config, models: /models, queue: /var/lib/redis}
file_models: [store/settings.json]
startos_managed_env_vars: [PUBLIC_HOSTNAME, PUBLIC_PORT, HTTPS_ONLY, MULTIUSER, REGISTRATION, FEDERATION, SECRET_KEY_BASE, REDIS_URL, PUID, PGID, HOME, WEB_CONCURRENCY, RAILS_MIN_THREADS, RAILS_MAX_THREADS, MANYFOLD_LOG_LEVEL, STARTOS_OWNER]
dependencies: []
interfaces: {web: {type: ui, port: 3214, protocol: http, external: https}}
actions: [set-password, set-primary-url]
tasks: [manyfold:set-password]
health_checks: [manyfold]
```

## Source and notices

This revision includes a rebuilt browser viewer and slicer libraries. It uses Open CASCADE Technology under LGPL 2.1 with the Open CASCADE exception. The [source and relinking kit](repair-spec/relink/README.md) includes the library sources, linkable objects and instructions. The application image contains third-party notices in /usr/share/licenses/manyfold. See [UPDATING.md](UPDATING.md) for the package changes and tests.

### Sources and redistribution

This release updates the Puma web server to 8.1.5 and builds on [Manyfold Solo 0.156.0](https://github.com/manyfold3d/manyfold/tree/v0.156.0) with the base digest in Dockerfile. This repository contains the StartOS changes, source patches, build instructions and [the WebAssembly relink kit](repair-spec/relink/README.md). See [UPDATING.md](UPDATING.md) for rebuilding. [Additional component notices](runtime/NOTICES.txt) accompany the license documents under /usr/share/licenses/manyfold. The LDraw Parts Library is credited to LDraw.org and the credited authors under CC BY 2.0. The packaged Redis 8.8.0 can be used under AGPLv3. Sources are [Redis 8.8.0](https://github.com/redis/redis/tree/8.8.0) and [Alpine packaging](https://gitlab.alpinelinux.org/alpine/aports/-/tree/61a08af6d93229ce1fa063c666381fca55d59f0c/community/redis).

Model decoder code and official LDraw parts now load from the server. Unofficial parts and texture packs are not included. The integrated FDM slicer supports preview and G-code export. Optional resin and geometry acceleration modules are absent from this Solo build. The API reference provides expandable operations and the raw OpenAPI schema. It no longer runs an interactive JavaScript console.
