cask "fusebar" do
  version "1.6.3"
  sha256 "9ad1cc45ecd5516cf35654e99af8b49a12d84cd2e4bc48056b673e21a27fc4c2"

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

  zap trash: "~/Library/Containers/com.clothpath.fusebar"
end
