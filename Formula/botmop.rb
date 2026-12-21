# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.4"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.4/botmop-0.3.4-aarch64-apple-darwin.tar.gz"
      sha256 "9dab0914f89c1678b77fe2a0feeb1281cb407f08203889623a2d0325ef8a281c"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.4/botmop-0.3.4-x86_64-apple-darwin.tar.gz"
      sha256 "ff9a8856d3101c62ab499881701c8ae57946d3953640ff14e9b15dd6ef0d55e2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.4/botmop-0.3.4-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b81ef207f5249d794c28cd2d07905d334533ca0031095cd79df26b29ab6aad5b"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.4/botmop-0.3.4-x86_64-unknown-linux-musl.tar.gz"
      sha256 "d2e2e872f499eea4a07b8bcfc434dbd1d2b325c23c439cc743dd31901d607490"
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
