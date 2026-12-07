class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust (CLI / TUI)"
  homepage "https://github.com/kh813/zee"
  version "0.4.19"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/kh813/zee/releases/download/v0.4.19/zee-cli-v0.4.19-macos-arm64.zip"
      sha256 "9869503eb757833516621565f63de90f99427be6a9578e4a7619fc0c9e48c4a9"
    end

    on_intel do
      url "https://github.com/kh813/zee/archive/refs/tags/v0.4.19.tar.gz"
      sha256 "c0107049a3591965e93e1f79c303c6cc9909de329ef92eb67d90d99eb663b1b3"
      depends_on "rust" => :build
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/kh813/zee/releases/download/v0.4.19/zee-cli-v0.4.19-linux-x64.zip"
      sha256 "827f20f09110d16d965a2a7cb69ce22d84e2cba4828bde88e13f80a5d72ad060"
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
