class ZeeCli < Formula
  desc "Lightweight, modern, and lightning-fast terminal text editor built in Rust"
  homepage "https://github.com/kh813/zee"
  version "0.3.10"

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/kh813/zee/releases/download/v0.3.10/zee-cli-v0.3.10-linux-x64.zip"
      sha256 "abe8393a39afbbae0f5b66b716441561e4c2028278ffef04148b14bf41a740f8"

      def install
        bin.install "zee-cli-v0.3.10-linux-x64/zee"
      end
    end
  end

  test do
    system "#{bin}/zee", "--version"
  end
end
