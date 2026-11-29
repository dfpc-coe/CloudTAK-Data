#!/bin/bash

PLANETILER_REPO="${PLANETILER_REPO:-https://github.com/onthegomap/planetiler.git}"
PLANETILER_DIR="${PLANETILER_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/planetiler}"

planetiler_jar() {
    ls -t "$PLANETILER_DIR"/planetiler-dist/target/planetiler-dist-*-with-deps.jar 2>/dev/null | head -n 1
}

planetiler_build() {
    echo "--- Building Planetiler ---"
    (
        cd "$PLANETILER_DIR" \
            && git submodule update --init --recursive \
            && ./mvnw -DskipTests=true --projects planetiler-dist -am clean package
    ) || {
        echo "❌ Planetiler build failed."
        exit 1
    }
}

planetiler_check_update() {
    local branch local_sha remote_sha behind answer

    if ! git -C "$PLANETILER_DIR" fetch --quiet origin; then
        echo "⚠️  Unable to check for Planetiler updates, continuing with the current build."
        return
    fi

    branch="$(git -C "$PLANETILER_DIR" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)"
    branch="${branch:-origin/main}"

    local_sha="$(git -C "$PLANETILER_DIR" rev-parse HEAD)"
    remote_sha="$(git -C "$PLANETILER_DIR" rev-parse "$branch")"
    behind="$(git -C "$PLANETILER_DIR" rev-list --count "HEAD..$branch")"

    if [[ "$behind" -eq 0 ]]; then
        echo "Planetiler is up to date (${local_sha:0:8})."
        return
    fi

    echo "Planetiler is $behind commit(s) behind $branch (${local_sha:0:8} -> ${remote_sha:0:8})."

    if [[ ! -t 0 ]]; then
        echo "Not running interactively, skipping update."
        return
    fi

    read -r -p "Update and rebuild Planetiler? [y/N] " answer
    if [[ "$answer" =~ ^[Yy] ]]; then
        git -C "$PLANETILER_DIR" merge --ff-only "$branch" || {
            echo "❌ Unable to fast-forward $PLANETILER_DIR, update it manually."
            exit 1
        }
        planetiler_build
    fi
}

ensure_planetiler() {
    if ! command -v java > /dev/null; then
        echo "❌ Java 21+ is required to build and run Planetiler."
        exit 1
    fi

    if [[ ! -d "$PLANETILER_DIR/.git" ]]; then
        echo "--- Planetiler not found, cloning into $PLANETILER_DIR ---"
        git clone --recurse-submodules "$PLANETILER_REPO" "$PLANETILER_DIR" || exit 1
        planetiler_build
    elif [[ -z "$(planetiler_jar)" ]]; then
        planetiler_build
    else
        planetiler_check_update
    fi

    JAR_PATH="$(planetiler_jar)"

    if [[ -z "$JAR_PATH" ]]; then
        echo "❌ Planetiler jar not found in $PLANETILER_DIR/planetiler-dist/target."
        exit 1
    fi

    echo "Planetiler: $JAR_PATH"
}
