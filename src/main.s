.setcpu "6502"

BTN_RIGHT = $01
BTN_LEFT  = $02
BTN_A     = $80
FLOOR_Y   = 192

.segment "HEADER"
.byte $4E, $45, $53, $1A
.byte $01                 ; 16 KB PRG-ROM
.byte $01                 ; 8 KB CHR-ROM
.byte $00, $00            ; mapper 0, horizontal mirroring
.res 8, $00

.segment "ZEROPAGE"
buttons:    .res 1
player_x:   .res 1
player_y:   .res 1
velocity_y: .res 1
grounded:   .res 1
tmp:        .res 1

.segment "BSS"

.segment "CODE"
.proc reset
    sei
    cld
    ldx #$40
    stx $4017
    ldx #$FF
    txs
    inx
    stx $2000
    stx $2001
    stx $4010

    ; Wait for the PPU to leave its reset period.
    bit $2002
@wait_vblank_1:
    bit $2002
    bpl @wait_vblank_1
@wait_vblank_2:
    bit $2002
    bpl @wait_vblank_2

    lda #$00
    sta buttons
    sta velocity_y
    sta grounded
    lda #$30
    sta player_x
    lda #FLOOR_Y
    sta player_y

    jsr clear_oam
    jsr load_palette
    jsr draw_background

    lda #$00
    sta $2005
    sta $2005
    lda #$00
    sta $2000
    lda #$1E
    sta $2001

@main_loop:
    jsr wait_vblank
    jsr read_controller
    jsr update_player
    jsr update_oam
    lda #$02
    sta $4014
    jmp @main_loop
.endproc

.proc wait_vblank
    bit $2002
@wait:
    bit $2002
    bpl @wait
    rts
.endproc

.proc clear_oam
    ldx #$00
    lda #$F8
@loop:
    sta $0200,x
    inx
    bne @loop
    rts
.endproc

.proc load_palette
    bit $2002
    lda #$3F
    sta $2006
    lda #$00
    sta $2006
    ldx #$00
@loop:
    lda palette_data,x
    sta $2007
    inx
    cpx #$20
    bne @loop
    rts
.endproc

.proc draw_background
    bit $2002
    lda #$20
    sta $2006
    lda #$00
    sta $2006

    ; Clear 30 rows of 32 background tiles.
    lda #$00
    ldy #$1E
@clear_row:
    ldx #$00
@clear_tile:
    sta $2007
    inx
    bne @clear_tile
    dey
    bne @clear_row

    ; Draw a 32-tile floor on row 24.
    ldx #$00
    lda #$01
@floor:
    sta $2007
    inx
    cpx #$20
    bne @floor

    ; Clear the 64 attribute bytes.
    lda #$00
    ldx #$40
@attributes:
    sta $2007
    dex
    bne @attributes
    rts
.endproc

.proc read_controller
    lda #$01
    sta $4016
    lda #$00
    sta $4016
    sta buttons
    ldx #$08
@read:
    lda buttons
    asl a
    sta buttons
    lda $4016
    and #$01
    ora buttons
    sta buttons
    dex
    bne @read
    rts
.endproc

.proc update_player
    lda buttons
    and #BTN_LEFT
    beq @check_right
    dec player_x
@check_right:
    lda buttons
    and #BTN_RIGHT
    beq @jump
    inc player_x

@jump:
    lda buttons
    and #BTN_A
    beq @gravity
    lda grounded
    beq @gravity
    lda #$F8
    sta velocity_y
    lda #$00
    sta grounded

@gravity:
    lda velocity_y
    cmp #$04
    bcs @apply_velocity
    clc
    adc #$01
    sta velocity_y
@apply_velocity:
    lda player_y
    clc
    adc velocity_y
    sta player_y
    cmp #FLOOR_Y
    bcc @bounds
    lda #FLOOR_Y
    sta player_y
    lda #$00
    sta velocity_y
    lda #$01
    sta grounded

@bounds:
    lda player_x
    cmp #$08
    bcs @right_bound
    lda #$08
    sta player_x
@right_bound:
    lda player_x
    cmp #$F0
    bcc @done
    lda #$EF
    sta player_x
@done:
    rts
.endproc

.proc update_oam
    lda player_y
    sec
    sbc #$01
    sta $0200
    lda #$02
    sta $0201
    lda #$00
    sta $0202
    lda player_x
    sta $0203
    rts
.endproc

.segment "RODATA"
palette_data:
.byte $0F, $01, $11, $21
.byte $0F, $06, $16, $26
.byte $0F, $09, $19, $29
.byte $0F, $0C, $1C, $2C
.byte $0F, $16, $27, $30
.byte $0F, $06, $16, $26
.byte $0F, $09, $19, $29
.byte $0F, $0C, $1C, $2C

.segment "VECTORS"
.word $0000
.word reset
.word $0000

.segment "CHR"
; Tile 0: empty background.
.res 16, $00
; Tile 1: solid floor tile.
.repeat 8
    .byte $FF
.endrepeat
.repeat 8
    .byte $00
.endrepeat
; Tile 2: simple explorer sprite, two bitplanes.
.byte $3C, $7E, $7E, $5A, $7E, $24, $24, $66
.byte $00, $00, $18, $18, $18, $00, $00, $00
; Remaining pattern table tiles are blank for this prototype.
.res 8192 - 16 - 16 - 16, $00
