################# CSC258 Assembly Final Project ###################
# This file contains our implementation of Magical Drop.
#
# Student 1: Ningyi Xie 1010030636
# Student 2: Yujie Zeng, 1009321020
#
# We assert that the code submitted here is entirely our own 
# creation, and will indicate otherwise when it is not.
#
######################## Bitmap Display Configuration ########################
# - Unit width in pixels:       1
# - Unit height in pixels:      1
# - Display width in pixels:    64
# - Display height in pixels:   128
# - Base Address for Display:   0x10008000 ($gp)
##############################################################################

.data
ADDR_DSPL:
    .word 0x10008000
ADDR_KBRD:
    .word 0xffff0000

# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/blocks/dirt.png
dirt_texture:
    .word 0xb9855c, 0x966c4a, 0x966c4a, 0x79553a, 0x79553a, 0xb9855c, 0x966c4a, 0x966c4a, 0x79553a, 0x79553a, 0x593d29, 0x79553a, 0x79553a, 0xb9855c, 0x79553a, 0xb9855c
    .word 0x79553a, 0x966c4a, 0x593d29, 0x79553a, 0x79553a, 0x966c4a, 0x878787, 0x593d29, 0x79553a, 0xb9855c, 0x966c4a, 0x79553a, 0xb9855c, 0x966c4a, 0x593d29, 0x593d29
    .word 0xb9855c, 0x79553a, 0x79553a, 0x593d29, 0xb9855c, 0x79553a, 0x79553a, 0x79553a, 0xb9855c, 0x79553a, 0x79553a, 0x79553a, 0x593d29, 0x593d29, 0xb9855c, 0x79553a
    .word 0x966c4a, 0x6c6c6c, 0xb9855c, 0x79553a, 0x966c4a, 0x593d29, 0x79553a, 0xb9855c, 0x966c4a, 0x966c4a, 0x79553a, 0x966c4a, 0x79553a, 0xb9855c, 0x966c4a, 0x79553a
    .word 0x966c4a, 0x79553a, 0x966c4a, 0xb9855c, 0x593d29, 0x966c4a, 0x79553a, 0x79553a, 0x966c4a, 0x593d29, 0x79553a, 0x6c6c6c, 0x79553a, 0x966c4a, 0x593d29, 0x79553a
    .word 0x79553a, 0x593d29, 0x966c4a, 0x966c4a, 0x79553a, 0x966c4a, 0x593d29, 0x593d29, 0x593d29, 0x79553a, 0x79553a, 0x593d29, 0x79553a, 0x79553a, 0x79553a, 0xb9855c
    .word 0xb9855c, 0x79553a, 0x79553a, 0x79553a, 0x878787, 0x79553a, 0x79553a, 0xb9855c, 0xb9855c, 0x79553a, 0xb9855c, 0xb9855c, 0x79553a, 0x966c4a, 0x79553a, 0x966c4a
    .word 0x79553a, 0x79553a, 0xb9855c, 0xb9855c, 0x966c4a, 0x966c4a, 0x79553a, 0x79553a, 0x966c4a, 0x593d29, 0x966c4a, 0x966c4a, 0x79553a, 0x79553a, 0x966c4a, 0x966c4a
    .word 0x966c4a, 0x79553a, 0x79553a, 0x966c4a, 0x79553a, 0x966c4a, 0x79553a, 0x593d29, 0x79553a, 0x966c4a, 0x966c4a, 0x79553a, 0x79553a, 0x79553a, 0x593d29, 0x79553a
    .word 0x79553a, 0x966c4a, 0x593d29, 0x79553a, 0x79553a, 0x593d29, 0x593d29, 0x79553a, 0x79553a, 0x79553a, 0x79553a, 0x79553a, 0xb9855c, 0xb9855c, 0x79553a, 0x966c4a
    .word 0x79553a, 0x966c4a, 0x79553a, 0xb9855c, 0xb9855c, 0x79553a, 0xb9855c, 0x966c4a, 0x593d29, 0xb9855c, 0xb9855c, 0x593d29, 0x966c4a, 0x966c4a, 0x878787, 0x79553a
    .word 0x966c4a, 0x79553a, 0x79553a, 0x966c4a, 0x966c4a, 0xb9855c, 0x79553a, 0x966c4a, 0x6c6c6c, 0x966c4a, 0x966c4a, 0x79553a, 0x593d29, 0x966c4a, 0x79553a, 0x593d29
    .word 0x79553a, 0x593d29, 0x966c4a, 0x79553a, 0x966c4a, 0x966c4a, 0xb9855c, 0x79553a, 0x79553a, 0x79553a, 0x79553a, 0x79553a, 0x79553a, 0x79553a, 0xb9855c, 0xb9855c
    .word 0x79553a, 0x966c4a, 0x79553a, 0x79553a, 0x745844, 0x79553a, 0x966c4a, 0x966c4a, 0x79553a, 0x593d29, 0xb9855c, 0x593d29, 0x79553a, 0xb9855c, 0x966c4a, 0x966c4a
    .word 0x966c4a, 0x79553a, 0x593d29, 0xb9855c, 0x79553a, 0x593d29, 0x79553a, 0x593d29, 0xb9855c, 0xb9855c, 0x79553a, 0x966c4a, 0x79553a, 0x79553a, 0x966c4a, 0x966c4a
    .word 0x966c4a, 0x79553a, 0xb9855c, 0x966c4a, 0x966c4a, 0x79553a, 0x878787, 0x79553a, 0x966c4a, 0x966c4a, 0x79553a, 0x79553a, 0x966c4a, 0x966c4a, 0x79553a, 0x593d29

