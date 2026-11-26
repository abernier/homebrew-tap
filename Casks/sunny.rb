# Sunny: https://github.com/abernier/sunny
#   brew install --cask abernier/tap/sunny
# The full name (tap/cask) taps this repository and trusts the cask in one go; Homebrew refuses
# to load a cask from an untrusted tap by its short name. The release workflow of abernier/sunny
# bumps version and sha256 here after each tag, and never replaces the assets of a published
# release, so the pinned sha256 stays valid.
cask "sunny" do
  version "0.1.1"
  sha256 "8180ef4bbb6976a9f8135038f49eef0c03f29279e8fe4cc8db9126f6e2f02690"

  url "https://github.com/abernier/sunny/releases/download/v#{version}/Sunny-arm64.dmg"
  name "Sunny"
  desc "Menu bar app that pushes an XDR display past its SDR brightness cap"
  homepage "https://abernier.github.io/sunny/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  app "Sunny.app"

  # The app is signed ad hoc, not notarised: without this, Gatekeeper refuses to open
  # the copy Homebrew downloaded (it carries the quarantine attribute).
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/Sunny.app"],
        must_succeed: false
  end

  # The boost helper runs detached from the app; stop it so the display goes back to normal.
  uninstall quit:   "com.abernier.sunny",
            script: {
              executable:   "/usr/bin/pkill",
              args:         ["-x", "luminosity-boost"],
              must_succeed: false,
            }

  # ~/.local/state/luminosity-percent is shared with the `luminosity` shell command: kept.
  zap trash: [
    "~/Library/Application Support/Sunny",
    "~/Library/Caches/com.abernier.sunny",
    "~/Library/HTTPStorages/com.abernier.sunny",
    "~/Library/Preferences/com.abernier.sunny.plist",
    "~/Library/Saved Application State/com.abernier.sunny.savedState",
  ]
end
