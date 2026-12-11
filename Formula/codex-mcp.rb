require "json"

class CodexMcp < Formula
  desc "Expose the Codex Managed Daemon as MCP tools"
  homepage "https://github.com/Wybxc/codex-control-mcp"
  url "https://github.com/Wybxc/codex-control-mcp/archive/cd3d1f53602453603c9decdb7a3ed63feb1835b7.tar.gz"
  version "0.1.0.0"
  sha256 "ef9b133ed0586b216402873c9cfbdb5144148b40b410009943d1f7186ce95807"

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"
  uses_from_macos "zlib"

  deny_network_access!

  def cabal_target_args
    ["exe:codex-mcp", "--index-state=2026-12-10T12:00:00Z"]
  end

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-build", "--only-download", *cabal_target_args, *std_cabal_v2_args(installdir: false)
  end

  def install
    # Homebrew blocks network access here. Cabal's --offline can reject cached repository tarballs.
    system "cabal", "v2-build", *cabal_target_args, *std_cabal_v2_args(installdir: false)
    bin.install Utils.safe_popen_read("cabal", "list-bin", *cabal_target_args).strip
  end

  def caveats
    <<~EOS
      codex-mcp connects to an existing Codex Managed Daemon.
      With the Codex CLI on your PATH, check the connection with:
        codex-mcp status
    EOS
  end

  test do
    assert_equal "codex-mcp #{version}", shell_output("#{bin}/codex-mcp --version").strip
    (testpath/"ClientRequest.json").write <<~JSON
      {"oneOf":[{"type":"object","properties":{"method":{"const":"thread/list"}},"required":["method"]}]}
    JSON
    tools = JSON.parse(shell_output("#{bin}/codex-mcp schema list --schema-dir ."))
    assert_equal ["codex_thread_list"], tools.filter_map { |tool| tool["name"] if tool["exposed"] }
  end
end
