#!/bin/bash
message="$@"

# Configuration via environment variables
# BENCHMARK_RESULTS_REPO: If set, push results to this repository instead of current one
# Example: BENCHMARK_RESULTS_REPO=git@github.com:rubybench/benchmark-results.git

if [[ -n "$BENCHMARK_RESULTS_REPO" ]]; then
  # Use a separate repository for results
  RESULTS_DIR="${TMPDIR:-/tmp}/rubybench-results"

  # Clone or update the results repository
  if [[ ! -d "$RESULTS_DIR/.git" ]]; then
    git clone "$BENCHMARK_RESULTS_REPO" "$RESULTS_DIR" || exit 1
  else
    (cd "$RESULTS_DIR" && git fetch origin master && git reset --hard origin/master)
  fi

  # Ensure results directory exists in the target repository
  mkdir -p "$RESULTS_DIR/results"

  # Copy results to the results repository
  cp -r results/* "$RESULTS_DIR/results/" 2>/dev/null || true

  # Also copy rubies.yml if it exists
  [[ -f rubies.yml ]] && cp rubies.yml "$RESULTS_DIR/"

  # Change to results directory for git operations
  cd "$RESULTS_DIR"
fi

# Standard git operations (works in both current repo and results repo)
git add .
if ! git diff-index --exit-code --quiet HEAD --; then
  if [[ -n "$GITHUB_ACTION" ]]; then
    git config --global user.email "noreply@github.com"
    git config --global user.name "GitHub"
  fi
  git commit -m "$message"
  git pull --rebase origin master
  git push origin master
fi
