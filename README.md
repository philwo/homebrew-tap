# homebrew-tap

My personal Homebrew tap. GitHub repo `philwo/homebrew-tap` (private), so
`brew tap philwo/tap` maps here.

## Layout

```
Formula/<name>.rb     one Ruby formula per package
bin/new-formula.sh    scaffold a new formula from the example
```

## Use the tap on a machine

The repo is private, so tap it with the SSH remote. `brew` then clones with your
existing SSH key and no token is needed:

```
brew tap philwo/tap git@github.com:philwo/homebrew-tap.git
brew install philwo/tap/hello-philwo
```

If a formula ever needs to download from a private GitHub repo (a private release
tarball, say), set a token for that:

```
export HOMEBREW_GITHUB_API_TOKEN="$(gh auth token)"
```

## Add a formula

```
bin/new-formula.sh <name>     # copies the example to Formula/<name>.rb
# edit Formula/<name>.rb
git add Formula/<name>.rb && git commit && git push
```

Then `brew update && brew install philwo/tap/<name>`.

## Notes

- The `hello-philwo` example generates its script inline so it needs no download.
  Real formulas usually add `url` + `sha256` for a source tarball, or ship a
  bottle (prebuilt binary) hosted on a GitHub release.
