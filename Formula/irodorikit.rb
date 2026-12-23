require "json"

class Irodorikit < Formula
  desc "Native Japanese speech synthesis for Apple Silicon"
  homepage "https://github.com/Wybxc/IrodoriKit"
  url "https://github.com/Wybxc/IrodoriKit/releases/download/v0.3.0/IrodoriKit-0.3.0-macos-arm64.tar.gz"
  sha256 "5c6633c00f67e7cbec0aae8c2fd0fa84d65a51c92b5e4d3916703ba14706cb60"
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
    assert_equal 48_000, info.fetch("sampleRate")
    refute info.fetch("loaded")
    assert_equal version.to_s, shell_output("#{bin}/irodori-mcp --version").strip
  end
end
