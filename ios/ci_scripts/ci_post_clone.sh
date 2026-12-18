#!/bin/sh
# Xcode Cloud checks out the repo without .env, so ClerkPublishableKey.swift
# is missing and SnapSharkApp.swift fails to compile. The workflow must
# define CLERK_IOS_PUBLISHABLE_KEY. This script never prints the key.
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 "$SCRIPT_DIR/../scripts/sync-clerk-publishable-key.py" --keys-only