head_tiles:
    .space 256
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/entity/spider/spider.png
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/entity/spider_eyes.png
spider_head:
    .word 0x4b423a, 0xa60202, 0x52483f, 0x52483f, 0x4d443b, 0x433b33, 0x620000, 0x443b34
    .word 0x4a4138, 0x52483f, 0x620000, 0x51473e, 0x494037, 0xa60202, 0x373029, 0x433b33
    .word 0xa60202, 0x52483f, 0x554b41, 0x4b423a, 0x433b33, 0x494038, 0x3b342d, 0xff0e0e
    .word 0x620000, 0x4e453c, 0xff0e0e, 0xa60202, 0xff0e0e, 0xa60202, 0x3a332c, 0xa60202
    .word 0x433b33, 0x4d443b, 0xa60202, 0x620000, 0xa60202, 0x620000, 0x3a332c, 0x4a4138
    .word 0x423a32, 0x4d443b, 0x584e44, 0x4a4138, 0x332c27, 0x4b4239, 0x3b342d, 0x463e35
    .word 0x423a32, 0x585654, 0x100d0b, 0x463e35, 0x342e28, 0x0c0907, 0x555351, 0x4a4138
    .word 0x423a32, 0x575552, 0x100d0b, 0x463e35, 0x3b342c, 0x0c0907, 0x51504e, 0x463e35
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/entity/creeper/creeper.png
creeper_head:
    .word 0xa5cd9f, 0x13a90f, 0x4cb341, 0x9dc79d, 0xd2d2d2, 0x85dc74, 0x7dcc6e, 0x4d904a
    .word 0x299326, 0x5fc559, 0x41b736, 0x6ec965, 0x4c9148, 0x70dc5d, 0x65bc55, 0xd2d2d2
    .word 0x47c536, 0x1f5417, 0x385831, 0x93d78c, 0x579856, 0x1e4e18, 0x385831, 0xdcdcdc
    .word 0x4ccb3d, 0x1e4e18, 0x000000, 0x67cf55, 0x47b239, 0x000000, 0x173a14, 0x78ce67
    .word 0x89d282, 0x65b757, 0x94d78e, 0x1c4f14, 0x1d4c16, 0xc3d2c0, 0x488c45, 0x5ed04c
    .word 0xa4d29a, 0x51974e, 0x385831, 0x000000, 0x000000, 0x1f5518, 0x67d755, 0xbfd2bb
    .word 0xc2e2bb, 0x67a166, 0x000000, 0x000000, 0x000000, 0x000000, 0x5fbc50, 0x51984d
    .word 0x67d755, 0x82de70, 0x173a14, 0x93d284, 0xaed0a8, 0x1d4c16, 0x3b8e37, 0x68cf57
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/entity/skeleton/skeleton.png
skeleton_head:
    .word 0xa1a1a1, 0x9b9b9b, 0xa3a3a3, 0x919191, 0x888888, 0x8f8f8f, 0x9b9b9b, 0x989898
    .word 0x9b9b9b, 0x9b9b9b, 0x9b9b9b, 0xaaaaaa, 0xc1c1c1, 0xbebebe, 0x9b9b9b, 0x919191
    .word 0x9b9b9b, 0xc7c7c7, 0xcacaca, 0xd8d8d8, 0xcfcfcf, 0xcfcfcf, 0xbababa, 0xaaaaaa
    .word 0xbababa, 0xc4c4c4, 0xbababa, 0xc1c1c1, 0xafafaf, 0xcacaca, 0xaaaaaa, 0xaaaaaa
    .word 0xc4c4c4, 0x494949, 0x494949, 0xc4c4c4, 0xcacaca, 0x494949, 0x494949, 0xbababa
    .word 0xa7a7a7, 0xc1c1c1, 0xcacaca, 0x828282, 0x828282, 0xcacaca, 0xaaaaaa, 0x8f8f8f
    .word 0x9e9e9e, 0x494949, 0x494949, 0x494949, 0x494949, 0x494949, 0x494949, 0x919191
    .word 0x828282, 0x7f7f7f, 0x858585, 0x858585, 0x919191, 0x858585, 0x949494, 0x888888
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/entity/zombie/zombie.png
zombie_head:
    .word 0x467536, 0x436d35, 0x4b7537, 0x3d6730, 0x385e2a, 0x3b622f, 0x436d35, 0x436934
    .word 0x436d35, 0x436d35, 0x436d35, 0x4e7d3d, 0x59953d, 0x5b9142, 0x466d36, 0x3d6730
    .word 0x436d35, 0x679056, 0x6d955b, 0x799c65, 0x71955b, 0x6f955c, 0x5e8747, 0x4f7d3e
    .word 0x638551, 0x6a8d56, 0x638551, 0x698756, 0x5a7b48, 0x70945a, 0x517b3c, 0x517b3c
    .word 0x6a8d56, 0x1a1a1a, 0x1a1a1a, 0x6b8d50, 0x70945a, 0x1a1a1a, 0x1a1a1a, 0x638551
    .word 0x4e7b36, 0x668d4e, 0x73905a, 0x385226, 0x385226, 0x6b9555, 0x4d7f37, 0x3a6529
    .word 0x497135, 0x487532, 0x3f652d, 0x4e6d30, 0x4e6d30, 0x365a25, 0x447131, 0x3f652d
    .word 0x335622, 0x315520, 0x365a25, 0x365a25, 0x3f652d, 0x365a25, 0x42672f, 0x395e27
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/blocks/tnt_side.png
tnt_side:
    .word 0xd04119, 0xa63414, 0xd04119, 0xa63414, 0xd04119, 0xa63414, 0xd04119, 0xa63414
    .word 0xce4019, 0x9d3113, 0xce4019, 0x9d3113, 0xce4019, 0x9d3113, 0xce4019, 0x9d3113
    .word 0xd58e7a, 0xb98374, 0xd58e7a, 0xbc8677, 0xd28b77, 0xb98374, 0xd28b77, 0xb98374
    .word 0xd2d2d2, 0x343434, 0x9b9b9b, 0x343434, 0x6b6b6b, 0x9b9b9b, 0x343434, 0xd2d2d2
    .word 0xc7c7c7, 0x606060, 0xc7c7c7, 0x676767, 0x343434, 0xcecece, 0x606060, 0xc7c7c7
    .word 0xad7262, 0xa17467, 0xb57a6a, 0x996c5f, 0xb57a6a, 0x996c5f, 0xb57a6a, 0x996c5f
    .word 0xce4019, 0x9d3113, 0xce4019, 0x9d3113, 0xce4019, 0x9d3113, 0xce4019, 0x9d3113
    .word 0xc53d18, 0x9b3013, 0xc53d18, 0x9b3013, 0xc53d18, 0x9b3013, 0xc53d18, 0x9b3013
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/items/diamond_sword.png
diamond_sword:
    .word -1, -1, -1, -1, -1, -1, 0x1a7867, 0x166154
    .word -1, -1, -1, -1, -1, 0x1a7867, 0x2fd9bc, 0x1a7867
    .word -1, -1, -1, -1, 0x1a7867, 0x2fd9bc, 0x1a7867, -1
    .word -1, 0x0c352e, -1, 0x1a7867, 0x2fd9bc, 0x1a7867, -1, -1
    .word -1, 0x07251f, 0x13584c, 0x2fd9bc, 0x1a7867, -1, -1, -1
    .word -1, -1, 0x264936, 0x114e43, -1, -1, -1, -1
    .word 0x07251f, 0x59431a, -1, 0x07251f, 0x0c352e, -1, -1, -1
    .word 0x0e3f36, 0x07251f, -1, -1, -1, -1, -1, -1
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/items/diamond_pickaxe.png
diamond_pickaxe:
    .word -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, 0x1f8c79, 0x1b7968, 0x176c5c, 0x594119, -1
    .word -1, -1, -1, 0x0d3f35, 0x0d3f35, 0x31997e, 0x3a5e41, -1
    .word -1, -1, -1, -1, 0x5e461b, 0x3d2e12, 0x229b86, 0x0d3f35
    .word -1, -1, -1, 0x5e461b, 0x3d2e12, -1, 0x1c7e6d, 0x0d3f35
    .word -1, -1, 0x5e461b, 0x3d2e12, -1, -1, 0x1a7867, -1
    .word -1, 0x5e461b, 0x3d2e12, -1, -1, -1, -1, -1
    .word -1, 0x473515, -1, -1, -1, -1, -1, -1
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/entity/steve.png
steve_head:
    .word 0x2f200d, 0x2b1e0d, 0x2f1f0f, 0x281c0b, 0x241808, 0x261a0a, 0x2b1e0d, 0x2a1d0d
    .word 0x2b1e0d, 0x2b1e0d, 0x2b1e0d, 0x332411, 0x422a12, 0x3f2a15, 0x2c1e0e, 0x281c0b
    .word 0x2b1e0d, 0xb6896c, 0xbd8e72, 0xc69680, 0xbd8b72, 0xbd8e74, 0xac765a, 0x342512
    .word 0xaa7d66, 0xb4846d, 0xaa7d66, 0xad806d, 0x9c725c, 0xbb8972, 0x9c694c, 0x9c694c
    .word 0xb4846d, 0xffffff, 0x523d89, 0xb57b67, 0xbb8972, 0x523d89, 0xffffff, 0xaa7d66
    .word 0x9c6346, 0xb37b62, 0xb78272, 0x6a4030, 0x6a4030, 0xbe886c, 0xa26a47, 0x805334
    .word 0x905e43, 0x965f40, 0x774235, 0x774235, 0x774235, 0x774235, 0x8f5e3e, 0x815339
    .word 0x6f452c, 0x6d432a, 0x815339, 0x815339, 0x7a4e33, 0x83553b, 0x83553b, 0x7a4e33

