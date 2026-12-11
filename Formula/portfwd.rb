class Portfwd < Formula
  desc "TCP and UDP port forwarder"
  homepage "https://github.com/Wybxc/portfwd"
  url "https://github.com/Wybxc/portfwd/archive/c18c91c7d5671895cfc45bae3015001756e3a391.tar.gz"
  version "0.1.0"
  sha256 "a33dbc42f46f28b37b3c3ccffd262fe49bc60e4c29c1762ab5c3e13e282d6bf6"
  license "Apache-2.0"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "invalid socket address", shell_output("#{bin}/portfwd --forward invalid 2>&1", 2)
  end
end
