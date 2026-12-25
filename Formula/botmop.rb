# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.20"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.20/botmop-0.3.20-aarch64-apple-darwin.tar.gz"
      sha256 "eff131304bb60535a8a5cab20295bd5480487458061803aa9552efab9c040921"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.20/botmop-0.3.20-x86_64-apple-darwin.tar.gz"
      sha256 "9efb7148f094690df5708d3cd41ccdb21b431c1310241cccce22b6ad94aaed94"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.20/botmop-0.3.20-aarch64-unknown-linux-musl.tar.gz"
      sha256 "019696c6cca131874dd0b1a6cd28c516e1f360eb222f0c456dc32e0c6de16776"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.20/botmop-0.3.20-x86_64-unknown-linux-musl.tar.gz"
      sha256 "f2d2f12560731028875c005fd097a3899585bbf3054371d9e05f279dec9530ae"
    end
  end

  head do
    url "https://github.com/czekaj/botmop.git", branch: "main"
    depends_on "rust" => :build
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "botmop"
    end
    generate_completions_from_executable(bin/"botmop", "completions")
  end

  def caveats
    <<~EOS
      Clean up finished Codex and Claude Code worktrees every hour:
        botmop on
      Before you uninstall Botmop, remove its background job:
        botmop off
    EOS
  end

  test do
    system "git", "init", "-b", "main"
    (testpath/"README.md").write "Fixture"
    system "git", "add", "README.md"
    system "git", "-c", "user.name=Fixture", "-c", "user.email=test@example.invalid", "commit", "-m", "Fixture"
    report = JSON.parse(shell_output("#{bin}/botmop scan --repo . --json"))
    assert_equal 0, report.fetch("ready_bytes")
    assert_empty report.fetch("rows")
  end
end
