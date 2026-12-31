class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust (CLI / TUI)"
  homepage "https://github.com/kh813/zee"
  version "0.5.2"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/kh813/zee/releases/download/v0.5.2/zee-cli-v0.5.2-macos-arm64.zip"
      sha256 "aaa456a8059b3144d606267d9d3ecdf0948b26bbf4d33d5df521e608b93e8bed"
    end

    on_intel do
      url "https://github.com/kh813/zee/archive/refs/tags/v0.5.2.tar.gz"
      sha256 "46108156ad9e9d683ed443c9e47d33d9dcddacb9b8406ec31cbb2b3e5d5b0333"
      depends_on "rust" => :build
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/kh813/zee/releases/download/v0.5.2/zee-cli-v0.5.2-linux-x64.zip"
      sha256 "71ffc8f2ade63081ed603e9e79eff58d70c4a1b53d33619cd7c7f80c5bbaaaee"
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