grid:
    .space 392

player_col:
    .word 3

held_count:
    .word 0

held_color:
    .word 0

game_mode:
    .word 0
step_count:
    .word 0

row_interval_ms:
    .word 5000
last_row_ms:
    .word 0

game_over:
    .word 0

ui_font:
    .half 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0
    .half 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0
    .half 0x7b6f, 0x2c97, 0x73e7, 0x73cf, 0x5bc9, 0x79cf, 0x79ef, 0x7249
    .half 0x7bef, 0x7bcf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0
    .half 0x0, 0x2bed, 0x6bae, 0x3923, 0x6b6e, 0x79a7, 0x79a4, 0x396b
    .half 0x0, 0x7497, 0x0, 0x5bad, 0x4927, 0x5fed, 0x5ffd, 0x7b6f
    .half 0x6ba4, 0x7b7b, 0x6bad, 0x788f, 0x7492, 0x5b6f, 0x5b6a, 0x0
    .half 0x0, 0x5a92, 0x0
ui_title: .asciiz "MAGICAL DROP"
ui_mode: .asciiz "SELECT MODE"
ui_normal: .asciiz "1  NORMAL"
ui_items: .asciiz "3  ITEMS"
ui_timer: .asciiz "2  TIMER"
ui_items_timer: .asciiz "4  ITEMS TIMER"
ui_quit: .asciiz "Q  QUIT"
# souces of images
# https://github.com/InventivetalentDev/minecraft-assets/blob/1.12.2/assets/minecraft/textures/font/ascii.png
death_title:
    .byte -120, 0x0, 0x3, -56, 0x0, -96
    .byte 0x50, 0x0, 0x2, 0x20, 0x0, -96
    .byte 0x21, -56, -126, 0x29, -58, -96
    .byte 0x22, 0x28, -126, 0x2a, 0x29, -96
    .byte 0x22, 0x28, -126, 0x2b, -24, -96
    .byte 0x22, 0x28, -126, 0x2a, 0x8, -128
    .byte 0x21, -57, -125, -55, -25, -96
    .byte 0x0, 0x0, 0x0, 0x0, 0x0, 0x0
