# typed: strict
# frozen_string_literal: true

# Homebrew formula for the MIT ConfigHub agent plugin binary (`confighub`).
class ConfighubPlugin < Formula
  desc "Durable configuration memory, field locks, and prod holds for coding agents"
  homepage "https://confighub.github.io/helm-expt/ai-agents/"
  version "0.99.66"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-arm64.gz"
      sha256 "3b7e2b1b1e22c475e08b0b4146c3bae5cf7a836f20646d3cefc40d39ad053d19"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-darwin-amd64.gz"
      sha256 "591b964772a96d4fd9acf3587f94f52c5db7a73b0e4beafe591391ba88e505ff"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-arm64.gz"
      sha256 "cad3c3aa4a7202fb96c73ae5186fedce15c185d76de2ae3bf6e95f3201271025"
    else
      url "https://github.com/confighubai/confighub-mini-plugin/releases/download/v#{version}/confighub-linux-amd64.gz"
      sha256 "6b9759e25ca135cf15fa0cc81c7731485c33121163cfbdfee3ab7d2efbd14da2"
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

  test do
    assert_match "v#{version}", shell_output("#{bin}/confighub --version")
    assert_match "cub agent", shell_output("#{bin}/confighub agent --help")
    assert_match "cub env", shell_output("#{bin}/confighub env --help")
  end
end
