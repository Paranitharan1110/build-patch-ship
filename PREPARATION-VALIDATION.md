# Preparation portability validation

Validation date: 2026-12-31. Scope: the preparation script and shell instructions,
without changing the Buildpacks or kpack implementation.

## Actual results

| Environment / check | Result | Scope |
| --- | --- | --- |
| macOS ARM64, system Bash 3.2.57 | PASS, exit 0 | Real Docker 29.10.1 and Pack `0.41.0+git-bc895ba.build-7212`; both existing images inspected |
| macOS with restricted PATH | PASS twice, exit 0 | PATH contained only `uname`, real `docker` and real `pack`; no `jq`, `numfmt`, `sed`, `grep`, `cut` or `sort` |
| Repeat preparation | PASS | Existing images reused without pulling or retagging |
| Bash syntax check | PASS | `bash -n scripts/prepare.sh scripts/test-prepare.sh` |
| Regression suite on macOS Bash 3.2.57 | 24 checks PASS | Fake Docker/Pack commands; no extra utilities available to preparation script |
| Regression suite on Linux ARM64 Bash 5.2.15 | 24 checks PASS | Disposable container using locally available `kindest/node:v1.29.2`, no network, repository mounted read-only |
| Workshop Docker format commands | PASS on macOS | Label and filesystem layer output from the existing sample image |
| Pack installer asset names | Verified against upstream release API | macOS, Linux and Windows 0.41.0 assets exist; Windows installation was exercised separately below |
| Windows Server 2022 x86_64 / Git Bash 5.3.20 | 24 checks PASS | Real Windows runner, fake Docker/Pack regression CLIs |
| Windows native Pack 0.41.0 | PASS | Official ZIP checksum verified; `pack.exe --version` executed in PowerShell and Git Bash |
| Windows preparation integration | PASS, exit 0 | Real Windows `uname` and `pack.exe`, simulated cached Docker images; no jq/numfmt/text utilities on PATH |

The first macOS attempt before Docker Desktop started correctly exited 1 with
“Docker daemon is not running.” After Docker started, the real preparation runs
passed. Successful runs used these cached images:

- Builder image ID: `sha256:5da9f6086c4edec1140656cff4b4ef854cb2fe6fb298914381a4762db6d6f263`
- Run image ID: `sha256:12bc955bf102bd75bd89056c8e5591fbd2d3ce477711c421ed05b727c7a613de`

These IDs record the local test state, not newly selected image versions.
Image references and the offline kit were unchanged by this patch.

## Regression coverage

Run `bash scripts/test-prepare.sh` from the repository root.

Checks cover minimum/newer/older Pack versions, build metadata, a `v` prefix,
Windows CRLF output, malformed/empty/prerelease versions, Pack command failure,
an unavailable Docker daemon, missing image pulls, repeat-run reuse, pull
failure, metadata-inspection failure, and supported/unsupported platform
detection branches. Unknown or prerelease versions fail validation instead of
reporting readiness.

The Windows detection branches are simulated. They do **not** constitute
Windows compatibility testing by themselves. The separate Windows integration
check below uses the real Windows platform and native Pack executable.

## Windows runner follow-up

[GitHub Actions run 52933360440](https://github.com/Paranitharan1110/build-patch-ship/actions/runs/52933360440)
succeeded on 2026-12-31 at commit
`3064d00645d7be830a592e1b169bfcd1ea1a3fcf`.

- Host: Microsoft Windows Server 2022, x86_64; runner image
  `windows-2022`, version `20261213.394.1`.
- Shell: Git Bash 5.3.20, platform `MINGW64_NT-10.0-20348`.
- Native Pack output: `0.41.0+git-bc895ba.build-7212`.
- Actual Docker engine type: `windows`, not a Linux-container engine.
- The preparation integration test explicitly simulated Docker responses.
  It established that the Windows shell, platform detection and native Pack
  version checks work together; it did not pull or run the workshop images.

The manual workflow is
[windows-preparation.yml](.github/workflows/windows-preparation.yml).
It can be rerun from GitHub Actions without changing the application,
Buildpacks/kpack resources or the offline kit.

## Remaining limitations

- Windows Git Bash checks and native Pack installation/execution passed on
  Server 2022. Windows 10/11, WSL2, Docker Desktop's Linux-container engine,
  and the complete manual PowerShell workshop remain untested. WSL2 remains
  the recommended participant setup, pending a full build/HTTP/rebase rehearsal.
- No Intel Mac was available.
- Linux testing exercised Bash and script logic with fake CLIs. It did not
  test a complete Linux participant environment with real Docker and Pack.
- Fresh network image pulls were covered with fake CLIs only. Real macOS runs
  used cached images; no Buildpacks build or rebase was rerun for this patch.
- The script's “READY” result covers tool/version checks and image availability.
  It does not guarantee successful application compilation or network access
  during the workshop.
- Native ARM64 application builds and alternative container runtimes remain
  outside the validated workshop workflow.

## Shell review

The workshop uses single-line Docker/Pack commands, relative paths and Docker
Go templates. It now includes PowerShell HTTP checks, Windows extraction/path
instructions and checksum alternatives. No mandatory `jq` dependency remains
in the workshop exercises. Shell scripts are marked LF in `.gitattributes`
for Windows checkouts. No separate PowerShell script was added.

## Windows participant rehearsal checklist

Use a Windows 10/11 Intel/AMD laptop and the recommended WSL2 path. Allow
internet access for setup and download the offline kit before testing offline.
Kubernetes, kpack, a local Go installation and registry authentication are not
required for this participant rehearsal.

1. Download [current main as a ZIP](https://github.com/Paranitharan1110/build-patch-ship/archive/refs/heads/main.zip)
   or update your existing checkout. Extract it and open the repository root
   inside WSL2. Do not use the original v1.0.1 automatic source download.
2. Follow [PREPARATION.md](PREPARATION.md): install WSL2, enable Docker Desktop
   integration for the distribution, select Linux containers and install Pack.
3. Record Windows version, CPU architecture, WSL distribution, Docker version,
   Pack version and `docker info --format '{{.OSType}}'` (must report `linux`).
4. Run `bash scripts/prepare.sh` twice from the repository root. Both should
   exit 0; the second run should reuse the cached images.
5. Follow [WORKSHOP.md](WORKSHOP.md) Labs 1–5: build, run, verify the HTTP
   response, inspect layers, safely rebase and verify the response again.
   Record before/after layer identifiers. If no base layers change, report a
   no-op rather than marking layer replacement as verified.
6. Clean up the lab container, then follow the workshop's Plan B: download
   the kit and checksum, verify the checksum, extract and load the three images.
   Disconnect external internet while leaving Docker Desktop running, then
   perform the documented rebase and HTTP check. Record any unexpected attempt
   to contact a registry; do not mark the offline path passed if network access
   was required.
7. Report PASS/FAIL separately for preparation, build, HTTP before rebase,
   layer comparison, HTTP after rebase and offline fallback. Include the first
   failing command and error, if any. Remove credentials and personal/internal
   configuration from logs before sharing.

This checklist is a handoff for the remaining rehearsal, not a claim that
these Windows participant steps have already passed.
