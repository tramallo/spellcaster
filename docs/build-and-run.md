# Build and run

How to set up the project, run it, export it and test it.

## Requirements

- Godot 4.7 (standard build, GDScript only, no .NET needed).
- No add-ons or plugins.

## Setup

1. Clone the repository.
2. Open Godot, choose **Import**, and select `project.godot` at the repository root.
3. The first import generates the `.godot/` cache folder and imports the assets. This can take a while because of the animation files.

## Run

- Press **F5** (Run Project) to start the main scene, `src/World/main.tscn`.
- Press **F6** (Run Current Scene) to run only the scene open in the editor.

The game starts with the inventory open. Press Escape to close it, and click the game view to capture the mouse ("Click to play" shows while the mouse is free). With the mouse captured, hold the left mouse button to cast and charge a spell, and press the right mouse button to release it. Press Escape again to free the mouse and open the inventory. In the browser, Escape can't capture the mouse (browsers only lock the pointer from a click), and the browser frees the mouse itself on Escape, so the game opens the inventory when it sees the mouse freed.

## Export

`export_presets.cfg` has one preset, **Web**, which exports to `build/web/index.html`. Thread support is off, so the build runs on hosts that don't send cross-origin isolation headers, such as GitHub Pages. `build/` is ignored by git.

To export locally, install the Godot 4.7 web export templates (**Editor > Manage Export Templates**), then use **Project > Export** or run:

```
godot --headless --export-release "Web" build/web/index.html
```

## Web deploy

Every push to `main` builds the Web preset and publishes it to GitHub Pages, at https://tramallo.github.io/spellcaster/. The workflow is `.github/workflows/deploy-web.yml`. It downloads Godot 4.7.2 and its single-threaded web templates, caches them, imports the project headless, exports, and deploys with the official Pages actions. Each deploy renames `index.pck` to `index-<commit>.pck` so browsers can't keep running a cached older build, and shows `build <commit>` in the page's bottom-right corner so you can tell which build is loaded. It can also be run by hand from the Actions tab (**Deploy web build to GitHub Pages > Run workflow**).

The repository's Pages source must be set to **GitHub Actions** (**Settings > Pages > Build and deployment > Source**).

## Tests

No automated tests are set up yet.
