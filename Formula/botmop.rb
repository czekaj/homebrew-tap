# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.2.7"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.7/botmop-0.2.7-aarch64-apple-darwin.tar.gz"
      sha256 "f65975e59e6361af553a64114ebec456c4c21c8680db7c230dff6f53df4d6437"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.7/botmop-0.2.7-x86_64-apple-darwin.tar.gz"
      sha256 "3a4588a4b79b294b0528a9f132bf147ff6c98e1ee9cf544dd237a1f6c2df6072"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.7/botmop-0.2.7-aarch64-unknown-linux-musl.tar.gz"
      sha256 "6b11882b51d16866db72424afdccc23245e4697c32eb39dc95b9c91b1784fd73"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.7/botmop-0.2.7-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a9060480f2f212a518149f2754d3e31b026422ffba0590c8a583ed27f328b755"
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
