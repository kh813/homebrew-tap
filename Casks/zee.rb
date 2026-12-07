cask "zee" do
  version "0.4.19"
  sha256 "05e768aa286bf1c864716ee6d71fab2c1e22e3a511907f41d2a2d52695ac93f8"

  url "https://github.com/kh813/zee/releases/download/v#{version}/zee-v#{version}-macos-arm64.zip"
  name "zee"
  desc "Lightweight, modern, and lightning-fast text editor built in Rust (Desktop GUI)"
  homepage "https://github.com/kh813/zee"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64

  app "Zee.app"
  binary "#{appdir}/Zee.app/Contents/MacOS/zeeg", target: "zeeg"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Zee.app"], must_succeed: false
    run "/usr/bin/codesign", args: ["--force", "--deep", "--sign", "-", "{{appdir}}/Zee.app"], must_succeed: false
  end

  uninstall quit: "dev.hiroshi.zeeg"

  zap trash: [
    "~/.config/zee",
    "~/Library/Application Support/zee",
    "~/Library/Saved Application State/dev.hiroshi.zeeg.savedState",
  ]
end