ui_paused: .asciiz "PAUSED"
ui_resume: .asciiz "P  RESUME"
ui_retry: .asciiz "R  RETRY"
ui_menu: .asciiz "M  MENU"
ui_score: .asciiz "SCORE "
    .align 2
score:
    .word 0
score_digits:
    .space 12

	.text
	.globl main

main:
    jal draw_background
    li $a0, 40
    li $a1, 64
    jal draw_panel
    la $a0, ui_title
    li $a1, 8
    li $a2, 44
    li $a3, 0xffda75
    jal draw_text
    la $a0, ui_mode
    li $a1, 10
    li $a2, 55
    li $a3, 0xffffff
    jal draw_text
    la $a0, ui_normal
    li $a1, 4
    li $a2, 64
    li $a3, 0x98e096
    jal draw_text
    la $a0, ui_timer
    li $a1, 4
    li $a2, 72
    li $a3, 0x98e096
    jal draw_text
    la $a0, ui_items
    li $a1, 4
    li $a2, 80
    li $a3, 0x98e096
    jal draw_text
    la $a0, ui_items_timer
    li $a1, 4
    li $a2, 88
    li $a3, 0x98e096
    jal draw_text
    la $a0, ui_quit
    li $a1, 18
    li $a2, 97
    li $a3, 0xe0dbce
    jal draw_text
