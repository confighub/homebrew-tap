# typed: strict
# frozen_string_literal: true

# Homebrew formula for the MIT ConfigHub agent plugin binary (`confighub`).
class ConfighubPlugin < Formula
  desc "Durable operational memory, field locks, and prod holds for coding agents"
  homepage "https://confighub.github.io/helm-expt/ai-agents/"
  version "0.99.101"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-arm64.gz"
      sha256 "84fe99c46fe44f8c24345d9aa42710fe9f5599c0b88c923517d850cc6aef33d4"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-amd64.gz"
      sha256 "174df82eeeefc1a6e93af921c23ad95ead75b6bf217851beaa6e3bbc043d2524"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-arm64.gz"
      sha256 "65779ecd710a5d5a57a2660b30d1d4f102128859c3d751b2d07bec671612bf15"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-amd64.gz"
      sha256 "a09cda85fe8ef018ae2b9af497c6e3958bf95e341a2e6e4d67a512b24c580fa0"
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
