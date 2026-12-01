# Percolation Simulation

[**Play in your browser**](https://divinex7.github.io/percolation/)

A Godot minigame about a simple question: **How many cells need to be occupied before a connected path can cross the grid?**

Built with Godot and GDScript. This repository contains the playable web export.

## How to Play

- **Set the probability** with the slider, or click the percentage to type an exact value. **Reroll** generates a new grid at the same probability. Each cell is sampled independently, so the actual number of trees can vary.
- **Show Clusters** colors connected groups and highlights the largest one in blue. **Percolates: Yes** means a cluster reaches from left to right or from top to bottom.
- **Start Random Fire** ignites one random tree. **Start Largest Fire** starts inside the largest cluster. Fire spreads only to neighbors that share an edge, never diagonally. Use `<<` and `>>` to adjust the speed from `0x` (paused) to `128x`.
- **Switch grid sizes** between 1,000, 10,000, 100,000, and 1,000,000 cells. The two largest grids use a top-down pixel view. On the smaller grids, **Use Zombies** replaces fire with infection: gray humans turn green as the infection spreads.

## Try the Threshold

Click **Threshold** to jump to approximately **59.2746%**, the site-percolation threshold for an infinite square lattice. Then reroll several times. On a finite grid, a crossing can appear below the threshold or fail to appear above it. The transition gets sharper on larger grids.

A grid can percolate even when a random fire burns only a few trees. The fire stays in the cluster where it started, which might not be the one that crosses the grid.