start_menu_wait:
    jal wait_for_key
    beq $v0, 113, quit_game
    blt $v0, 49, start_menu_wait
    bgt $v0, 52, start_menu_wait
start_round:
    addi $t0, $v0, -49
    sw $t0, game_mode
new_round:
    sw $zero, step_count
    sw $zero, score
    sw $zero, held_count
    sw $zero, held_color
    sw $zero, game_over
    li $t0, 3
    sw $t0, player_col
    jal initialize_grid
    lw $t0, game_mode
    andi $t0, $t0, 1
    beq $t0, $zero, redraw_game
    li $v0, 30
    syscall
    sw $a0, last_row_ms
    j redraw_game

game_loop:
    lw $t0, game_mode
    andi $t0, $t0, 1
    beq $t0, $zero, poll_keyboard
    li $v0, 30
    syscall
    lw $t0, last_row_ms
    subu $t1, $a0, $t0
    lw $t2, row_interval_ms
    sltu $t3, $t1, $t2
    bne $t3, $zero, poll_keyboard
    addu $t0, $t0, $t2
    sw $t0, last_row_ms
    jal advance_rows
    j redraw_game

poll_keyboard:
    lw $t0, ADDR_KBRD
    lw $t1, 0($t0)

    beq $t1, $zero, sleep_frame

    lw $t2, 4($t0)

    beq $t2, 112, pause_game
    beq $t2, 113, quit_game

    beq $t2, 97, move_left
    beq $t2, 100, move_right
    beq $t2, 115, grab_input
    beq $t2, 119, throw_input
    j sleep_frame

pause_game:
    lw $t0, game_mode
    andi $t0, $t0, 1
    beq $t0, $zero, pause_panel
    li $v0, 30
    syscall
    lw $t0, last_row_ms
    subu $s0, $a0, $t0

pause_panel:
    li $a0, 51
    li $a1, 26
    jal draw_panel
    la $a0, ui_paused
    li $a1, 20
    li $a2, 56
    li $a3, 0xffda75
    jal draw_text
    la $a0, ui_resume
    li $a1, 14
    li $a2, 67
    li $a3, 0xffffff
    jal draw_text
pause_wait:
    jal wait_for_key
    beq $v0, 113, quit_game
    bne $v0, 112, pause_wait
    lw $t0, game_mode
    andi $t0, $t0, 1
    beq $t0, $zero, redraw_game
    li $v0, 30
    syscall
    subu $t0, $a0, $s0
    sw $t0, last_row_ms
    j redraw_game

move_left:
    lw $t3, player_col
    beq $t3, $zero, action_done
    addi $t3, $t3, -1
    sw $t3, player_col
    j action_done

grab_input:
    jal grab_bubbles
    j action_done

throw_input:
    jal throw_bubbles
    j action_done

move_right:
    lw $t3, player_col
    li $t4, 6
    bge $t3, $t4, action_done
    addi $t3, $t3, 1
    sw $t3, player_col
    j action_done

action_done:
    lw $t0, game_mode
    andi $t0, $t0, 1
    bne $t0, $zero, redraw_game
    lw $t0, step_count
    addi $t0, $t0, 1
    sw $t0, step_count
    blt $t0, 10, redraw_game
    sw $zero, step_count
    jal advance_rows

redraw_game:
    lw $t0, game_over
    bne $t0, $zero, end_screen

    jal draw_background
    jal draw_grid
    jal draw_player
    jal draw_held_bubbles
    li $a0, 123
    li $a1, 5
    jal draw_panel
    li $a2, 123
    jal draw_score

sleep_frame:
    li $v0, 32
    li $a0, 100
    syscall

    j game_loop

initialize_grid:
    addi $sp, $sp, -4
    sw $ra, 0($sp)
    la $t0, grid
    li $t1, 0

init_loop:
    bge $t1, 98, init_done

    blt $t1, 28, init_random

    sw $zero, 0($t0)
    j init_next

init_random:
    jal random_tile
    sw $t2, 0($t0)

