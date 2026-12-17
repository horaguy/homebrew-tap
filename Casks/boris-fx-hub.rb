cask "boris-fx-hub" do
  version "2.0.22"
  sha256 "6aa585f704fe6ee7baf36b8b6efa32b8e804485f67e31de58960bbda226eab94"

  # The free trial page offers "Boris FX Hub Launcher", a small app that only
  # downloads and runs this versioned pkg, so the pkg is used here directly.
  url "https://borisfxdownloads.com/borisfx/store/suitemanager/installers/BorisFXHub-#{version}-mac.zip"
  name "Boris FX Hub"
  desc "Installer and license manager for Boris FX products"
  homepage "https://borisfx.com/"

  # The same catalog the launcher reads to find the latest Hub installer.
  livecheck do
    url "https://borisfx.com/api/1/downloads"
    strategy :json do |json|
      json.select { |item| item["product_name"] == "Boris FX Hub" && item["platform"] == "Mac 64-Bit" }
          .map { |item| item["version"] }
    end
  end

  auto_updates true
  depends_on :macos

  pkg "BorisFXHub-#{version}-mac.pkg"

  # The pkg also installs Boris FX Direct and the Boris FX License Tool.
  # Other Boris FX products rely on them too, but Hub's own uninstaller
  # removes them along with Hub, so this does the same.
  uninstall launchctl: [
              "com.borisfx.bfxdhelper",
              "com.borisfx.helper",
            ],
            quit:      [
              "com.borisfx.bfxd",
              "com.borisfx.hub",
            ],
            pkgutil:   [
              "com.borisfx.bfx-license-tool.pkg",
              "com.borisfx.bfxd.pkg",
              "com.borisfx.hub.pkg",
            ],
            delete:    [
              # The postinstall script adds a custom folder icon and the helper
              # writes a log here; neither is tracked by the pkg receipt.
              "/Applications/BorisFX/Boris FX Hub",
              "/Library/Application Support/BorisFX/Boris FX Hub",
            ],
            rmdir:     [
              "/Applications/BorisFX",
              "/Library/Application Support/BorisFX",
            ]

  # The postinstall script also copies the Poppins and Golos Text fonts into
  # ~/Library/Fonts. They are left alone, as the user may use them elsewhere.
  zap trash: [
        "~/Library/Application Support/BorisFX/Boris FX Hub Installer",
        "~/Library/Application Support/BorisFX/Boris FX Hub",
        "~/Library/Application Support/BorisFX/Uninstall Boris FX Hub",
        "~/Library/Preferences/com.borisfx.hub.plist",
      ],
      rmdir: "~/Library/Application Support/BorisFX"
end
