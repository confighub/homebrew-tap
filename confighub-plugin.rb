# typed: strict
# frozen_string_literal: true

# Homebrew formula for the MIT ConfigHub agent plugin binary (`confighub`).
class ConfighubPlugin < Formula
  desc "Durable configuration memory, field locks, and prod holds for coding agents"
  homepage "https://confighub.github.io/helm-expt/ai-agents/"
  version "0.99.85"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-arm64.gz"
      sha256 "d60ced028bdb6a507f35268595aa9e85577f0eebf97e2e7b684b06d4f7774680"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-amd64.gz"
      sha256 "333cd8f443433fb49a920436fec8213e10449e70b0f0ed1070f83dc4ec88d2e4"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-arm64.gz"
      sha256 "0c21de44038a3fb8a5dae7d4aca7c51bd46d41f0f75ee20988e2a3f48517e06e"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-amd64.gz"
      sha256 "c93618abd7c261c56815540a68ee8fd295f7532e86719f982ce0646129a20ea5"
    end
  end

  def install
    bin_src = Dir["confighub-*"].reject { |f| f.end_with?(".gz") }.first
    if bin_src.nil?
      gz = Dir["confighub-*.gz"].first
      odie "missing confighub binary in release asset" if gz.nil?
      system "gunzip", "-f", gz
      bin_src = gz.delete_suffix(".gz")
    end
    bin.install bin_src => "confighub"
  end

  def caveats
    <<~EOS
      Installed standalone binary `confighub` (never overwrites a real `cub` binary).
      - Already use `cub` CLI? Install natively instead:
          cub plugin install confighubai/confighub-mini-plugin
      - Want to type `cub agent ...` without `cub` installed yet? Run:
          confighub local shim
        (safely symlinks ~/.local/bin/cub -> confighub only when no real `cub` exists on PATH)
    EOS
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/confighub --version")
    assert_match "cub agent", shell_output("#{bin}/confighub agent --help")
    assert_match "cub env", shell_output("#{bin}/confighub env --help")
  end
end
