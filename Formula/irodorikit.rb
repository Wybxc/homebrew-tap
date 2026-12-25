require "json"

class Irodorikit < Formula
  desc "Native Japanese speech synthesis for Apple Silicon"
  homepage "https://github.com/Wybxc/IrodoriKit"
  url "https://github.com/Wybxc/IrodoriKit/releases/download/v0.7.0/IrodoriKit-0.7.0-macos-arm64.tar.gz"
  sha256 "13b9584da23f995fee16bc16827f1d760af6a3cbd01ddce45ea86aedfb568f5f"
  license all_of: ["MIT", "Apache-2.0"]

  depends_on arch: :arm64
  depends_on macos: :sequoia

  resource "standard-decoder" do
    url "https://huggingface.co/wybxc/IrodoriKit-DACVAE-CoreML/resolve/0ed67ce21be674eafa3cc05812bfc2d24c05b090/archives/standard-macos.tar.gz"
    sha256 "c4b53a2507c6b91896abad684957558c41be47bbb721e9b4bc4b06340b30bf4d"
  end

  deny_network_access!

  def install
    # Keep both commands beside their shared Metal library and resource bundles.
    libexec.install "bin", "LICENSES", "NOTICE", "Package.resolved", "README.txt"
    decoder = libexec/"assets/decoder"
    resource("standard-decoder").stage do
      decoder.install "manifest.json", "standard", "NOTICE", "LICENSES"
    end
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
    assert_equal "bundled", service.fetch("decoder_source")
    assert_equal "1.0.0", service.fetch("decoder_version")
    fingerprint = "5943b27548806bd1a75f21bdb3377fb3edfd1b5ad05fd0f77600a69af7017433"
    assert_equal fingerprint, service.fetch("decoder_fingerprint")
    refute_path_exists testpath/"Library/Application Support/IrodoriKit/assets"
    assert_equal version.to_s, shell_output("#{bin}/irodori --version").strip
    assert_equal version.to_s, shell_output("#{bin}/irodori-mcp --version").strip
  end
end
