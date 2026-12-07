class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust (CLI / TUI)"
  homepage "https://github.com/kh813/zee"
  version "0.4.20"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/kh813/zee/releases/download/v0.4.20/zee-cli-v0.4.20-macos-arm64.zip"
      sha256 "273dde2fc647f0118962df15e7759dd578a7c2e3d0540076a98d0e87fc3ec5d7"
    end

    on_intel do
      url "https://github.com/kh813/zee/archive/refs/tags/v0.4.20.tar.gz"
      sha256 "c1c0ebce329bccb7a02def67e9d84b66e997df71a063036c4e6266b022a3fc66"
      depends_on "rust" => :build
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/kh813/zee/releases/download/v0.4.20/zee-cli-v0.4.20-linux-x64.zip"
      sha256 "4369a2cd416955cba36790d711518c7a14da114fe23748a29b5bbe98f8e128bc"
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
