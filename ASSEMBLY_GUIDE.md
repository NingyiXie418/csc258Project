# Reading the Magical Drop assembly

Open [magicaldrop.asm](magicaldrop.asm) beside this guide. Start at `main:` to follow what happens when you press Play. The long lists of numbers above it are pictures and game data. You can skip over them on your first read.

## How to read a few lines of MIPS

A **register** is a small storage slot inside the processor. Names like `$t0` and `$t1` are temporary registers that the program reuses. A **label**, such as `player_col:`, gives a name to a location in memory. In the `.data` section that location holds a value. In the `.text` section it marks an instruction the processor can jump to.

Here are four lines from `move_left`, with their spacing shortened:

```asm
lw   $t3, player_col
beq  $t3, $zero, action_done
addi $t3, $t3, -1
sw   $t3, player_col
```

1. `lw` means **load word**. It copies the saved player column into register `$t3`. A word is four bytes.
2. `beq` means **branch if equal**. If the column is already zero, jump to `action_done`. Register `$zero` always contains zero.
3. `addi` adds a fixed number. Adding −1 moves one column left.
4. `sw` means **store word**. It writes the new column back to memory so the next frame remembers where Steve is.

Other instructions you will see often:

| Instruction | How to read it in this game |
| --- | --- |
| `li`, `la`, `move` | Load a number, load the address of a label, or copy a register. `la $t0, grid` gives you the address of the first cell. `lw $t1, 0($t0)` reads the tile stored there. |
| `j`, `bne`, `blt`, `bge` | Jump unconditionally, or jump if values are unequal, less than, or greater than or equal. These instructions implement decisions and loops. |
| `jal`, `jr $ra` | Call a routine and return. `jal` saves the return address in `$ra`. A routine that makes another call saves its own return address on the **stack**, a temporary area of memory addressed through `$sp`. |
| `sll`, `srl` | Shift bits left or right. A left shift by two multiplies by four, which converts a word index to a byte offset. |
| `div`, `mflo`, `mfhi` | Divide, then read the quotient and remainder. Dividing a cell index by seven gives its row and column. |
| `syscall` | Ask the simulator for a service. This game puts the service number in `$v0`: 10 exits, 30 reads the clock, 32 sleeps, and 42 picks a random integer below a supplied limit. |

## What the data represents

The **board** and the **screen** are different sizes. The board has 7 columns and 14 rows. The screen has 64 × 128 bitmap units. At 4 × 4 pixels per unit, it displays at 256 × 512 pixels. Changing one board cell only changes a number; the drawing routines turn that number into an 8 × 8 image.

| Data in the file | What it holds |
| --- | --- |
| `grid` | 98 tile IDs, stored one row after another. Zero means empty. IDs 1–4 are spider, creeper, skeleton, and zombie. IDs 5–7 are TNT, diamond sword, and diamond pickaxe. |
| `player_col`, `held_count`, `held_color` | Steve’s column, how many tiles he carries, and their tile ID. Despite its name, `held_color` stores a tile ID rather than an RGB colour. |
| `game_mode`, `step_count`, `row_interval_ms`, `last_row_ms` | The selected mode (0 Normal, 1 Timer, 2 Items, 3 Items Timer), the number of recognized gameplay keys since the last step-based drop, the timed interval of 5,000 milliseconds, and the clock reading used to schedule the next drop. |
| `game_over`, `score`, `score_digits` | A loss flag, the numeric score, and temporary space for its printable digits. |
| `ADDR_DSPL`, `ADDR_KBRD` | Saturn’s display and keyboard addresses. Writing a colour starting at `0x10008000` paints the display. Reading at `0xffff0000` checks for a key; four bytes farther on is the key’s character code. |
| `dirt_texture`, `head_tiles`, `steve_head` | The 16 × 16 background tile, a table of 8 × 8 tile pictures in ID order, and Steve’s face. Each word is an RGB colour such as `0xff0000` for red. A −1 in a tool sprite lets the dirt show through. |
| `ui_font`, the `ui_` strings, `death_title` | Small letter shapes, menu and score text, and the separate pixel pattern for “You Died!”. |

