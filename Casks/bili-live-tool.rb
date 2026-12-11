cask "bili-live-tool" do
  version :latest
  sha256 :no_check

  url "https://github.com/Wybxc/bili-live-tool/releases/download/nightly/bili-live-tool-aarch64-macos.dmg"
  name "Bili Live Tool"
  desc "Bilibili live streaming assistant for obtaining stream URLs and keys"
  homepage "https://github.com/Wybxc/bili-live-tool"

  depends_on arch: :arm64
  depends_on :macos

  app "Bili Live Tool.app"
end
