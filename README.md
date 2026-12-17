# Percolation Simulation

[**Play in your browser**](https://divinex7.github.io/percolation/)

More projects on [Divine Labs](https://divine-labs.link/).

A Godot minigame about a simple question: **How many cells need to be occupied before a connected path can cross the grid?**

Built with Godot and GDScript. The editable Godot project is on `main`; the browser build is served from `gh-pages`.

## Run and Edit Locally

1. Clone or download this repository.
2. Import `project.godot` in Godot 4.6 (developed with 4.6.2).
3. Press `F5` to play. Edit scenes or GDScript in the Godot editor and run again to test your changes.

To build a browser version, install the matching Godot export templates, create `build/web/`, then use **Project > Export > Web** to export `build/web/index.html`. Local changes do not affect the public game link.

## How to Play

- **Set the probability** with the slider, or click the percentage to type an exact value. **Reroll** generates a new grid at the same probability. Each cell is sampled independently, so the actual number of trees can vary.
- **Show Clusters** colors connected groups and highlights the largest one in blue. **Percolates: Yes** means a cluster reaches from left to right or from top to bottom.
- **Start Random Fire** ignites one random tree. **Start Largest Fire** starts inside the largest cluster. Fire spreads only to neighbors that share an edge, never diagonally. Use `<<` and `>>` to adjust the speed from `0x` (paused) to `128x`.
- **Switch grid sizes** between 1,000, 10,000, 100,000, and 1,000,000 cells. The two largest grids use a top-down pixel view. On the smaller grids, **Use Zombies** replaces fire with infection: gray humans turn green as the infection spreads.

## Try the Threshold

Click **Threshold** to jump to approximately **59.2746%**, the site-percolation threshold for an infinite square lattice. Then reroll several times. On a finite grid, a crossing can appear below the threshold or fail to appear above it. The transition gets sharper on larger grids.

A grid can percolate even when a random fire burns only a few trees. The fire stays in the cluster where it started, which might not be the one that crosses the grid.

## License

The original project code is available under the [MIT License](LICENSE).

The tree model is separately licensed. See [Asset Credits](ASSET_CREDITS.md).
