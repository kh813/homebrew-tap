class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust (CLI / TUI)"
  homepage "https://github.com/kh813/zee"
  version "0.5.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/kh813/zee/releases/download/v0.5.0/zee-cli-v0.5.0-macos-arm64.zip"
      sha256 "733cd055b5aa4ba27ae453376647f452198d2a5d35e4065c1aa6d18e6eeb58f7"
    end

    on_intel do
      url "https://github.com/kh813/zee/archive/refs/tags/v0.5.0.tar.gz"
      sha256 "4b3fe8572d4188a0d444b8707ca11c2401e7453dca59b6b2bae9596a47ab3589"
      depends_on "rust" => :build
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/kh813/zee/releases/download/v0.5.0/zee-cli-v0.5.0-linux-x64.zip"
      sha256 "c92840769c7390ecef87b6635a817d9c24dc9d67e975075cff0ec9787d386a61"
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
