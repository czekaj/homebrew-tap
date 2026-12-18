# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.2.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.2/botmop-0.2.2-aarch64-apple-darwin.tar.gz"
      sha256 "4c7f2a968b7986843c10b49afa3402666e8e17d48bd2671cd346df47087926f9"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.2/botmop-0.2.2-x86_64-apple-darwin.tar.gz"
      sha256 "a03b2e397ac62e79d8ad2735ec921465c16a68245a2e6340ce9828ccf66bbc14"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.2/botmop-0.2.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "1b7ed8e57629fdc329cfa2e53c98d3eaf62cd85d32a7294593f27ae7662a6e0d"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.2/botmop-0.2.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "04690f3a3fceaf80a743b746366fe953543b06a75b3483ac32fe48aa258e6c0d"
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
