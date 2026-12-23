require "json"

class Irodorikit < Formula
  desc "Native Japanese speech synthesis for Apple Silicon"
  homepage "https://github.com/Wybxc/IrodoriKit"
  url "https://github.com/Wybxc/IrodoriKit/releases/download/v0.4.0/IrodoriKit-0.4.0-macos-arm64.tar.gz"
  sha256 "41b4d47b30ad3de11f629b1bfa4139b57256f6022fced2f903cdb316f010c664"
  license all_of: ["MIT", "Apache-2.0"]

  depends_on arch: :arm64
  depends_on macos: :sequoia

  deny_network_access!

  def install
    # Keep both commands beside their shared Metal library and resource bundles.
    libexec.install "bin", "LICENSES", "NOTICE", "Package.resolved", "README.txt"
    bin.install_symlink libexec/"bin/irodori", libexec/"bin/irodori-mcp"
  end

  test do
    assert_predicate libexec/"bin/mlx.metallib", :file?
    info = JSON.parse(shell_output("#{bin}/irodori info --models #{testpath}"))
    assert_empty info.fetch("models")
    assert_nil info.fetch("default_model_id")
    service = info.fetch("service")
    assert_equal 48_000, service.fetch("sampleRate")
    assert_nil service.fetch("loaded_model_id")
    assert_equal version.to_s, shell_output("#{bin}/irodori --version").strip
    assert_equal version.to_s, shell_output("#{bin}/irodori-mcp --version").strip
  end
end
