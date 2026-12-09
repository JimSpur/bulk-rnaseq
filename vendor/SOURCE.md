# Vendored source

## r-base64url/

- What: the R package `base64url` 1.4 by Michel Lang, unmodified CRAN source (`base64url_1.4.tar.gz`, published 2018-05-14), plus our `pixi.toml` that builds it with Pixi's `pixi-build-r` backend.
- Source: <https://cran.r-project.org/src/contrib/Archive/base64url/> (upstream: <https://github.com/mllg/base64url>).
- Check: every file listed in `r-base64url/MD5` matches its checksum (`md5 -q`, 2026-12-09). Compiled objects (`*.o`, `*.so`) are not included.
- Licence: GPL-3, as stated in `r-base64url/DESCRIPTION`; full text in `GPL-3.txt`. This folder only; the rest of the repo is MIT.
- Why: `r-targets` needs `r-base64url`, and conda-forge's only R 4.5 osx-arm64 build (`r45hbe92478_1008`) ships unbuilt source. `pixi.toml` uses this folder for osx-arm64 only; linux-64 uses the conda-forge package. See `docs/context/decisions.md` (2026-12-09).
- Remove when: conda-forge publishes a working R 4.5 osx-arm64 build. Then delete this folder, its line in `pixi.toml`, the `!vendor` line in `.dockerignore` and the `COPY vendor/` line in `containers/Dockerfile`, and re-lock.
- Note: the lock file records a hash of this folder, so any change here needs `pixi lock`, or `pixi install --locked` fails.
