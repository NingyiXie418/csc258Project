################# CSC258 Assembly Final Project ###################
# This file contains our implementation of Magical Drop.
#
# Student 1: Ningyi Xie, 1010030636
# Student 2: Name, Student Number (if applicable)
#
# We assert that the code submitted here is entirely our own 
# creation, and will indicate otherwise when it is not.
#
######################## Bitmap Display Configuration ########################
# - Unit width in pixels:       8
# - Unit height in pixels:      8
# - Display width in pixels:    256
# - Display height in pixels:   512
# - Base Address for Display:   0x10008000 ($gp)

##############################################################################

    .data
##############################################################################
# Immutable Data
##############################################################################
# The address of the bitmap display. Don't forget to connect it!
ADDR_DSPL:
    .word 0x10008000
# The address of the keyboard. Don't forget to connect it!
ADDR_KBRD:
    .word 0xffff0000

##############################################################################
# Mutable Data
##############################################################################
# Game grid: 14 rows x 7 columns
# 0 = empty
# 1 = red
# 2 = green
# 3 = blue
# 4 = yellow

grid:
    .space 392

# Player's starting column (0 to 6)
player_col:
    .word 3

# Number of collected bubbles
held_count:
    .word 0

# Colour of collected bubbles
held_color:
    .word 0
    
# Count valid key presses for row advancement
key_count:
    .word 0

# Game status
# 0 = playing
# 1 = game over
game_over:
    .word 0

##############################################################################
# Code
##############################################################################
	.text
	.globl main

    # Run the game.
    

main:
    # Initialize the game
    jal initialize_grid

    # Draw the initial grid
    jal draw_grid


game_loop:
    # Stop game updates after Game Over
    lw $t0, game_over
    bne $t0, $zero, game_over_loop

    # 1a. Check if key has been pressed
    # 1b. Check which key has been pressed
    # Check keyboard status
    lw $t0, ADDR_KBRD
    lw $t1, 0($t0)

    # No key pressed
    beq $t1, $zero, input_done

    # Read ASCII key
    lw $t2, 4($t0)

    # A = 97, D = 100
    # beq $t2, 97, move_left
    # beq $t2, 100, move_right
    # beq $t2, 115, grab_input
    # j input_done

    # Count recognized game keys
    # A = 97, D = 100, S = 115, W = 119
    beq $t2, 97, count_valid_key
    beq $t2, 100, count_valid_key
    beq $t2, 115, count_valid_key
    beq $t2, 119, count_valid_key
    j input_done
    

count_valid_key:
    # Increase key counter by 1
    lw $t3, key_count
    addi $t3, $t3, 1
    sw $t3, key_count

    # Perform the corresponding action
    beq $t2, 97, move_left
    beq $t2, 100, move_right
    beq $t2, 115, grab_input
    beq $t2, 119, throw_input
    j input_done


move_left:
    lw $t3, player_col
    beq $t3, $zero, input_done
    addi $t3, $t3, -1
    sw $t3, player_col
    j input_done

grab_input:
    jal grab_bubbles
    j input_done

throw_input:
    jal throw_bubbles
    j input_done

move_right:
    lw $t3, player_col
    li $t4, 6
    bge $t3, $t4, input_done
    addi $t3, $t3, 1
    sw $t3, player_col
    j input_done

input_done:

    # 2a. Check for collisions
    # 2b. Update locations (capsules)
    
    # Advance grid every 10 valid key presses
    lw $t0, key_count
    blt $t0, 10, skip_row_advance

    # Reset counter before advancing
    sw $zero, key_count

    jal advance_rows

skip_row_advance:

    # 3. Draw the screen
    jal draw_grid
    jal clear_player_area
    jal draw_player
    jal draw_held_bubbles

    # 4. Sleep for 100 milliseconds
    li $v0, 32
    li $a0, 100
    syscall

    # 5. Go back to Step 1
    j game_loop
   
# Initialize the 7x14 game grid.
# First 4 rows contain random bubbles.
# Remaining 10 rows are empty.

