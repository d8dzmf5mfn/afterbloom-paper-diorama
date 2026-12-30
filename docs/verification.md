# Build and verify the distribution

Run these commands in a clean copy of the repository with Python 3.10 or later. The two tools use only the standard library. They do not fetch dependencies or publish files. Use an empty `dist/` directory so old builds cannot be mistaken for current ones.

```sh
python3 -B tools/package.py
python3 -B tools/check_packages.py dist --legacy
```

Open `dist/README.md` for a local index. Share a skill as its entire ZIP. In a project checkout, the corresponding folder under `skills/` can also be copied directly.

## What the builder writes

| Output | Contents |
| --- | --- |
| `afterbloom-paper-{art,terrain,ui,construction,music}.zip` | Five separate ZIPs. Each has one named folder with a landing README, SKILL.md, agent metadata, local references and a checksum file. |
| `PaperTown.zip` | Self-contained example. Unpack and follow [the game guide](../examples/PaperTown/README.md). |
| `Afterbloom-Paper-Kit.zip` | [Kit instructions](kit/README.md), the five skill folders, one identical copy of the example and a combined manifest. |
| `Paper-Kit.sha256` | SHA-256 values of the seven new ZIPs. |
| `afterbloom-paper-diorama-{en,ja,ko,zh-CN}.zip` and `Tidepost.zip` | The five existing local builds. The four translations share a single legacy ID. |
| `SHA256SUMS` | Original seven entries, including the two separately hosted [classic terrain packs](classic/README.md). |

`tools/paper_kit.py` lists the allowed module files. Each example asset must match the corresponding entry in Paper Town’s source inventory. If a mirror changes, check [its origin](../examples/PaperTown/SOURCES.md) before changing the asset or inventory. The kit’s README rewrites source links to point into its own folders. Every new ZIP uses sorted paths, a fixed timestamp and DEFLATE level 9. Archive bytes may vary between compressor versions. Compare decoded assets and file manifests when changing toolchains.

The [v1.2.0 tracked download checksum file](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/SHA256SUMS) is the same seven-entry list as `dist/Paper-Kit.sha256`. Save it as `Paper-Kit.sha256` to run the checker below. In a source build, `dist/SHA256SUMS` remains the separate legacy list.

## Check without a checkout

Copy just the seven new ZIPs, `Paper-Kit.sha256` and [check_packages.py](../tools/check_packages.py) into an empty folder. From that folder run the following command.

```sh
python3 -B check_packages.py .
```

The checker verifies the ZIP hashes, names and CRCs, extracts into temporary directories, checks all internal manifests, resolves local Markdown links and compares the skill and example files against the combined kit. It also checks the skill IDs, required metadata and text-only music contents. With `--legacy`, keep the generated classic ZIPs, `README.md` and `SHA256SUMS` alongside the seven new ZIPs. The two external Atlas archives are checked only when supplied. A checksum can detect local changes. It does not authenticate a publisher.

## Check the game separately

Open the extracted `PaperTown/` folder or the kit’s `examples/PaperTown/`. Run the following commands there with the official Godot 4.7.2 desktop build.

```sh
python3 -B tools/verify.py
godot --headless --path godot --import
godot --headless --path godot --script res://tests/run.gd
godot --path godot
```

Try **G**, **Z** and **L**. Inspect the door, street, bank and construction hint at 1280 × 720. [BUILD.md](../examples/PaperTown/BUILD.md) covers the optional Lua 5.4.7, Python 3.12.14, Pillow 13.0.0 and FFmpeg 7.1.5 workflows. None is needed to play in the editor.

## Limits

The reference Linux build used stock Godot 4.7.2 Forward+ with software Vulkan. Its 283 headless checks, 305 still-capture checks and 739 replay checks include overlapping assertions. The film uses a fixed 12 fps timeline. These results do not measure live frame rate or certify the visuals on other drivers. Native Aseprite, hardware GPUs, exported binaries, host discovery in different agent clients and non-English game UI remain unverified. The classic examples retain their separate Godot 4.8 instructions.

The new archives include English instructions and selected 2D technical samples. No music recordings, private gameplay, production world, account or remote server is required.


## Licenses

The following paths identify the software and visual material covered by this release. Each scope also applies to the identical files in the corresponding v1.2.0 ZIPs. The five skill folders are `skills/afterbloom-paper-art/`, `skills/afterbloom-paper-terrain/`, `skills/afterbloom-paper-ui/`, `skills/afterbloom-paper-construction/` and `skills/afterbloom-paper-music/`.

| License | Files covered |
| --- | --- |
| MIT | `tools/package.py`, `tools/paper_kit.py` and `tools/check_packages.py`. Under `examples/PaperTown/`, all `.py`, `.lua`, `.gd`, `.gdshader`, `.godot` and `.tscn` files. In the five skill folders, `agents/openai.yaml` and the `.gd` and `.gdshader` files in `assets/`. |
| CC BY 4.0 | Under `examples/PaperTown/` and the five skill folders, the selected `.aseprite` masters, `.png` images and maps, `.gpl` palettes, `ui_pixel_font_*.json` glyph metrics and `proof/PaperTown.mp4`. |

The selected artwork and media are © 2026 Banana / Afterbloom Project, licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). You may share and adapt them, including commercially. Give appropriate credit, retain the supplied notices, link to the license and indicate any changes. Do not imply endorsement.

Example credit for an adaptation

> [Afterbloom Paper Diorama v1.2.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/main) by Banana / Afterbloom Project, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes include a recoloured roof.

Describe your actual changes or omit the last sentence for an unchanged copy.

These grants cover only the specified release files. They grant no trademark rights and do not cover the private game, other prototypes, soundtrack, third-party work or unrelated files. Existing release archives retain their own terms. This release does not relicense the legacy skill, bank, Tidepost or shared Terrain Atlas packs as a whole. The text-only music guide includes no music rights.

<details>
<summary>Full MIT notice for the software listed above</summary>

```text
MIT License

Copyright (c) 2026 Banana / Afterbloom Project

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

</details>
