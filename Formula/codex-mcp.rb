require "json"

class CodexMcp < Formula
  desc "Expose the Codex Managed Daemon as MCP tools"
  homepage "https://github.com/Wybxc/codex-control-mcp"
  url "https://github.com/Wybxc/codex-control-mcp/archive/4cb4d63ee6c65831d6e359cb9f910d463cbb04da.tar.gz"
  version "0.3.0.2"
  sha256 "c65772236ac55ee0db656958c8be1e2894c36cfc0eeeea0fa6b00a132abd8e81"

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

    event_state = testpath/"events"
    event_state.mkpath
    event_state.chmod(0700)
    event_command = "#{bin}/codex-mcp serve stdio --codex /dev/null/codex --private-events-state #{event_state}"
    event_response = JSON.parse(pipe_output(event_command, "#{initialize.to_json}\n", 0))
    assert_equal({}, event_response.dig("result", "capabilities", "events"))
  end
end
