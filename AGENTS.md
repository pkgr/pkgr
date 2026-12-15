# AGENTS.md

## Buildpack references

- Buildpack release references in `data/buildpacks/*` may be mutable branches.
- The `Buildpacks` workflow runs `script/bump-buildpack` weekly and opens one pull request per buildpack with a newer release. Change references with that script, never by hand in a single file.
- Ruby and Python come from the pkgr forks, one `v<upstream>-<n>` branch per upstream release, produced by each fork's `Sync Upstream` workflow. Push compatible fixes to the pinned branch instead of creating a new reference for every fix.
- A fork branch is only eligible when it calls `/opt/pkgr/buildcurl/fetch`; the script refuses the others.
- Update every target file together when changing a buildpack reference.
- Confirm reference changes with `rg 'heroku-buildpack-python' data/buildpacks`.
- The Node buildpack pin only moves to a release whose inventory contains modern Node `24.13.0` and legacy Node `16.18.1`; the script checks it.
- Run `bundle exec rspec spec/script` after changing the script.

## Image publishing

- Each target is defined by `images/<dist>/<version>/Dockerfile`, which installs the distribution build dependencies. `images/targets` lists them and drives every workflow matrix.
- `images/Dockerfile.template` adds pkgr on top of a target through the `base` build context. Build with `TARGET=<target> docker buildx bake -f images/docker-bake.hcl --load`.
- Image builds must not depend on a hosted compiler. `images/buildcurl/toolchain` compiles the Ruby that runs pkgr and installs pkgr from the build context.
- The publish workflow runs automatically for `master`, `feature/*`, and `fix/*`. Use `workflow_dispatch` for other branches.
- Commit-addressed image tags use `<target-version>-<commit-sha>`, such as `24.04-<sha>`.
- Publish exact commit tags for every successful matrix run. Promote the complete `master` alias set only after every target succeeds and the run SHA is still the current `master` head.
- Push an image only after `images/smoke-test` passes on it.
- Log in to the registry after the build and the smoke test, never before, and give `packages: write` only to the jobs that push.
- Let `pkgr/action` E2Es resolve `master` once to an exact published image commit. Use the manual SHA override while testing unpublished cross-repository changes.
- A newer push to a branch cancels the image builds of an older one: only the latest commit of a burst is published, and a superseded commit has no commit-addressed images. Pin `pkgr_version` to a commit whose Publish run completed.
- Keep promotion globally queued and never cancellable, so promotions neither interleave nor stop halfway.
- Before landing publication queue or promotion changes, drain every active Publish run created from the old workflow. Never rerun a pre-promotion `master` run after cutover because it can bypass the queue and overwrite mutable aliases.

## Toolchain recipes

- `/opt/pkgr/buildcurl/compile` must emit a prefix-relative gzip archive containing `compile.log`.
- Reject unknown recipes, invalid inputs, and target mismatches in the compiler.
- Recipes are self-contained. A recipe that needs another one runs its script directly; recipes never make compiler requests of their own.
- Source `/etc/profile.local` before recipes so target-provided tools such as Rust are available.
- Recipes install under `DESTDIR`, never into the prefix itself, so a runtime can be compiled in the container that is packaging the application.
- `/opt/pkgr/buildcurl/fetch` is what the buildpacks call in place of `curl`. It takes the same curl arguments, compiles the recipe in the container, and keeps the archive in `/pkgr/toolchains`.
- The SQLite recipe builds one pinned version and must reject every other one. It is static, and exists only for Python's `sqlite3` module. Update the pin in the `sqlite` and `python` recipes together.

## Validation

Run these checks for image and recipe changes:

```bash
bundle exec rspec spec/images/buildcurl_spec.rb
shellcheck images/targets images/smoke-test images/buildcurl/compile images/buildcurl/fetch images/buildcurl/toolchain images/buildcurl/recipes/*
bash -n images/buildcurl/compile images/buildcurl/fetch images/buildcurl/toolchain images/buildcurl/recipes/*
git diff --check
```

Then build and exercise at least one affected target:

```bash
TARGET=sles:15 TAG=pkgr-local/sles:15 docker buildx bake -f images/docker-bake.hcl --load
images/smoke-test pkgr-local/sles:15
```
