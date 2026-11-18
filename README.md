# Magical Drop

## Modes

| Menu key | Mode | When a new row appears |
| --- | --- | --- |
| `1` | Normal | After every 10 presses of `a`, `d`, `s`, or `w`. |
| `2` | Counting | Every 5 seconds, even when you stand still. |
| `3` | Items | Every 10 key presses, as in Normal mode. Items can also appear on the board. |

## Keyboard controls

Press `1`, `2`, or `3` on the home screen to start the corresponding mode. Use lowercase letters during play.

| Key | Action |
| --- | --- |
| `a` / `d` | Move one column left / right. |
| `s` | Grab the lowest head and any identical heads directly above it. You can add more of the same kind to your hand. Items are picked up one at a time. |
| `w` | Throw everything in your hand up the current column. Throwing an item activates it. |
| `r` | Return to the mode menu from the “You Died!” screen. |
| `q` | Quit from the menu, during play, or after game over. |

In Normal and Items modes, each press of `a`, `d`, `s`, or `w` counts toward the next row, even if the action has no effect.

## Items

In Items mode, each tile on the starting board and in each new row is chosen independently. It has a **6% chance of being an item** (2% each for TNT, sword, and pickaxe) and a **94% chance of being a head** (23.5% for each of the four heads). A seven-tile row has about a **35% chance** of containing at least one item.

- **TNT** clears a 3×3 area centered where it lands.
- **Diamond sword** clears every block in the column you throw it into.
- **Diamond pickaxe** clears the row of the first block it hits. If the column is empty, it clears the top row.

## Scoring

Each round starts at zero. Throwing heads to form a vertical run of three or more identical heads earns **1 point per head cleared**. A run of four earns 4 points. Moving or grabbing earns no points. A throw that leaves only a pair also earns no points.

If the column has too little room for the whole stack, pressing `w` clears all the heads in your hand and awards one point per head. For example, throwing three heads into two open spaces earns 3 points and leaves both spaces open.

Using an item earns **1 point for the item itself**, plus **1 point for each occupied cell it clears**. Empty cells earn nothing. For example, a sword that clears four blocks from a column earns 5 points. The score appears at the bottom during play and on the “You Died!” screen at the end.
