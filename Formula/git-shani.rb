class GitShani < Formula
  desc "Git with hardware-accelerated SHA-1 collision detection (sha1dc fast path)"
  homepage "https://github.com/philwo/git"
  url "https://github.com/philwo/git/archive/refs/tags/v2.55.0-shani2.tar.gz"
  version "2.55.0-shani2"
  sha256 "e4794475078a373481b975f772fc5e7c38a045511cdfd9ef0786c6eca7dc51ac"
  license "GPL-2.0-only"

  depends_on "pcre2"

  conflicts_with "git", because: "both install git binaries"

  # Prebuilt man pages; the fork does not change any documentation.
  resource "man" do
    url "https://mirrors.edge.kernel.org/pub/software/scm/git/git-manpages-2.55.0.tar.xz"
    sha256 "a32d432f80df46a14a05d1104c72d5a13fe27e9feba9aa0f017e54131db6b982"
  end

  def install
    # GitHub archive tarballs carry no 'version' file; write one so the
    # binary self-identifies with the package version.
    (buildpath/"version").write "2.55.0.shani2\n"

    # APPLE_SHA256 uses CommonCrypto's hardware SHA-256 (git's default
    # is plain C); DC_SHA1_UNSAFE reuses sha1dc with collision detection
    # disabled for non-cryptographic checksums, which rides the hardware
    # fast path. Neither needs OpenSSL.
    args = %W[
      prefix=#{prefix}
      APPLE_SHA256=1
      DC_SHA1_UNSAFE=1
      INSTALL_SYMLINKS=1
      NO_GETTEXT=1
      NO_RUST=1
      USE_LIBPCRE2=1
      LIBPCREDIR=#{formula_opt_prefix("pcre2")}
      V=1
    ]
    system "make", *args, "install"

    resource("man").stage do
      man.install Dir["man*"]
    end

    bash_completion.install "contrib/completion/git-completion.bash" => "git"
    zsh_completion.install "contrib/completion/git-completion.zsh" => "_git"
    (share/"git-core").install "contrib/completion/git-prompt.sh"
  end

  test do
    system bin/"git", "init"
    %w[haunted house].each { |f| touch testpath/f }
    system bin/"git", "add", "haunted", "house"
    system bin/"git", "config", "user.name", "A U Thor"
    system bin/"git", "config", "user.email", "author@example.com"
    system bin/"git", "commit", "-a", "-m", "Initial Commit"
    assert_equal "haunted\nhouse", shell_output("#{bin}/git ls-files").strip
  end
end
