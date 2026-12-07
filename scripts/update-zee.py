#!/usr/bin/env python3
"""Sync Casks/zee.rb and Formula/zee-cli.rb with the latest stable kh813/zee GitHub release."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

REPO = "kh813/zee"
SHA256_RE = re.compile(r"^[0-9a-f]{64}$")


def http_get(url: str, accept: str | None = None) -> bytes:
    headers = {"User-Agent": "kh813-homebrew-tap-updater/1.0"}
    if accept:
        headers["Accept"] = accept
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if token and url.startswith("https://api.github.com/"):
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def fetch_release(tag: str | None) -> dict:
    if tag:
        normalized = tag if tag.startswith("v") else f"v{tag}"
        url = f"https://api.github.com/repos/{REPO}/releases/tags/{normalized}"
    else:
        url = f"https://api.github.com/repos/{REPO}/releases/latest"
    data = json.loads(http_get(url, accept="application/vnd.github+json").decode("utf-8"))
    if data.get("draft"):
        raise RuntimeError(f"Release {data.get('tag_name')} is a draft; skipping.")
    if not tag and data.get("prerelease"):
        raise RuntimeError(f"Release {data.get('tag_name')} is a prerelease; skipping.")
    return data


def parse_sha256sums(text: str) -> dict[str, str]:
    checksums: dict[str, str] = {}
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        parts = line.split()
        if len(parts) < 2:
            continue
        digest = parts[0].lower()
        filename = parts[-1].lstrip("*")
        if SHA256_RE.match(digest):
            checksums[filename] = digest
    return checksums


def sha256_url(url: str) -> str:
    data = http_get(url)
    return hashlib.sha256(data).hexdigest()


def render_cask(version: str, macos_gui_sha: str) -> str:
    return f'''cask "zee" do
  version "{version}"
  sha256 "{macos_gui_sha}"

  url "https://github.com/{REPO}/releases/download/v#{{version}}/zee-v#{{version}}-macos-arm64.zip"
  name "zee"
  desc "Lightweight, modern, and lightning-fast text editor built in Rust (Desktop GUI)"
  homepage "https://github.com/{REPO}"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64

  app "Zee.app"
  binary "#{{appdir}}/Zee.app/Contents/MacOS/zeeg", target: "zeeg"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{{{appdir}}}}/Zee.app"], must_succeed: false
    run "/usr/bin/codesign", args: ["--force", "--deep", "--sign", "-", "{{{{appdir}}}}/Zee.app"], must_succeed: false
  end

  uninstall quit: "dev.hiroshi.zeeg"

  zap trash: [
    "~/.config/zee",
    "~/Library/Application Support/zee",
    "~/Library/Saved Application State/dev.hiroshi.zeeg.savedState",
  ]
end
'''


def render_formula(
    version: str,
    linux_cli_sha: str,
    source_tarball_sha: str,
    macos_cli_arm64_sha: str | None,
) -> str:
    if macos_cli_arm64_sha:
        macos_block = f'''  on_macos do
    on_arm do
      url "https://github.com/{REPO}/releases/download/v{version}/zee-cli-v{version}-macos-arm64.zip"
      sha256 "{macos_cli_arm64_sha}"
    end

    on_intel do
      url "https://github.com/{REPO}/archive/refs/tags/v{version}.tar.gz"
      sha256 "{source_tarball_sha}"
      depends_on "rust" => :build
    end
  end'''
    else:
        macos_block = f'''  on_macos do
    url "https://github.com/{REPO}/archive/refs/tags/v{version}.tar.gz"
    sha256 "{source_tarball_sha}"
    depends_on "rust" => :build
  end'''

    return f'''class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust (CLI / TUI)"
  homepage "https://github.com/{REPO}"
  version "{version}"
  license "Apache-2.0"

{macos_block}

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/{REPO}/releases/download/v{version}/zee-cli-v{version}-linux-x64.zip"
      sha256 "{linux_cli_sha}"
    end
  end

  def install
    if File.exist?("Cargo.toml")
      system "cargo", "build", "--release", "-p", "zee-tui", "--bin", "zee"
      bin.install "target/release/zee"
    else
      bin.install "zee"
    end
    bin.install_symlink "zee" => "zee-cli"
  end

  test do
    assert_predicate bin/"zee", :exist?
    assert_predicate bin/"zee-cli", :exist?
  end
end
'''


def main() -> int:
    parser = argparse.ArgumentParser(description="Update Homebrew tap formulas for zee")
    parser.add_argument("--tag", default="", help="Specific release tag (e.g. v0.4.17). Empty = latest stable.")
    args = parser.parse_args()

    release = fetch_release(args.tag.strip() or None)
    tag = release["tag_name"]
    version = tag.lstrip("vV")
    assets = {a["name"]: a["browser_download_url"] for a in release.get("assets", [])}

    if "SHA256SUMS.txt" not in assets:
        raise RuntimeError(f"Release {tag} does not contain SHA256SUMS.txt yet; refusing partial update.")

    checksums = parse_sha256sums(http_get(assets["SHA256SUMS.txt"]).decode("utf-8"))

    macos_gui_asset = f"zee-{tag}-macos-arm64.zip"
    linux_cli_asset = f"zee-cli-{tag}-linux-x64.zip"
    macos_cli_asset = f"zee-cli-{tag}-macos-arm64.zip"

    missing = [name for name in (macos_gui_asset, linux_cli_asset) if name not in checksums]
    if missing:
        raise RuntimeError(f"Release {tag} SHA256SUMS.txt missing required assets: {', '.join(missing)}")

    macos_gui_sha = checksums[macos_gui_asset]
    linux_cli_sha = checksums[linux_cli_asset]
    macos_cli_arm64_sha = checksums.get(macos_cli_asset)

    source_tarball_url = f"https://github.com/{REPO}/archive/refs/tags/{tag}.tar.gz"
    source_tarball_sha = sha256_url(source_tarball_url)

    root = Path(__file__).resolve().parent.parent
    cask_path = root / "Casks" / "zee.rb"
    formula_path = root / "Formula" / "zee-cli.rb"

    cask_path.write_text(render_cask(version, macos_gui_sha), encoding="utf-8")
    formula_path.write_text(
        render_formula(version, linux_cli_sha, source_tarball_sha, macos_cli_arm64_sha),
        encoding="utf-8",
    )

    cli_mode = "prebuilt macOS arm64 zip" if macos_cli_arm64_sha else "source tarball fallback"
    print(f"Updated Casks/zee.rb and Formula/zee-cli.rb to {version} ({cli_mode})")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (urllib.error.URLError, RuntimeError, KeyError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        sys.exit(1)
