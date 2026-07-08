# Example formula for philwo's personal Homebrew tap.
#
# It is self-contained: it downloads nothing and generates a small script at
# install time. Copy it with bin/new-formula.sh <name> to start a new formula.
# A real formula usually adds `url` and `sha256` pointing at a source tarball
# instead of generating the script inline.
class HelloPhilwo < Formula
  desc "Example package for philwo's Homebrew tap"
  homepage "https://github.com/philwo/homebrew-tap"
  version "1.0.0"
  license "MIT"

  def install
    (bin/"hello-philwo").write <<~EOS
      #!/bin/bash
      echo "Hello from philwo's Homebrew tap! (#{name} #{version})"
    EOS
    chmod 0755, bin/"hello-philwo"
  end

  test do
    assert_match "Hello from philwo's Homebrew tap!", shell_output("#{bin}/hello-philwo")
  end
end
