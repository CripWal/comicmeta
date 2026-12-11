# Showcase assets

Animated terminal recordings of the ComicMeta UI. Each file is a self-contained
SVG with a CSS animation: it plays in a browser and in GitHub READMEs without
JavaScript, and its text stays selectable.

These assets require `termframe --cast`, which is not part of upstream
termframe yet ([pamburus/termframe#580](https://github.com/pamburus/termframe/issues/580)).
They are rendered with the prepared fork:

| | |
| --- | --- |
| Repository | <https://github.com/CripWal/termframe> |
| Branch | `feat/cast-upstream` |
| Commit | `7b0cc7d4aa33df4f1e5af71b2422f7b36b618a91` |
| Version | `0.11.2-alpha.2` |
| Base | upstream `main` at `b116102` (v0.11.1+6) |

Install the pinned renderer:

```sh
CARGO_NET_GIT_FETCH_WITH_CLI=true cargo install --locked \
  --git https://github.com/CripWal/termframe \
  --rev 7b0cc7d4aa33df4f1e5af71b2422f7b36b618a91 \
  termframe
```

Alternatively, build from a clone:

```sh
git clone https://github.com/CripWal/termframe
cd termframe
git checkout 7b0cc7d4aa33df4f1e5af71b2422f7b36b618a91
cargo install --locked --path .
```

**Access:** the renderer repository is currently private and is not part of the
public ComicMeta repository. Installing it requires access to
`CripWal/termframe`. The published SVGs and the recordings in this directory are
public; only regeneration requires the renderer. Rendering is deterministic for
a given renderer, recording and option set.

## Recordings

`recordings/*.cast` are asciicast v2 files. They are self-contained: replaying
them does not need the original library, a demo directory, or ComicMeta itself.

They were sanitized before being committed: demo filesystem paths were rewritten
to `/private/srv`, and the recordings were checked for credentials, tokens,
email addresses, IP addresses, home-directory paths, and private data. None were
found.

| Recording | Published asset | Status |
| --- | --- | --- |
| `browse.cast` | `browse.svg` | Regenerates byte-for-byte |
| `menu.cast` | `menu.svg` | Regenerates byte-for-byte |
| `review.cast` | `review.svg` | Earlier take; the published asset came from a later recording that was not recovered |
| `review-convert.cast` | `review-convert.svg` | Earlier take; source recording not recovered |
| `settings.cast` | `settings.svg` | Earlier take; source recording not recovered |
| (not recovered) | `browse-cover.svg` | Published asset retained; source recording not recovered |

**Reproducibility summary: 2 of 6 published animations are verified
byte-for-byte. 3 use recovered earlier recordings and render different valid
animations; their published files are retained. 1 has no recovered recording.**
Do not read a passing `--check` as validation of all six.

The published `review.svg`, `review-convert.svg`, `settings.svg` and
`browse-cover.svg` are kept unchanged because the later recordings that produced
them were not recovered. The recovered recordings render valid animations, but
they are not the inputs for those files; do not overwrite the published assets
with them.

`browse.svg` and `menu.svg` were re-rendered with the pinned renderer so they
match the documented workflow. Compared with the original files they have
unique element IDs, a reduced-motion fallback and byte-identical raster output
for the application screens.

## Regeneration

```sh
./docs/showcase/render.sh            # render into build/showcase
./docs/showcase/render.sh --check    # render and verify reproducibility
./docs/showcase/render.sh --output DIR
```

`TERMFRAME_BIN=/path/to/termframe` selects a specific binary. The script renders
each recording with:

```sh
termframe --cast docs/showcase/recordings/browse.cast \
  -o build/showcase/browse.svg \
  --window-style macos \
  --theme everblush \
  --title comicmeta \
  --mode light \
  --max-idle 2500
```

`--mode light` and `--max-idle 2500` are part of the published look. The default
`--frame-interval 80` is used.

## Validation

`render.sh` checks that every output is well-formed XML, that element IDs are
unique across all frames, and that `browse.svg` and `menu.svg` are byte-identical
to the published assets. `--check` exits non-zero when those two differ.

Visual validation was done by rasterizing `menu.svg` with WebKit: the old and
new files produce pixel-identical output for the same frame. Application frames
in `browse.svg` have identical text and colors; only the block-character wordmark
is emitted as paths instead of text, which rasterizes identically.

## Updating the renderer

1. Change the commit in the installation command and in this file.
2. Install the new renderer.
3. Run `render.sh --check`.
4. If `browse.svg` or `menu.svg` change, compare the rendered output before
   updating the published assets.
5. Update the pinned commit in this file.

## Recovery on a new machine

1. Install Rust; the renderer repository pins its toolchain.
2. Install the pinned renderer (above).
3. Clone ComicMeta.
4. Run `./docs/showcase/render.sh --check`.

No Desktop directory, local binary, temporary fixture, or prior AI conversation
is required.
