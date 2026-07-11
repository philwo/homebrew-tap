# homebrew-tap

My personal Homebrew tap. GitHub repo `philwo/homebrew-tap` (public), so
`brew tap philwo/tap` maps here.

The tap is public on purpose. Homebrew is built around public taps, and Homebrew
6.x dropped its built-in support for private repos, so a private tap would need a
custom download strategy and a token on every machine. Public keeps install to two
commands with no auth.

## Layout

```
Formula/<name>.rb        one Ruby formula per package
packages/<name>/         the source for each package
bin/new-formula.sh       scaffold a new formula + source dir
bin/release.sh           publish a package's source and update its formula
dist/                    local staging for release tarballs (gitignored)
```

## Formulae

- `git-shani` — Git with a hardware-accelerated SHA-1 fast path, built from the
  [`philwo/git`](https://github.com/philwo/git) fork. Conflicts with `git`.
- `hello-philwo` — example package; see below.

## Use the tap on a machine

```
brew tap philwo/tap
brew install philwo/tap/git-shani
```

## Add or update a package

1. Scaffold it:

   ```
   bin/new-formula.sh <name>
   ```

   This creates `Formula/<name>.rb` and `packages/<name>/<name>`.
2. Put your real source in `packages/<name>/` and adjust the `install` block in
   the formula (the example does `bin.install "<name>"`).
3. Publish the source and fill in the formula's url/version/sha256:

   ```
   bin/release.sh <name> <version>
   ```

   This tars `packages/<name>`, uploads it to a release tagged `<name>-<version>`,
   and rewrites the formula.
4. Commit and push:

   ```
   git add Formula/<name>.rb packages/<name> && git commit && git push
   ```

Then `brew update && brew install philwo/tap/<name>`.

## Notes

- Formulas build from a source tarball (`url` + `sha256`). For prebuilt installs
  you could add bottles later, hosted on a GitHub release.
- Not every formula uses the `packages/` + `bin/release.sh` workflow. A formula
  can point straight at an external upstream release instead — `git-shani` builds
  from a tagged tarball of the `philwo/git` fork and has no `packages/` dir.