initialize_grid:
    la $t0, grid
    li $t1, 0

init_loop:
    bge $t1, 98, init_done

    # First 28 cells represent the top 4 rows.
    blt $t1, 28, init_random

    # Set remaining cells to empty.
    sw $zero, 0($t0)
    j init_next

init_random:
    # Random integer from 0 to 3.
    li $v0, 42
    li $a0, 0
    li $a1, 4
    syscall

    # Convert to bubble colours 1 to 4.
    addi $t2, $a0, 1
    sw $t2, 0($t0)

init_next:
    addi $t0, $t0, 4
    addi $t1, $t1, 1
    j init_loop

init_done:
    jr $ra

# Draw the 7x14 grid.
# Each bubble occupies a 4x4 bitmap unit square.
# The grid starts at x=2, y=1.

draw_grid:
    la $t0, grid
    li $t1, 0              # Cell index

draw_cell_loop:
    bge $t1, 98, draw_grid_done

    lw $t2, 0($t0)         # Bubble colour ID

    # Convert colour ID to RGB
    li $t3, 0x000000      # Empty = black
    beq $t2, 1, color_red
    beq $t2, 2, color_green
    beq $t2, 3, color_blue
    beq $t2, 4, color_yellow
    j color_ready

color_red:
    li $t3, 0xff4444
    j color_ready

color_green:
    li $t3, 0x33cc66
    j color_ready

color_blue:
    li $t3, 0x4488ff
    j color_ready

color_yellow:
    li $t3, 0xffdd33

color_ready:
    # Convert cell index into row and column
    li $t4, 7
    div $t1, $t4
    mflo $t5               # Row = index / 7
    mfhi $t6               # Column = index % 7

    # Starting position of the cell
    sll $t6, $t6, 2       # Column * 4
    addi $t6, $t6, 2      # Left margin

    sll $t5, $t5, 2       # Row * 4
    addi $t5, $t5, 1      # Top margin

    # Draw a 4x4 square
    li $t7, 0             # dy

draw_row:
    bge $t7, 4, draw_cell_done
    li $t8, 0             # dx

draw_pixel:
    bge $t8, 4, draw_next_row

    add $t9, $t5, $t7     # y
    sll $t9, $t9, 5       # y * 32

    add $v1, $t6, $t8     # x
    add $t9, $t9, $v1     # y*32 + x
    sll $t9, $t9, 2       # Byte offset

    lw $v1, ADDR_DSPL
    add $t9, $t9, $v1
    sw $t3, 0($t9)

    addi $t8, $t8, 1
    j draw_pixel

draw_next_row:
    addi $t7, $t7, 1
    j draw_row

draw_cell_done:
    addi $t0, $t0, 4
    addi $t1, $t1, 1
    j draw_cell_loop

draw_grid_done:
    jr $ra


# Draw the player character.
# Player position depends on player_col.
# Bitmap width = 32 units.

draw_player:
    # Calculate player's horizontal position
    lw $t0, player_col
    sll $t0, $t0, 2
    addi $t0, $t0, 3

    # Starting row
    li $t1, 59

    # Load display base address
    lw $t2, ADDR_DSPL

    # Draw head: 3x2, purple
    li $t3, 0x8452c9
    li $t4, 0

player_head_row:
    bge $t4, 2, player_body_start
    li $t5, 0

player_head_col:
    bge $t5, 3, player_head_next

    add $t6, $t1, $t4
    sll $t6, $t6, 5

    add $t7, $t0, $t5
    add $t6, $t6, $t7
    sll $t6, $t6, 2
    add $t6, $t6, $t2

    sw $t3, 0($t6)

    addi $t5, $t5, 1
    j player_head_col

player_head_next:
    addi $t4, $t4, 1
    j player_head_row

player_body_start:
    # Draw body: 3x2, cyan
    li $t3, 0x42c9ff
    li $t4, 2

player_body_row:
    bge $t4, 4, player_done
    li $t5, 0

