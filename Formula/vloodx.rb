require "json"
require "open3"

class Vloodx < Formula
  desc "Native Blood physical voxel world engine for developers and AI agents (pre-alpha)"
  homepage "https://enzovezzaro.github.io/vloodx/"
  version "0.8.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/EnzoVezzaro/vloodx/releases/download/v0.8.0/vloodx-v0.8.0-macos-arm64.tar.gz"
    sha256 "d80da781e7ea757df9210d6e8ef099739b8f5f41993029a7b61dd8ee2a9d0a70"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/EnzoVezzaro/vloodx/releases/download/v0.8.0/vloodx-v0.8.0-linux-x64.tar.gz"
    sha256 "e01a193edc9534289853543ada9b8c3cae2758fd0a023a21d30d0a5c9d262051"
  end

  depends_on "python@3.13"

  def install
    # Preserve the release layout. Never invoke the upstream standalone installer,
    # auto-update scripts, agent registration or a network service.
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/vloodx", libexec/"bin/vloodx-mcp"
    (bin/"vloodx-agent").write <<~EOS
      #!/bin/bash
      export PATH="#{Formula["python@3.13"].opt_libexec}/bin:$PATH"
      exec "#{libexec}/bin/vloodx-agent" "$@"
    EOS
    chmod 0755, bin/"vloodx-agent"
    include.install_symlink libexec/"include/vloodx-sdk.h"
    library = OS.mac? ? "libvloodx.dylib" : "libvloodx.so"
    lib.install_symlink libexec/"lib"/library
  end

  def caveats
    <<~EOS
      Vloodx 0.8.0 is a native physical-world engine pre-alpha.
      No agent configuration was changed. To inspect the local MCP config:
        vloodx-agent config
      Consult the upstream docs before choosing any agent setup.
      Use Homebrew to upgrade or uninstall this copy, not vloodx-agent update.
      Native SDK: #{opt_include}/vloodx-sdk.h and #{opt_lib}/libvloodx.*
      Only Apple Silicon macOS and x86_64 Linux release binaries are packaged.
      No 120 FPS, production-stability, or universal client support claim.
    EOS
  end

  test do
    doctor = JSON.parse(shell_output("#{bin}/vloodx doctor"))
    assert_equal "0.8.0", doctor["version"]
    config = JSON.parse(shell_output("#{bin}/vloodx-agent config"))
    command = config.fetch("mcpServers").fetch("vloodx").fetch("command")
    assert_equal (libexec/"bin/vloodx-mcp").realpath, Pathname.new(command).realpath

    requests = [
      { jsonrpc: "2.0", id: 1, method: "initialize",
        params: { protocolVersion: "2024-11-05", capabilities: {},
                  clientInfo: { name: "brew-test", version: "1" } } },
      { jsonrpc: "2.0", method: "notifications/initialized" },
      { jsonrpc: "2.0", id: 2, method: "tools/list" },
      { jsonrpc: "2.0", id: 3, method: "tools/call",
        params: { name: "vloodx_world", arguments: { op: "create", width: 8, height: 8, depth: 8 } } },
    ]
    stdout, stderr, result = Open3.capture3(command, stdin_data: requests.map(&:to_json).join("\n") + "\n")
    assert result.success?, stderr
    responses = stdout.lines.map { |line| JSON.parse(line) }.to_h { |row| [row["id"], row] }
    assert_equal "0.8.0", responses.fetch(1).fetch("result").fetch("serverInfo").fetch("version")
    assert_equal 16, responses.fetch(2).fetch("result").fetch("tools").size
    assert responses.fetch(3).key?("result"), responses.fetch(3).to_json
    refute responses.fetch(3).fetch("result").fetch("isError", false)
    assert_predicate include/"vloodx-sdk.h", :file?
    assert_predicate lib/(OS.mac? ? "libvloodx.dylib" : "libvloodx.so"), :file?
  end
end