init_next:
    addi $t0, $t0, 4
    addi $t1, $t1, 1
    j init_loop

init_done:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

random_tile:
    lw $t2, game_mode
    li $a0, 0
    li $v0, 42
    bge $t2, 2, roll_items
    li $a1, 4
    syscall
    addi $t2, $a0, 1
    jr $ra
roll_items:
    li $a1, 200
    syscall
    blt $a0, 188, roll_head
    addi $a0, $a0, -188
    srl $t2, $a0, 2
    addi $t2, $t2, 5
    jr $ra
roll_head:
    li $t2, 47
    div $a0, $t2
    mflo $t2
    addi $t2, $t2, 1
    jr $ra

draw_grid:
    addi $sp, $sp, -4
    sw $ra, 0($sp)
    la $t0, grid
    li $t1, 0
draw_cell_loop:
    lw $t2, 0($t0)
    beq $t2, $zero, next_cell
    li $t2, 7
    div $t1, $t2
    mflo $t3
    mfhi $t4
    sll $t3, $t3, 11
    sll $t4, $t4, 5
    lw $a0, ADDR_DSPL
    addi $a0, $a0, 528
    add $a0, $a0, $t3
    add $a0, $a0, $t4
    lw $t2, 0($t0)
    sll $t2, $t2, 8
    la $a1, head_tiles
    add $a1, $a1, $t2
    jal draw_head
next_cell:
    addi $t0, $t0, 4
    addi $t1, $t1, 1
    blt $t1, 98, draw_cell_loop
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

draw_head:
    li $t5, 8
head_row:
    li $t6, 8
head_pixel:
    lw $t7, 0($a1)
    bltz $t7, head_pixel_done
    sw $t7, 0($a0)
head_pixel_done:
    addi $a1, $a1, 4
    addi $a0, $a0, 4
    addi $t6, $t6, -1
    bne $t6, $zero, head_pixel
    addi $a0, $a0, 224
    addi $t5, $t5, -1
    bne $t5, $zero, head_row
    jr $ra

draw_player:
    lw $t0, player_col
    sll $t0, $t0, 5
    lw $a0, ADDR_DSPL
    addi $a0, $a0, 29200
    add $a0, $a0, $t0
    la $a1, steve_head
    j draw_head

draw_background:
    lw $t0, ADDR_DSPL
    li $t1, 8
dirt_tile_band:
    la $t2, dirt_texture
    li $t3, 16
dirt_scanline:
    li $t4, 4
dirt_repeat_row:
    move $t5, $t2
    li $t6, 16
dirt_pixel:
    lw $t7, 0($t5)
    sw $t7, 0($t0)
    addi $t5, $t5, 4
    addi $t0, $t0, 4
    addi $t6, $t6, -1
    bne $t6, $zero, dirt_pixel
    addi $t4, $t4, -1
    bne $t4, $zero, dirt_repeat_row
    addi $t2, $t2, 64
    addi $t3, $t3, -1
    bne $t3, $zero, dirt_scanline
    addi $t1, $t1, -1
    bne $t1, $zero, dirt_tile_band
    jr $ra

draw_held_bubbles:
    lw $t0, held_count
    beq $t0, $zero, held_draw_done
    lw $t1, ADDR_DSPL
    addi $t1, $t1, 31248
    li $t2, 0xe0e0e0
    li $t3, 56
held_count_loop:
    sw $t2, 0($t1)
    addi $t1, $t1, 4
    addi $t0, $t0, -1
    addi $t3, $t3, -1
    beq $t3, $zero, held_face
    bne $t0, $zero, held_count_loop
held_face:
    lw $t0, player_col
    sll $t1, $t0, 5
    lw $a0, ADDR_DSPL
    addi $a0, $a0, 29236
    add $a0, $a0, $t1
    blt $t0, 6, held_face_positioned
    addi $a0, $a0, -72
held_face_positioned:
    lw $t1, held_color
    sll $t1, $t1, 8
    la $a1, head_tiles
    add $a1, $a1, $t1
    j draw_head
held_draw_done:
    jr $ra

grab_bubbles:
    lw $t0, held_count

    lw $t1, player_col
    la $t2, grid

    li $t3, 12

grab_find:
    bltz $t3, grab_done

    li $t4, 7
    mul $t5, $t3, $t4
    add $t5, $t5, $t1
    sll $t5, $t5, 2
    add $t6, $t2, $t5

    lw $t7, 0($t6)

    beq $t7, $zero, grab_search_next

    beq $t0, $zero, grab_first
    bge $t7, 5, grab_done
    j grab_collect
grab_first:
    sw $t7, held_color