player_body_col:
    bge $t5, 3, player_body_next

    add $t6, $t1, $t4
    sll $t6, $t6, 5

    add $t7, $t0, $t5
    add $t6, $t6, $t7
    sll $t6, $t6, 2
    add $t6, $t6, $t2

    sw $t3, 0($t6)

    addi $t5, $t5, 1
    j player_body_col

player_body_next:
    addi $t4, $t4, 1
    j player_body_row

player_done:
    jr $ra

# Clear the previous player position.
# Clear rows 59 to 62 across all 32 columns.

clear_player_area:
    lw $t0, ADDR_DSPL

    # Starting row = 59
    li $t1, 57
    sll $t1, $t1, 7
    add $t0, $t0, $t1

    # 4 rows x 32 columns = 128 units
    li $t2, 224

clear_player_loop:
    beq $t2, $zero, clear_player_done

    sw $zero, 0($t0)
    addi $t0, $t0, 4
    addi $t2, $t2, -1
    j clear_player_loop

clear_player_done:
    jr $ra


# Draw held bubble colour and count.
# Bubble indicator: above the player.
# Count indicator: bottom row.

draw_held_bubbles:
    lw $t0, held_count
    beq $t0, $zero, held_draw_done
    
    # Convert held colour ID into RGB
    lw $t1, held_color

    li $t2, 0xff4444
    beq $t1, 1, held_color_ready

    li $t2, 0x33cc66
    beq $t1, 2, held_color_ready

    li $t2, 0x4488ff
    beq $t1, 3, held_color_ready

    li $t2, 0xffdd33
    beq $t1, 4, held_color_ready

    j held_draw_done

held_color_ready:
    # Get the player's horizontal position
    lw $t3, player_col
    sll $t3, $t3, 2
    addi $t3, $t3, 3

    lw $t4, ADDR_DSPL

    # Draw 3x2 indicator at rows 57 and 58
    li $t5, 57

held_row_loop:
    bge $t5, 59, held_count_start

    li $t6, 0

held_col_loop:
    bge $t6, 3, held_next_row

    # Offset = (row * 32 + x) * 4
    sll $t7, $t5, 5
    add $t8, $t3, $t6
    add $t7, $t7, $t8
    sll $t7, $t7, 2
    add $t7, $t7, $t4

    sw $t2, 0($t7)

    addi $t6, $t6, 1
    j held_col_loop

held_next_row:
    addi $t5, $t5, 1
    j held_row_loop

held_count_start:
    # Show count using coloured units
    # along the bottom row, starting at x=2
    # Display at most 28 units
    li $t5, 0

held_count_loop:
    bge $t5, $t0, held_draw_done
    bge $t5, 28, held_draw_done

    # Row 63, column = 2 + index
    li $t6, 63
    sll $t6, $t6, 5
    addi $t7, $t5, 2
    add $t6, $t6, $t7
    sll $t6, $t6, 2
    add $t6, $t6, $t4

    sw $t2, 0($t6)

    addi $t5, $t5, 1
    j held_count_loop

held_draw_done:
    jr $ra

# Grab consecutive same-coloured bubbles
# from the bottom of the player's column.

grab_bubbles:
    # Cannot grab another colour while holding bubbles
    lw $t0, held_count
    bne $t0, $zero, grab_done

    lw $t1, player_col
    la $t2, grid

    # Start from row 12.
    # Row 13 is reserved for the player.
    li $t3, 12

grab_find:
    bltz $t3, grab_done

    # Address = grid + (row * 7 + column) * 4
    li $t4, 7
    mul $t5, $t3, $t4
    add $t5, $t5, $t1
    sll $t5, $t5, 2
    add $t6, $t2, $t5

    lw $t7, 0($t6)

    # Skip empty cells while searching upward
    beq $t7, $zero, grab_search_next

    # First bubble determines the colour
    sw $t7, held_color

