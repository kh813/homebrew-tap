class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust (CLI / TUI)"
  homepage "https://github.com/kh813/zee"
  version "0.4.17"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/kh813/zee/archive/refs/tags/v0.4.17.tar.gz"
    sha256 "d05a5fbf92951143a3e1bdee6e4aae3ac45c467257d145cb0a19159740560aa6"
    depends_on "rust" => :build
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/kh813/zee/releases/download/v0.4.17/zee-cli-v0.4.17-linux-x64.zip"
      sha256 "f2ed495281d035e28625e7ceeadcfb69eac06787cfca86c2ebcb3baf5d7044f7"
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
