# typed: strict
# frozen_string_literal: true

# Homebrew formula for the MIT ConfigHub agent plugin binary (`confighub`).
class ConfighubPlugin < Formula
  desc "Durable operational memory, field locks, and prod holds for coding agents"
  homepage "https://confighub.github.io/helm-expt/ai-agents/"
  version "0.99.96"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-arm64.gz"
      sha256 "de1d9ce47f5ceecccac3530524e3ee2bed65760070522a50268ce041dd7214f8"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-amd64.gz"
      sha256 "46234faf98a4636c66dd8b73346f7224ccf5e7064cfa70811ffa33bd2dc97dee"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-arm64.gz"
      sha256 "6f8081b0f67ef45d96990575f6208ad0d49a8c1b39d06109e9a30434e287cc0a"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-amd64.gz"
      sha256 "ae8a3c4d5f08b9662bd71b5174c304ed8f702fd4060f0d6e6a0835b6578489da"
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
          confighub agent setup
        (safely symlinks ~/.local/bin/cub -> confighub only when no real `cub` exists on PATH)
    EOS
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/confighub --version")
    assert_match "cub agent", shell_output("#{bin}/confighub agent --help")
    assert_match "cub env", shell_output("#{bin}/confighub env --help")
  end
end
