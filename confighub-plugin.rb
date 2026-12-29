# typed: strict
# frozen_string_literal: true

# Homebrew formula for the MIT ConfigHub agent plugin binary (`confighub`).
class ConfighubPlugin < Formula
  desc "Durable operational memory, field locks, and prod holds for coding agents"
  homepage "https://confighub.github.io/helm-expt/ai-agents/"
  version "0.99.109"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-arm64.gz"
      sha256 "d759a7013164d32c6c06cd1c8dd4990abf4bb80f72b9ac220243e3d645e93279"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-amd64.gz"
      sha256 "54f86d19abcc8d1132db1e44806443b6ae0ee44a7201d03ba9c695bef16a76ec"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-arm64.gz"
      sha256 "f1cabd4f78134665242815f71ad0341d148cc6f3fc345910d92885d50862bc15"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-amd64.gz"
      sha256 "d476f008e000189c03968904a75e921c62457f159aa0ce916628edbc3facb9ab"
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
