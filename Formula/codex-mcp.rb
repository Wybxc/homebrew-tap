require "json"

class CodexMcp < Formula
  desc "Expose the Codex Managed Daemon as MCP tools"
  homepage "https://github.com/Wybxc/codex-control-mcp"
  url "https://github.com/Wybxc/codex-control-mcp/archive/6ea216049c6415ae5d42b4a7a7542905d1024eb8.tar.gz"
  version "0.2.0.0"
  sha256 "3e7d29c250016f29fd380953f5602bd61eafc49848ce11e4a27b37f181320658"

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "git" => :build
  uses_from_macos "libffi"
  uses_from_macos "zlib"

  deny_network_access!

  def cabal_target_args
    ["exe:codex-mcp", "--index-state=2026-12-10T12:00:00Z"]
  end

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-build", "--only-download", *cabal_target_args, *std_cabal_v2_args(installdir: false)

    # Cabal otherwise tries to update this Git repository again during install.
    sdk_archives = Dir["dist-newstyle/src/*-mcp-server-*.tar.gz"]
    odie "Expected one Cabal source archive for mcp-server" unless sdk_archives.one?
    cp sdk_archives.first, "mcp-server.tar.gz"
    (buildpath/"cabal.project").write("packages: . mcp-server.tar.gz\n")
  end

  def install
    # Homebrew blocks network access here. Cabal's --offline can reject cached repository tarballs.
    system "cabal", "v2-build", *cabal_target_args, *std_cabal_v2_args(installdir: false)
    bin.install Utils.safe_popen_read("cabal", "list-bin", *cabal_target_args).strip
    system "strip", bin/"codex-mcp" if OS.mac?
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

    initialize = {
      jsonrpc: "2.0",
      id:      1,
      method:  "initialize",
      params:  {
        protocolVersion: "2025-11-25",
        capabilities:    {},
        clientInfo:      { name: "brew", version: "1" },
      },
    }
    response = pipe_output("#{bin}/codex-mcp serve stdio --codex /dev/null/codex", "#{initialize.to_json}\n", 0)
    instructions = JSON.parse(response).fetch("result").fetch("instructions")
    assert_match "codex_help", instructions
    assert_match "codex_turn_wait", instructions
  end
end
