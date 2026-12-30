class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust (CLI / TUI)"
  homepage "https://github.com/kh813/zee"
  version "0.5.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/kh813/zee/releases/download/v0.5.1/zee-cli-v0.5.1-macos-arm64.zip"
      sha256 "910a143cdb02823d6f72be101dfde4c44c57f86e88829006557f6fe1d936a635"
    end

    on_intel do
      url "https://github.com/kh813/zee/archive/refs/tags/v0.5.1.tar.gz"
      sha256 "d7a351c8850369f620b7e3c033002ff147a15e019d17df1476462c92cb8d5a52"
      depends_on "rust" => :build
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/kh813/zee/releases/download/v0.5.1/zee-cli-v0.5.1-linux-x64.zip"
      sha256 "474ff0545a3475975bef9bece4975463becf67d35111f4ac2471d918b496fa77"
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