The assembler directives describe how to lay out those values. `.word`, `.half`, and `.byte` store four, two, and one byte per value. `.space` reserves bytes. `.asciiz` stores text followed by a zero byte marking the end. `.align 2` moves the next value to a four-byte boundary.

For example, row 2, column 3 is cell `2 × 7 + 3 = 17`, counting from zero. Its address is `grid + 68` because each cell takes four bytes. The cell directly above it is 28 bytes earlier. That explains the repeated `-28` in the matching code.

## From the menu to a running game

| Find this label | What happens there |
| --- | --- |
| `main` → `start_menu_wait` | Paint the dirt, draw the menu panel and text, then wait. The number keys arrive as character codes 49 through 52. Pressing one starts a round. |
| `start_round` | Subtract 49 from the chosen key to get mode 0 through 3. The shared `new_round` entry resets the score, hand, step counter, and loss flag. Place Steve in column 3, initialize the board, and start the clock if the mode number is odd (Timer or Items Timer). |
| `initialize_grid` | `init_loop` visits all 98 cells. `init_random` fills the first 28 (four rows); the other 70 are set to zero. `init_next` advances to the next cell and `init_done` returns. |
| `random_tile` | Normal and Timer choose one of four heads equally. In either items mode, `roll_items` draws from 200 possible values. `roll_head` assigns 47 values to each head; the remaining 12 give four values to each item. Each item therefore has a 2% chance per generated tile. |
| `game_loop` → `poll_keyboard` | Each timed mode checks elapsed time first. When five seconds have passed it advances the board. Otherwise the game checks the keyboard. Normal and Items go straight to the keyboard. |
| `move_left`, `move_right`, `grab_input`, `throw_input` | Dispatch the four gameplay keys. Movement stays within columns 0–6. Grab and throw call their own routines. |
| `pause_game` → `pause_wait` | Draw PAUSED over the board and wait for another `p`. Each timed mode saves elapsed time in `$s0` and adjusts `last_row_ms` on resume. Pausing bypasses the step counter. |
| `action_done` | In Normal and Items, count the recognized key even if the move was blocked. At ten, reset the counter and advance one row. Each timed mode skips this counter. |
| `redraw_game` → `sleep_frame` | If the loss flag is set, jump to the end screen. Otherwise paint the background, board, player, hand and score in that order. Sleep for 100 milliseconds before checking again. Idle passes can go straight to sleep. |

## Grabbing, throwing, and scoring

**Grabbing — `grab_bubbles`.** Starting at row 12, `grab_find` searches upward in Steve’s column. `grab_search_next` skips empty cells. If the hand is empty, `grab_first` remembers the first tile’s ID. If Steve already carries heads, the exposed tile must match his hand. `grab_collect` clears each matching cell, increases the held count, and checks the cell immediately above. A gap or a different ID ends that run. Utilities are picked up individually. `grab_done` returns to the input handler.

**Placing a throw — `throw_bubbles`.** An empty hand returns immediately. `throw_find` searches upward from row 12. `throw_found` picks the space below the lowest tile, while `throw_empty_column` picks row 0. `throw_check_space` sends tools to their special effects. For ordinary heads it checks whether the entire stack fits above the losing row. If it fits, `throw_place_loop` writes the stack into the grid and `throw_finish` empties the hand. If it does not fit, `throw_clear_hand` adds the held count to the score and empties the hand before writing any tiles to the grid.

**Checking a match — `throw_count_run`.** Start at the last head placed and walk upward one cell at a time, counting identical IDs. `throw_check_run` compares the count with three. If it qualifies, add the count to the score and let `throw_clear_run` erase exactly those cells. `throw_done` returns. For example, throwing one spider onto two spiders places the third spider, counts three, awards three points, and clears all three cells.

