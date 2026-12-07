class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust (CLI / TUI)"
  homepage "https://github.com/kh813/zee"
  version "0.4.18"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/kh813/zee/releases/download/v0.4.18/zee-cli-v0.4.18-macos-arm64.zip"
      sha256 "68751cad1e6f38803ea943c9b389d90b10c28e5191ebd7234464a5c0dcc1cc59"
    end

    on_intel do
      url "https://github.com/kh813/zee/archive/refs/tags/v0.4.18.tar.gz"
      sha256 "1bfe41485f04751232fe4c60dde488d9abc9c2781a6c0863fbdb381309e8dbb9"
      depends_on "rust" => :build
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/kh813/zee/releases/download/v0.4.18/zee-cli-v0.4.18-linux-x64.zip"
      sha256 "5387686e54b405c658ce11edcc9ba7cb9e98b3c54da4cbb842dfc91e61ce3096"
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
