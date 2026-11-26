# image-prog

The workspace image of the HEIG-VD programming labs, for
[Quiz](https://github.com/heig-tin-info/heig-quiz)'s online workspace. It
derives from [`quiz-base`](https://github.com/heig-tin-info/heig-quiz/tree/main/apps/codespace/images/quiz-base)
and adds:

| Tool | Version | Source |
| --- | --- | --- |
| Baygon | 0.10.0 (replaces the base's 0.7) | PyPI, pinned by hash in [`baygon/requirements.txt`](baygon/requirements.txt) |
| clang | Debian trixie (LLVM 19) | apt |
| clang-format | Debian trixie (LLVM 19) | apt |

Everything else comes from `quiz-base`: gcc, g++, gdb, make, git, python3,
pytest, clangd, code-server and the platform's hardening.

## Use it in Quiz

Each push to `main` publishes `ghcr.io/heig-tin-info/image-prog:<VERSION>`
and `:latest`. The run summary gives the reference, by digest:

```
ghcr.io/heig-tin-info/image-prog:1.0.0@sha256:…
```

In Quiz, a course owner opens the course's **Images** tab, adds this
reference with a name, and waits until it reads **Ready**. A project can
then use it from its workspace settings.

The package must be **public**: Quiz only pulls images anonymously.

## Change it

1. Edit `Containerfile` and bump `VERSION`. A published version is never
   overwritten.
2. Keep what Quiz checks:
   - `FROM` a released `quiz-base`, by digest;
   - the base's `User`, `Entrypoint` and `Cmd` (end on `USER 1000:1000`);
   - the protected keys of `/etc/code-server/settings.json`;
   - at most 4 GB on disk.
3. To upgrade Baygon, edit `baygon/baygon.in`, then regenerate the pins:

   ```bash
   uv pip compile baygon/baygon.in --generate-hashes --python-version 3.13 \
     --python-platform x86_64-manylinux_2_28 --only-binary :all: \
     --no-header --no-annotate -o baygon/requirements.txt
   ```

When `quiz-base` publishes a new release: update the `FROM` line, bump `VERSION`, push, then **Refresh** the image in
the course.

## Build locally

```bash
podman build -t image-prog:dev .
podman run --rm --entrypoint sh image-prog:dev -c 'baygon --version; clang --version; clang-format --version'
```
