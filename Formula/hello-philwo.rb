# Example formula for philwo's Homebrew tap.
#
# The source lives in packages/hello-philwo and is published as a tarball on a
# GitHub release by bin/release.sh, which also fills in the url, version, and
# sha256 below. To start a new package, run bin/new-formula.sh <name>.
class HelloPhilwo < Formula
  desc "Example package for philwo's Homebrew tap"
  homepage "https://github.com/philwo/homebrew-tap"
  url "https://github.com/philwo/homebrew-tap/releases/download/hello-philwo-1.0.0/hello-philwo-1.0.0.tar.gz"
  version "1.0.0"
  sha256 "257a4d725a65137fdccca9010b2cf840dcb6de3fd87d15074657186efaf9614a"
  license "MIT"

  def install
    bin.install "hello-philwo"
  end

  test do
    assert_match "Hello from philwo's Homebrew tap!", shell_output("#{bin}/hello-philwo")
  end
end
