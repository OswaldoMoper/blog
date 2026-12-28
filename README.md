# Oswaldo Moper Blog

A minimal static site built with **Lucid**, **Nix flakes**, and **Haskell**.
This project is my personal website and a playground for experimenting with clean, type‑safe web development.

A generator (`static-gen`) renders pure Lucid templates and Markdown pages to plain HTML, published on
**GitHub Pages** at [oswaldomoper.com](https://oswaldomoper.com).

## ✨ Features

- 🎨 Pages and layout written in **Lucid**, no template files
- 📝 Markdown content (`content/pages/`) rendered with **cmark‑gfm**
- 🧭 Navbar built from the content pages; an external link can stay hidden until its site answers
- 📦 Reproducible builds with **Nix flakes**
- 🌐 Deployed to **GitHub Pages** via **GitHub Actions + Nix**

## 💡 Why Lucid?

- Type‑checked HTML without Template Haskell
- Explicit HTML structure
- No quasi‑quoters or hidden magic
- More control over layout and rendering

## 🛠 Tech Stack

- **Haskell** and **Lucid** for HTML rendering
- **cmark-gfm** for Markdown content rendering
- **Nix flakes** and **haskell-flake** for a pinned GHC, Cabal and toolchain
- **Bootstrap 3.3.7** for styling
- **GitHub Actions + GitHub Pages** for deployment

## 📁 Project Structure

```text
├── .github/workflows/deploy.yml   # CI: build the site with Nix, deploy to Pages
├── config/                        # favicon.ico, robots.txt
├── content/pages/                 # Markdown content (YAML front-matter + body)
├── gen/
│   ├── Content.hs                 # Markdown + front-matter parsing
│   └── Main.hs                    # writes the whole site to disk
├── src/
│   ├── LucidTemplates/            # home page
│   └── StaticGen/                 # layout: navbar, page body, footer
├── static/css/
├── test/                          # generator tests, run before the site builds
├── blog.cabal
├── flake.lock
└── flake.nix
```

## 🚧 Development

Open the dev shell with direnv (`direnv allow`) or with:

```sh
nix develop
```

It includes `cabal`, `haskell-language-server`, `hlint` and `stylish-haskell`.

Preview the site while editing:

```sh
nix run .#dev
```

It serves the generated site at `http://localhost:3001` (`BLOG_PORT` changes the port) and regenerates it whenever a
source, page or stylesheet changes; reload the browser to see the result. If a change does not compile, the previous
version stays up and the error shows in the terminal. Nothing is deleted: a renamed or removed page stays in
`dist-newstyle/dev-site` until that directory is deleted.

The CV's PDF is printed only by `nix build .#static-site`, so its download button has nothing to fetch under `nix run .#dev`.

## 🌐 Building the site

`static-gen` writes the home page, every Markdown page under `content/pages/`, the CSS and favicon, plus a
`CNAME`, `robots.txt` and `404.html`.

Content lives in `content/pages/*.md` with a small YAML front-matter:

```markdown
---
title: "Work with me"
description: "Senior Haskell / Nix engineer…"
slug: about
---

# Markdown body…
```

Build it:

```sh
# local iteration — writes ./_site
nix run .#gen

# hermetic, reproducible build (what CI uses)
nix build .#static-site
```

Preview locally (absolute asset paths need a server rooted at the output):

```sh
nix run nixpkgs#python3 -- -m http.server 8080 --directory _site
```

### CI deployment

On every push to `master`, [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml)
builds `.#static-site` with Nix and publishes it with the official Pages actions
(`upload-pages-artifact` + `deploy-pages`). Philosophy: **thin YAML, fat flake** —
all build logic lives in `flake.nix` (`packages.static-site`), the workflow only
orchestrates.

## 📄 Credits and Licenses

This project includes code derived from [YesodWeb/Yesod](https://github.com/yesodweb/yesod), which is licensed under the [MIT License](https://github.com/yesodweb/yesod/blob/master/LICENSE).
Additional modifications and original code in this repository are licensed under the [BSD 3-Clause License](./LICENSE).

## 👤 About

I’m Oswaldo Moper — Haskell and Nix enthusiast, speaker, and open‑source contributor.
This blog is where I share about functional programming, reproducible systems, and software design.
