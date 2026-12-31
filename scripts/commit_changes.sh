#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PUSH_AFTER_COMMIT=false
if [[ "${1:-}" == "--push" ]]; then
  PUSH_AFTER_COMMIT=true
elif [[ -n "${1:-}" ]]; then
  echo "Usage: $0 [--push]" >&2
  exit 1
fi

# Unstage everything first so each commit strictly contains a single file.
git reset -q

COMMITS_CREATED=0

commit_file() {
  local file_path="$1"
  local subject="$2"
  local body="$3"

  if [[ -z "$(git status --porcelain -- "$file_path")" ]]; then
    echo "Skipping $file_path (no changes)"
    return 0
  fi

  git add -- "$file_path"
  git commit -m "$subject" -m "$body"
  COMMITS_CREATED=$((COMMITS_CREATED + 1))
}

commit_file \
  "pomodoro_timer/TimerViewModel.swift" \
  "fix(timer): trigger full-screen flash directly on session completion" \
  "Invoke FullScreenFlashController directly from updateTimeRemaining when the deadline expires so completion alerts still fire reliably when the main window is hidden in pill mode."

commit_file \
  "pomodoro_timer/Views/FullScreenFlashController.swift" \
  "fix(alert): render full-screen flash over full-screen app Spaces" \
  "Switch FlashOverlayWindow from NSWindow to a non-activating NSPanel using orderFrontRegardless and makeKey without activating NSApp, allowing the overlay to appear over dedicated full-screen app Spaces with a calm ambient pulse and card entrance."

commit_file \
  "pomodoro_timer/Views/WindowControllerView.swift" \
  "feat(window): animate transitions between main window and floating pill" \
  "Add cubic ease-out spatial slide and fade animations when collapsing to or expanding from the floating pill, smooth corner-snapping on drag release, and a transitionID guard to prevent stale completion handlers during rapid toggles."

commit_file \
  "pomodoro_timer/ContentView.swift" \
  "feat(app): sync window scale transition with pill mode" \
  "Add a subtle scaleEffect transition on isPillMode to pair with FloatingPillManager window fades, and remove the redundant view-bound sessionCompletionCount flash hook."

commit_file \
  "pomodoro_timer/Views/HeaderView.swift" \
  "feat(ui): polish header collapse button and session indicator transitions" \
  "Extract CollapseButton with hover/press feedback and scale-opacity transitions, and add a restrained pulse on the session indicator dot when switching between Focus and Break."

commit_file \
  "pomodoro_timer/Views/TimerRingView.swift" \
  "feat(ui): add rolling countdown digits and subtle ring glow" \
  "Add numericText countdown transitions, smooth session-label crossfading, a soft radial glow behind the 216pt ring, and refined progress stroke shadow."

commit_file \
  "pomodoro_timer/Views/SessionInfoView.swift" \
  "feat(ui): animate session info bar updates on mode switch" \
  "Add numericText content transitions and easeInOut animation when updating current and next session durations."

commit_file \
  "pomodoro_timer/Views/TimerControlsView.swift" \
  "feat(ui): refine control button hover, press, and symbol transitions" \
  "Add replace symbolEffect on Play/Pause toggle along with smooth hover scale, border highlights, and spring press feedback across primary and secondary buttons."

commit_file \
  "pomodoro_timer/Views/StatusView.swift" \
  "feat(ui): add subtle breathing indicator to active status footer" \
  "Animate the status dot opacity gently while a session is running and apply smooth symbol and opacity transitions across status text changes."

commit_file \
  "pomodoro_timer/Views/FloatingPillView.swift" \
  "feat(pill): add rolling digits and tactile button feedback to floating pill" \
  "Add numericText countdown transitions, smooth hover styling on the glass capsule, and spring press/hover feedback on the pill Pause and Skip buttons."

commit_file \
  "pomodoro_timer.xcodeproj/project.pbxproj" \
  "chore(project): bump app version to 2.3.8" \
  "Update MARKETING_VERSION to 2.3.8 for Debug and Release build configurations."

commit_file \
  "scripts/commit_changes.sh" \
  "chore(scripts): add per-file commit script with tailored messages" \
  "Add scripts/commit_changes.sh to stage and commit each modified file individually with descriptive conventional commit messages and optional --push support."

echo "Done: created $COMMITS_CREATED commit(s)."

if [[ "$PUSH_AFTER_COMMIT" == true ]]; then
  CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
  echo "Pushing $CURRENT_BRANCH to origin..."
  git push origin "$CURRENT_BRANCH"
fi
