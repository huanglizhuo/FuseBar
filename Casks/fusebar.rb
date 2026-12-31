cask "fusebar" do
  version "1.7.0"
  sha256 "31163dfa1a69624ff436b45ab288602a285b415d31510951745b12f473043dd3"

  url "https://github.com/huanglizhuo/FuseBar/releases/download/v#{version}/FuseBar-#{version}-macOS.zip"
  name "FuseBar"
  desc "Menu bar ring for system status, app switching, sound and Keep Awake"
  homepage "https://fusebar.clothpath.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "FuseBar.app"

  uninstall quit: "com.clothpath.fusebar"

  zap trash: [
    "~/Library/Containers/com.clothpath.fusebar",
    "~/Library/Preferences/com.clothpath.fusebar.plist",
  ]
end