grab_collect:
    lw $t8, held_color
    bne $t7, $t8, grab_done

    sw $zero, 0($t6)

    lw $t9, held_count
    addi $t9, $t9, 1
    sw $t9, held_count
    bge $t7, 5, grab_done

    addi $t3, $t3, -1
    bltz $t3, grab_done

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

advance_rows:
    addi $sp, $sp, -4
    sw $ra, 0($sp)
    la $t0, grid

    li $t1, 97

advance_shift_loop:
    blt $t1, 7, advance_new_row

    addi $t2, $t1, -7
    sll $t3, $t2, 2
    add $t4, $t0, $t3
    lw $t5, 0($t4)

    sll $t6, $t1, 2
    add $t7, $t0, $t6
    sw $t5, 0($t7)

    addi $t1, $t1, -1
    j advance_shift_loop

advance_new_row:
    li $t1, 0

advance_random_loop:
    bge $t1, 7, check_after_shift

    jal random_tile

    sll $t3, $t1, 2
    add $t4, $t0, $t3
    sw $t2, 0($t4)

    addi $t1, $t1, 1
    j advance_random_loop

check_after_shift:
    li $t1, 91

check_bottom_row:
    bge $t1, 98, advance_done

    sll $t2, $t1, 2
    add $t3, $t0, $t2
    lw $t4, 0($t3)

    bne $t4, $zero, trigger_game_over

    addi $t1, $t1, 1
    j check_bottom_row

trigger_game_over:
    li $t5, 1
    sw $t5, game_over

advance_done:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

quit_game:
    li $v0, 10
    syscall

throw_bubbles:
    lw $t0, held_count
    beq $t0, $zero, throw_done

    lw $t1, player_col
    la $t2, grid

    li $t3, 12

throw_find:
    bltz $t3, throw_empty_column

    li $t4, 7
    mul $t5, $t3, $t4
    add $t5, $t5, $t1
    sll $t5, $t5, 2
    add $t6, $t2, $t5

    lw $t7, 0($t6)

    bne $t7, $zero, throw_found

    addi $t3, $t3, -1
    j throw_find

throw_empty_column:
    li $t3, 0
    j throw_check_space

throw_found:
    addi $t3, $t3, 1

throw_check_space:
    lw $t8, held_color
    beq $t8, 5, throw_tnt
    beq $t8, 7, throw_pickaxe
    beq $t8, 6, throw_sword
    add $t4, $t3, $t0
    ble $t4, 13, throw_place_loop

throw_clear_hand:
    lw $t7, score
    addu $t7, $t7, $t0
    sw $t7, score
    sw $zero, held_count
    sw $zero, held_color
    jr $ra

throw_place_loop:
    beq $t0, $zero, throw_finish

    li $t4, 7
    mul $t5, $t3, $t4
    add $t5, $t5, $t1
    sll $t5, $t5, 2
    add $t6, $t2, $t5

    sw $t8, 0($t6)

    addi $t3, $t3, 1
    addi $t0, $t0, -1
    j throw_place_loop

throw_finish:
    sw $zero, held_count
    sw $zero, held_color

    move $t4, $t6
    li $t5, 0
throw_count_run:
    lw $t7, 0($t4)
    bne $t7, $t8, throw_check_run
    addi $t5, $t5, 1
    addi $t4, $t4, -28
    bge $t4, $t2, throw_count_run

throw_check_run:
    blt $t5, 3, throw_done
    lw $t7, score
    addu $t7, $t7, $t5
    sw $t7, score
throw_clear_run:
    sw $zero, 0($t6)
    addi $t6, $t6, -28
    addi $t5, $t5, -1
    bne $t5, $zero, throw_clear_run
    jr $ra

throw_tnt:
    addi $a0, $t3, -1
    addi $a1, $t3, 1
    addi $a2, $t1, -1
    addi $a3, $t1, 1
    j utility_clear
throw_pickaxe:
    move $a0, $zero
    beq $t3, $zero, pickaxe_row
    addi $a0, $t3, -1
pickaxe_row:
    move $a1, $a0
    li $a2, 0
    li $a3, 6
    j utility_clear
throw_sword:
    li $a0, 0
    li $a1, 12
    move $a2, $t1
    move $a3, $t1
utility_clear:
    li $t8, 1
    sw $zero, held_color
    sw $zero, held_count
utility_row:
    bltz $a0, utility_next_row
    bgt $a0, 12, utility_finish
    move $t1, $a2