**Using an item.** Each item chooses a rectangle of board cells. All three use the same clearing routine.

| Entry point | Rectangle it chooses |
| --- | --- |
| `throw_tnt` | Three rows by three columns, centered where the TNT would land. The clearing loop clips the blast at the board edges. |
| `throw_pickaxe` → `pickaxe_row` | All seven columns of the first occupied row the pickaxe hits in the target column. If that column is empty, it selects row 0. |
| `throw_sword` | Rows 0–12 of Steve’s column. This reaches occupied cells even across gaps. |

`utility_clear` empties the hand and begins the point count at one for the consumed item. `utility_row` and `utility_col` visit the rectangle. Each occupied cell is erased and adds one point. `utility_next_col` and `utility_next_row` advance the loops. `utility_finish` adds the total to the score. The remaining tiles stay where they are, and an item caught in a blast does not activate a second effect.

## How the board advances and the round ends

`advance_rows` begins at the last cell. `advance_shift_loop` copies each cell from the row above it. Copying from bottom to top matters: the source row is still intact when it is needed. `advance_new_row` and `advance_random_loop` then fill the seven cells at the top.

`check_after_shift` and `check_bottom_row` inspect the seven cells in row 13. Any occupied cell there triggers `trigger_game_over`, which sets the loss flag. `advance_done` returns to the caller. On the next redraw, `end_screen` paints “You Died!”, the final score, and the menu choices. `end_screen_wait` accepts `r` for a fresh board in the same mode (`new_round`), `m` to go back to `main` or `q` to call `quit_game`. The start and end menus share `wait_for_key`, which sleeps briefly between checks until `menu_key_ready` can return a character.

## How the drawing routines work

| Routine | What it puts on screen |
| --- | --- |
| `draw_background` | `dirt_tile_band`, `dirt_scanline`, `dirt_repeat_row`, and `dirt_pixel` repeat the dirt texture four times across and eight times down. Painting it first also erases old player positions. |
| `draw_grid` | `draw_cell_loop` visits board cells, skipping empty ones. For each tile it finds the screen position and its picture at `head_tiles + ID × 256`. Each picture takes 256 bytes because it has 8 × 8 colours of four bytes each. `next_cell` advances the loop. |
| `draw_head` | `head_row` and `head_pixel` copy an 8 × 8 picture onto the screen. `head_pixel_done` advances past each pixel, including transparent ones. The caller supplies both the picture and the destination, so the same code draws a head or a tool. |
| `draw_player`, `draw_held_bubbles` | Draw Steve below his selected column. If he carries something, `held_count_loop` paints a white bar, one unit per held tile (up to 56). `held_face` and `held_face_positioned` place the carried sprite beside him, switching sides at the right edge. `held_draw_done` handles an empty hand. |
| `draw_panel`, `draw_text` | `panel_pixel` fills a dark strip behind the text. `text_character` looks up each letter in the font; `text_row`, `text_pixel`, and `text_advance` check its 15 bits to paint a 3 × 5 letter. A zero byte ends the string at `text_done`. |
| `draw_death_title` | `death_title_row`, `death_title_byte`, `death_title_pixel`, and `death_title_next` read the special title pattern one bit at a time. The end screen calls this routine twice: first for the offset shadow, then for the white letters. |
| `draw_score` | Draws “SCORE” and turns the numeric score into text. `score_digit` divides by ten repeatedly. For 42, the remainders are 2 and then 4. Writing them into `score_digits` from right to left produces “42”, which `draw_text` can display. |

The embedded Minecraft artwork comes from Mojang’s Java Edition 1.12.2 textures. The dirt, faces, tools, and death-title lettering were adapted for Saturn’s bitmap display. [Texture archive](https://github.com/InventivetalentDev/minecraft-assets/tree/1.12.2/assets/minecraft/textures)
