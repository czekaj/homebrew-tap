# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.10"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.10/botmop-0.3.10-aarch64-apple-darwin.tar.gz"
      sha256 "a6b9f6b4a4b16ab96bb443a5b8c71831bec5eb45b54244b8e2ede070d15797c4"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.10/botmop-0.3.10-x86_64-apple-darwin.tar.gz"
      sha256 "75c89e056427de04d9dc2417439fdf6ecb1f91021fd6ca97587ef0421165c7f8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.10/botmop-0.3.10-aarch64-unknown-linux-musl.tar.gz"
      sha256 "7cf4eeddf916317572888a919c42014169af4186c377f589144a90075731a50a"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.10/botmop-0.3.10-x86_64-unknown-linux-musl.tar.gz"
      sha256 "bc76b873a6ecdbc14b428a98b4487e12a2ec77a2351bdae43e5a8d78e4c66f24"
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
