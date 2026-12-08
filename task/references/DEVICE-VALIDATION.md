# Device validation on the virtual iPhone

A green build and a green `swift test` prove the code compiles and the pure logic holds. They prove
nothing about what renders: a button pinned to the wrong edge, a full-screen cover with no way back, a
canvas that draws zero points, or an app that never reaches the backend all pass a build. For any issue
that touches the app (`ios/`), the task is done only when the screens were **seen** and the flows were
**tapped** on the virtual iPhone.

## The rule

1. Install the IPA and open the app on the guest.
2. Reach every state the **Critério de aceite** names by tapping and swiping — do not infer a screen
   from the code.
3. Keep each screenshot in the worktree under `validation/<issue>/`, named for the state
   (`03-formacao-passo-1.png`), and list them in the PR body with the state each one proves. Do not
   commit them unless the issue says so.
4. Talk to the real backend. A fixture, a stub server or "the build succeeded" is not integration.
5. In the final report, list each screenshot, its path and the sentence of the criterion it proves. A
   behaviour you could not exercise is declared **not verified**, never implied to work.

A defect found this way is part of the task: fix it before the PR, or stop and report it when it
belongs to another issue. Never ship the screen you did not look at.

## Prerequisites

- **Backend** on the host, dev auth on: `docker compose up -d` in `backend/`, then
  `FEATURE_DEV_AUTH=true go run ./cmd/mia` (or `make run`, whichever the README documents), listening on
  `0.0.0.0:8080`.
- **Base URL the guest can reach.** Measured on 2026-12-08: with `NET=1` the guest sits at `10.0.2.15`
  and reaches the host at `http://10.0.2.2:8080`; the app can use that URL **only if it declares
  `NSLocalNetworkUsageDescription` and the local-network alert is accepted**. Before the grant every
  request fails and a dev-auth probe reads as "dev auth desligado" — a false negative, not a backend
  problem. For a host that is not the QEMU gateway, use an HTTPS tunnel to `:8080` (cloudflared, ngrok,
  the VPS reverse proxy).
  Bake the URL into the gitignored `ios/Sources/MIAApp/Config/Secrets.swift`
  (`enum Secrets { static let apiBaseURL = "…" }`) before building; do not type it into the app when a
  rebuild is cheaper and reproducible.
- **Guest** up with a NIC (`NET=1`) and a QMP socket, so both the control channel and the app's
  networking exist:
  ```bash
  cd ~/workspace/vphone-linux
  mkdir -p runs/<run>
  WINDOW=0 TOOLBAR=0 GFX=1 NET=1 CID=3 SMP=8 \
    ./run-vphone.sh <vm-bundle> -qmp unix:$PWD/runs/<run>/qmp.sock,server,nowait \
    > runs/<run>/serial.log 2> runs/<run>/stderr.log &
  ```
  The boot takes 3–5 minutes. Poll `CID=3 VPHONED_TIMEOUT=5 tools/vphoned.sh GET /v1/health` until it
  answers `{"status":"ok"}`, then unlock the screen through the same channel
  (`POST /v1/rpc '{"method":"screen.unlock","params":{},"id":1}'`).

If the guest does not boot, or its NIC cannot reach the host, stop and hand the user the exact command
and the failing output. Do not substitute a build for a screenshot, and do not mark the device step as
verified.

## Build and install

```bash
cd ../mia-task-<n>/ios
# Secrets.swift already points at the reachable URL
xtool dev build --ipa
python3 ~/workspace/vphone-linux/tools/install-ipa.py xtool/MIA.ipa \
  --launch com.themoonlightgirl.mia --cid 3
```

## Drive the app and capture the evidence

```bash
V=~/workspace/vphone-linux
SOCK=vphone-linux/runs/<run>/qmp.sock          # absolute path from the repository root

python3 $V/tools/qmp.py $SOCK shot /tmp/mia/00-launch.png
python3 $V/tools/qmp.py $SOCK tap 645 1900     # coordinates on the 1290x2796 grid
python3 $V/tools/qmp.py $SOCK swipe 645 2200 645 900
python3 $V/tools/qmp.py $SOCK key ret spc
```

- Screenshot before and after every transition; name them in order.
- Tap the control the criterion names (the primary action, the `+`, the hanger, the `i`), not an
  arbitrary area.
- For a flow that needs text, tap the field, type with `key` and submit; for a sheet, open, act, close
  and confirm you are back where you started.
- Read the app's own logs when a screen looks wrong:
  `python3 $V/tools/app-logs.py MIA --cid 3 --seconds 15` (see `--help` for the process filter).
- Take the HUD numbers (frame time, point count, stream state) from the screenshot, not from a guess.

## What the guest cannot prove

`vphone-linux` lists **audio** and **networking** as untested on the host. When a criterion depends on
one of these and the guest cannot exercise it:

- still validate everything that renders and navigates;
- declare the audio/network part explicitly unverified in the PR, with the reason;
- hand the user the physical-iPhone steps (install, the exact tap sequence, what to look at).

Camera, photo library, share sheet and real frame time are the same: the guest has no camera and no
library, and its timing is not the phone's.

## Visual traps this project has already hit

Check every one of these in the screenshots — each shipped green in CI and only showed up on the
device:

- a debug button floating over the composer and covering the send control;
- a full-screen cover with no close, leaving the user trapped;
- the primary action of a step sitting at the top of a scroll view instead of pinned above the band;
- a point cloud that fades to zero when the body materialises, so "particles" never show;
- a screen that renders `"inacessível"` because the guest had no network and the base URL was never
  reachable — the app was "working" against nothing.