grab_collect:
    lw $t8, held_color
    bne $t7, $t8, grab_done

    sw $zero, 0($t6)

    lw $t9, held_count
    addi $t9, $t9, 1
    sw $t9, held_count

    addi $t3, $t3, -1
    bltz $t3, grab_done

    # Check bubble immediately above
    li $t4, 7
    mul $t5, $t3, $t4
    add $t5, $t5, $t1
    sll $t5, $t5, 2
    add $t6, $t2, $t5
    lw $t7, 0($t6)

    j grab_collect

grab_search_next:
    addi $t3, $t3, -1
    j grab_find

grab_done:
    jr $ra

# Advance the grid by one row.
# Shift existing rows downward.
# Generate a new random top row.

advance_rows:
    la $t0, grid
    
    # Check the bottom row before shifting
    la $t0, grid

    # Row 13 starts at index 91
    li $t1, 91

check_bottom_row:
    bge $t1, 98, bottom_row_safe

    sll $t2, $t1, 2
    add $t3, $t0, $t2
    lw $t4, 0($t3)

    bne $t4, $zero, trigger_game_over

    addi $t1, $t1, 1
    j check_bottom_row

trigger_game_over:
    li $t5, 1
    sw $t5, game_over
    jr $ra

bottom_row_safe:

    # Start from the last cell (index 97)
    li $t1, 97

advance_shift_loop:
    # Stop when reaching the first row
    blt $t1, 7, advance_new_row

    # Copy from the cell one row above
    addi $t2, $t1, -7
    sll $t3, $t2, 2
    add $t4, $t0, $t3
    lw $t5, 0($t4)

    # Store in current cell
    sll $t6, $t1, 2
    add $t7, $t0, $t6
    sw $t5, 0($t7)

    addi $t1, $t1, -1
    j advance_shift_loop

advance_new_row:
    # Generate seven random bubbles
    li $t1, 0

advance_random_loop:
    bge $t1, 7, advance_done

    li $v0, 42
    li $a0, 0
    li $a1, 4
    syscall

    addi $t2, $a0, 1

    # Store random colour into row 0
    sll $t3, $t1, 2
    add $t4, $t0, $t3
    sw $t2, 0($t4)

    addi $t1, $t1, 1
    j advance_random_loop

advance_done:
    jr $ra

# Game Over state
# Keep the final screen visible.
game_over_loop:
    li $v0, 32
    li $a0, 100
    syscall

    j game_over_loop

# Throw all held bubbles into the player's column.
# Place them below the lowest existing bubble.
# Row 13 is left unused by throwing.

throw_bubbles:
    # Check whether the player holds bubbles
    lw $t0, held_count
    beq $t0, $zero, throw_done

    # Load current column and grid address
    lw $t1, player_col
    la $t2, grid

    # Search upward from row 12
    li $t3, 12

throw_find:
    bltz $t3, throw_empty_column

    # Calculate address of grid[row][column]
    li $t4, 7
    mul $t5, $t3, $t4
    add $t5, $t5, $t1
    sll $t5, $t5, 2
    add $t6, $t2, $t5

    lw $t7, 0($t6)

    # Found the lowest occupied cell
    bne $t7, $zero, throw_found

    addi $t3, $t3, -1
    j throw_find

throw_empty_column:
    # No bubbles: place the first one at row 0
    li $t3, 0
    j throw_check_space

throw_found:
    # Place below the existing bubble
    addi $t3, $t3, 1

throw_check_space:
    # Ensure all held bubbles fit in rows 0 to 12
    add $t4, $t3, $t0
    bgt $t4, 13, throw_done

    # Load held bubble colour
    lw $t8, held_color

throw_place_loop:
    beq $t0, $zero, throw_finish

    # Calculate target cell address
    li $t4, 7
    mul $t5, $t3, $t4
    add $t5, $t5, $t1
    sll $t5, $t5, 2
    add $t6, $t2, $t5

    # Place bubble
    sw $t8, 0($t6)

    # Move to the next row
    addi $t3, $t3, 1
    addi $t0, $t0, -1
    j throw_place_loop

throw_finish:
    # Clear held bubble state
    sw $zero, held_count
    sw $zero, held_color

throw_done:
    jr $ra






