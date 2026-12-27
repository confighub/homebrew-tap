# typed: strict
# frozen_string_literal: true

# Homebrew formula for the MIT ConfigHub agent plugin binary (`confighub`).
class ConfighubPlugin < Formula
  desc "Durable operational memory, field locks, and prod holds for coding agents"
  homepage "https://confighub.github.io/helm-expt/ai-agents/"
  version "0.99.104"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-arm64.gz"
      sha256 "7224eb75655ddd3bd71bd8b0be88d93e6626dba10a997e8fad9ed59fdc38d749"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-amd64.gz"
      sha256 "d0376f9643e8dde835f2afeddb6ef1325c91b2b53de33fdd393d62c6ba305923"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-arm64.gz"
      sha256 "c1a022502c2dcd4bf13fb46ef8747b9502cc11500a8a3c14f51016c20bdfadac"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-amd64.gz"
      sha256 "1a05bb1d26a46dd706369b138198b54f5eabd778d80f705dffd899a1869476be"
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