utility_col:
    bltz $t1, utility_next_col
    bgt $t1, 6, utility_next_row
    mul $t4, $a0, 7
    add $t4, $t4, $t1
    sll $t4, $t4, 2
    add $t4, $t4, $t2
    lw $t5, 0($t4)
    beq $t5, $zero, utility_next_col
    sw $zero, 0($t4)
    addi $t8, $t8, 1
utility_next_col:
    addi $t1, $t1, 1
    ble $t1, $a3, utility_col
utility_next_row:
    addi $a0, $a0, 1
    ble $a0, $a1, utility_row
utility_finish:
    lw $t7, score
    addu $t7, $t7, $t8
    sw $t7, score
throw_done:
    jr $ra

end_screen:
    jal draw_background
    li $a0, 40
    li $a1, 48
    jal draw_panel
    lw $a0, ADDR_DSPL
    addi $a0, $a0, 11820
    li $a1, 0x3f3f3f
    jal draw_death_title
    lw $a0, ADDR_DSPL
    addi $a0, $a0, 11560
    li $a1, 0xffffff
    jal draw_death_title
    li $a2, 57
    jal draw_score
    la $a0, ui_retry
    li $a1, 16
    li $a2, 66
    li $a3, 0x98e096
    jal draw_text
    la $a0, ui_menu
    li $a1, 18
    li $a2, 74
    li $a3, 0x98e096
    jal draw_text
    la $a0, ui_quit
    li $a1, 18
    li $a2, 82
    li $a3, 0xe0dbce
    jal draw_text
end_screen_wait:
    jal wait_for_key
    beq $v0, 114, new_round
    beq $v0, 109, main
    beq $v0, 113, quit_game
    j end_screen_wait

draw_death_title:
    la $t0, death_title
    li $t1, 8
death_title_row:
    move $t2, $a0
    li $t3, 6
death_title_byte:
    lbu $t4, 0($t0)
    addi $t0, $t0, 1
    li $t5, 128
death_title_pixel:
    and $t6, $t4, $t5
    beq $t6, $zero, death_title_next
    sw $a1, 0($t2)
death_title_next:
    addi $t2, $t2, 4
    srl $t5, $t5, 1
    bne $t5, $zero, death_title_pixel
    addi $t3, $t3, -1
    bne $t3, $zero, death_title_byte
    addi $a0, $a0, 256
    addi $t1, $t1, -1
    bne $t1, $zero, death_title_row
    jr $ra

wait_for_key:
    lw $t0, ADDR_KBRD
    lw $t1, 0($t0)
    bne $t1, $zero, menu_key_ready
    li $a0, 30
    li $v0, 32
    syscall
    j wait_for_key
menu_key_ready:
    lw $v0, 4($t0)
    jr $ra

draw_panel:
    lw $t0, ADDR_DSPL
    sll $t1, $a0, 8
    add $t0, $t0, $t1
    sll $t1, $a1, 6
    li $t2, 0x262322
panel_pixel:
    sw $t2, 0($t0)
    addi $t0, $t0, 4
    addi $t1, $t1, -1
    bne $t1, $zero, panel_pixel
    jr $ra

draw_text:
    lw $t0, ADDR_DSPL
    sll $t1, $a2, 8
    add $t0, $t0, $t1
    sll $t1, $a1, 2
    add $t0, $t0, $t1
text_character:
    lbu $t1, 0($a0)
    beq $t1, $zero, text_done
    addi $t1, $t1, -32
    sll $t1, $t1, 1
    la $t2, ui_font
    add $t2, $t2, $t1
    lhu $t3, 0($t2)
    li $t4, 0x4000
    move $t5, $t0
text_row:
    li $t6, 3
text_pixel:
    and $t7, $t3, $t4
    beq $t7, $zero, text_advance
    sw $a3, 0($t5)
text_advance:
    srl $t4, $t4, 1
    addi $t5, $t5, 4
    addi $t6, $t6, -1
    bne $t6, $zero, text_pixel
    addi $t5, $t5, 244
    bne $t4, $zero, text_row
    addi $a0, $a0, 1
    addi $t0, $t0, 16
    j text_character
text_done:
    jr $ra

draw_score:
    addi $sp, $sp, -4
    sw $ra, 0($sp)
    la $a0, ui_score
    li $a1, 0
    li $a3, 0xffda75
    jal draw_text
    lw $t0, score
    la $a0, score_digits
    addi $a0, $a0, 11
    sb $zero, 0($a0)
    li $t1, 10
score_digit:
    divu $t0, $t1
    mfhi $t2
    mflo $t0
    addi $t2, $t2, 48
    addi $a0, $a0, -1
    sb $t2, 0($a0)
    bne $t0, $zero, score_digit
    li $a1, 24
    li $a3, 0xffffff
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    j draw_text
