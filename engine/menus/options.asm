; OptionMenuJumpTable indexes
	const_def
	const OPT_TEXT_SPEED   ; 0
	const OPT_BATTLE_ANIMS ; 1
	const OPT_BATTLE_STYLE ; 2
	const OPT_SOUND        ; 3
	const OPT_PRINTER      ; 4
	const OPT_CATCH        ; 5
	const OPT_EXP          ; 6
	const OPT_AUTORUN      ; 7
	const OPT_ENCOUNTERS   ; 8
	const OPT_MONEY        ; 9
	const OPT_EXP_SHARE    ; 10
	const OPT_CANCEL       ; 11
DEF NUM_OPTIONS EQU const_value ; 12
DEF OPTIONS_TOP_ROW EQU 3 ; une option par ligne à partir de cette ligne

DisplayOptionMenu_:
	call InitOptionsMenu
.optionMenuLoop
	call JoypadLowSensitivity
	ldh a, [hJoy5]
	and PAD_START | PAD_B
	jr nz, .exitOptionMenu
	call OptionsControl
	jr c, .dpadDelay
	call GetOptionPointer
	jr c, .exitOptionMenu
.dpadDelay
	call OptionsMenu_UpdateCursorPosition
	call DelayFrame
	call DelayFrame
	call DelayFrame
	jr .optionMenuLoop
.exitOptionMenu
	ret

GetOptionPointer:
	ld a, [wOptionsCursorLocation]
	ld e, a
	ld d, 0
	ld hl, OptionMenuJumpTable
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl ; jump to the function for the current highlighted option

OptionMenuJumpTable:
	dw OptionsMenu_TextSpeed
	dw OptionsMenu_BattleAnimations
	dw OptionsMenu_BattleStyle
	dw OptionsMenu_SpeakerSettings
	dw OptionsMenu_GBPrinterBrightness
	dw OptionsMenu_Catch
	dw OptionsMenu_ExpMultiplier
	dw OptionsMenu_AutoRun
	dw OptionsMenu_Encounters
	dw OptionsMenu_Money
	dw OptionsMenu_ExpShare
	dw OptionsMenu_Cancel

DEF NUM_TEXT_SPEED_OPTS EQU 4

OptionsMenu_TextSpeed:
	call GetTextSpeed
	ldh a, [hJoy5]
	bit B_PAD_RIGHT, a
	jr nz, .pressedRight
	bit B_PAD_LEFT, a
	jr z, .nonePressed
; gauche
	dec c
	bit 7, c
	jr z, .save
	ld c, NUM_TEXT_SPEED_OPTS - 1
	jr .save
.pressedRight
	inc c
	ld a, c
	cp NUM_TEXT_SPEED_OPTS
	jr c, .save
	ld c, 0
.save
	ld b, 0
	ld hl, TextSpeedDelays
	add hl, bc
	ld a, [wOptions]
	and ~TEXT_DELAY_MASK
	or [hl]
	ld [wOptions], a
.nonePressed
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 14, OPTIONS_TOP_ROW + 0
	call PlaceString
	and a ; clear carry flag
	ret

.Strings:
	dw .Inst
	dw .Fast
	dw .Mid
	dw .Slow

.Inst: db "INST@"
.Fast: db "RAPI@"
.Mid:  db "MOY.@"
.Slow: db "LENT@"

; délai par lettre de chaque vitesse (0 = texte instantané)
TextSpeedDelays:
	db 0, TEXT_DELAY_FAST, TEXT_DELAY_MEDIUM, TEXT_DELAY_SLOW

; c = index de la vitesse actuelle dans TextSpeedDelays (MOY. par défaut)
GetTextSpeed:
	ld a, [wOptions]
	and TEXT_DELAY_MASK
	ld b, a
	ld hl, TextSpeedDelays
	ld c, 0
.loop
	ld a, [hli]
	cp b
	ret z
	inc c
	ld a, c
	cp NUM_TEXT_SPEED_OPTS
	jr c, .loop
	ld c, 2
	ret

OptionsMenu_BattleAnimations:
	ldh a, [hJoy5]
	and PAD_LEFT | PAD_RIGHT
	jr nz, .buttonPressed
	ld a, [wOptions]
	and 1 << BIT_BATTLE_ANIMATION
	jr .nothingPressed

.buttonPressed
	ld a, [wOptions]
	xor 1 << BIT_BATTLE_ANIMATION
	ld [wOptions], a

.nothingPressed
	ld bc, 0
	sla a
	rl c
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 14, OPTIONS_TOP_ROW + 1
	call PlaceString
	and a ; clear carry flag
	ret

.Strings:
	dw .On
	dw .Off

.On:  db "OUI@"
.Off: db "NON@"

OptionsMenu_BattleStyle:
	ldh a, [hJoy5]
	and PAD_LEFT | PAD_RIGHT
	jr nz, .buttonPressed
	ld a, [wOptions]
	and 1 << BIT_BATTLE_SHIFT
	jr .nothingPressed

.buttonPressed
	ld a, [wOptions]
	xor 1 << BIT_BATTLE_SHIFT
	ld [wOptions], a

.nothingPressed
	ld bc, 0
	sla a
	sla a
	rl c
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 14, OPTIONS_TOP_ROW + 2
	call PlaceString
	and a ; clear carry flag
	ret

.Strings:
	dw .Shift
	dw .Set

.Shift: db "CHOIX@"
.Set:   db "FIXE @"

OptionsMenu_SpeakerSettings:
	ld a, [wOptions]
	and SOUND_MASK
	swap a ; move sound option bits (4–5) into bits 0–1
	ld c, a
	ldh a, [hJoy5]
	bit B_PAD_RIGHT, a
	jr nz, .pressedRight
	bit B_PAD_LEFT, a
	jr nz, .pressedLeft
	jr .nothingPressed

.pressedRight
	ld a, c
	inc a
	and SOUND_MASK >> 4
	jr .save

.pressedLeft
	ld a, c
	dec a
	and SOUND_MASK >> 4

.save
	ld c, a
	swap a
	ld b, a
	xor a
	ldh [rAUDTERM], a
	ld a, [wOptions]
	and ~SOUND_MASK
	or b
	ld [wOptions], a

.nothingPressed
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 8, OPTIONS_TOP_ROW + 3
	call PlaceString
	and a ; clear carry flag
	ret

.Strings:
	dw .Mono
	dw .Earphone1
	dw .Earphone2
	dw .Earphone3

.Mono:      db "MONO     @"
.Earphone1: db "ECOUTEUR1@"
.Earphone2: db "ECOUTEUR2@"
.Earphone3: db "ECOUTEUR3@"

	const_def
	const OPT_PRINTER_LIGHTEST ; 0
	const OPT_PRINTER_LIGHTER  ; 1
	const OPT_PRINTER_NORMAL   ; 2
	const OPT_PRINTER_DARKER   ; 3
	const OPT_PRINTER_DARKEST  ; 4
DEF NUM_PRINTER_OPTS EQU const_value ; 5

OptionsMenu_GBPrinterBrightness:
	call GetGBPrinterBrightness
	ldh a, [hJoy5]
	bit B_PAD_RIGHT, a
	jr nz, .pressedRight
	bit B_PAD_LEFT, a
	jr nz, .pressedLeft
	jr .nothingPressed

.pressedRight
	ld a, c
	cp NUM_PRINTER_OPTS - 1
	jr c, .increase
	ld c, -1
.increase
	inc c
	ld a, e
	jr .save

.pressedLeft
	ld a, c
	and a
	jr nz, .decrease
	ld c, NUM_PRINTER_OPTS
.decrease
	dec c
	ld a, d

.save
	ld b, a
	ld [wPrinterSettings], a

.nothingPressed
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 8, OPTIONS_TOP_ROW + 4
	call PlaceString
	and a ; clear carry flag
	ret

.Strings:
	dw .Lightest
	dw .Lighter
	dw .Normal
	dw .Darker
	dw .Darkest

.Lightest: db "T.CLAIR @"
.Lighter:  db "CLAIR   @"
.Normal:   db "NORMAL  @"
.Darker:   db "FONCE   @"
.Darkest:  db "T.FONCE @"

; Loads the value of the current selection in c
; Loads the brightness value of the options
; to the left in d and to the right in e
GetGBPrinterBrightness:
	ld a, [wPrinterSettings]
	and a ; cp PRINTER_BRIGHTNESS_LIGHTEST
	jr z, .setLightest
	cp PRINTER_BRIGHTNESS_LIGHTER
	jr z, .setLighter
	cp PRINTER_BRIGHTNESS_DARKER
	jr z, .setDarker
	cp PRINTER_BRIGHTNESS_DARKEST
	jr z, .setDarkest
	ld c, OPT_PRINTER_NORMAL
	lb de, PRINTER_BRIGHTNESS_LIGHTER, PRINTER_BRIGHTNESS_DARKER
	ret

.setLightest
	ld c, OPT_PRINTER_LIGHTEST
	lb de, PRINTER_BRIGHTNESS_DARKEST, PRINTER_BRIGHTNESS_LIGHTER
	ret

.setLighter
	ld c, OPT_PRINTER_LIGHTER
	lb de, PRINTER_BRIGHTNESS_LIGHTEST, PRINTER_BRIGHTNESS_NORMAL
	ret

.setDarker
	ld c, OPT_PRINTER_DARKER
	lb de, PRINTER_BRIGHTNESS_NORMAL, PRINTER_BRIGHTNESS_DARKEST
	ret

.setDarkest
	ld c, OPT_PRINTER_DARKEST
	lb de, PRINTER_BRIGHTNESS_DARKER, PRINTER_BRIGHTNESS_LIGHTEST
	ret

; options bonus OUI/NON (bits de wBonusOptions)
OptionsMenu_Catch:
	lb bc, 0, 1 << BIT_BONUS_CATCH
	hlcoord 14, OPTIONS_TOP_ROW + 5
	jr OptionsMenu_BonusToggle

OptionsMenu_AutoRun:
	lb bc, 0, 1 << BIT_BONUS_AUTORUN
	hlcoord 14, OPTIONS_TOP_ROW + 7
	jr OptionsMenu_BonusToggle

OptionsMenu_Encounters: ; RENCONTRES : OUI = bit à 0
	lb bc, 1, 1 << BIT_BONUS_NO_ENCOUNTERS
	hlcoord 14, OPTIONS_TOP_ROW + 8
	jr OptionsMenu_BonusToggle

OptionsMenu_Money:
	lb bc, 0, 1 << BIT_BONUS_MONEY_X2
	hlcoord 14, OPTIONS_TOP_ROW + 9
	jr OptionsMenu_BonusToggle

OptionsMenu_ExpShare:
	lb bc, 0, 1 << BIT_BONUS_EXP_SHARE
	hlcoord 14, OPTIONS_TOP_ROW + 10
; fallthrough

; c = bit dans wBonusOptions, hl = position de la valeur,
; b = 0 : OUI quand le bit est à 1 ; b = 1 : OUI quand il est à 0
OptionsMenu_BonusToggle:
	ldh a, [hJoy5]
	and PAD_LEFT | PAD_RIGHT
	jr z, .show
	ld a, [wBonusOptions]
	xor c
	ld [wBonusOptions], a
.show
	ld a, [wBonusOptions]
	and c
	jr z, .bitClear
	ld a, 1
.bitClear
	xor b
	ld de, .Off
	jr z, .place
	ld de, .On
.place
	call PlaceString
	and a ; clear carry flag
	ret

.On:  db "OUI@"
.Off: db "NON@"

; option bonus : multiplicateur d'EXP (x1, x2, x3, x5)
OptionsMenu_ExpMultiplier:
	ld a, [wBonusOptions]
	srl a
	and %11
	ld c, a
	ldh a, [hJoy5]
	bit B_PAD_RIGHT, a
	jr nz, .pressedRight
	bit B_PAD_LEFT, a
	jr z, .nothingPressed
	dec c
	jr .save
.pressedRight
	inc c
.save
	ld a, c
	and %11
	ld c, a
	add a
	ld b, a
	ld a, [wBonusOptions]
	and ~%110
	or b
	ld [wBonusOptions], a
.nothingPressed
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 14, OPTIONS_TOP_ROW + 6
	call PlaceString
	and a ; clear carry flag
	ret

.Strings:
	dw .x1, .x2, .x3, .x5
.x1: db "×1@"
.x2: db "×2@"
.x3: db "×3@"
.x5: db "×5@"

OptionsMenu_Cancel:
	ldh a, [hJoy5]
	and PAD_A
	jr nz, .pressedCancel
	and a ; clear carry flag
	ret

.pressedCancel
	scf
	ret

OptionsControl:
	ld hl, wOptionsCursorLocation
	ldh a, [hJoy5]
	cp PAD_DOWN
	jr z, .pressedDown
	cp PAD_UP
	jr z, .pressedUp
	and a ; clear carry flag
	ret

.pressedDown
	ld a, [hl]
	cp NUM_OPTIONS - 1
	jr nz, .doNotWrap
	ld [hl], 0
	scf
	ret
.doNotWrap
	inc [hl]
	scf
	ret

.pressedUp
	ld a, [hl]
	and a
	jr nz, .decrease
	ld [hl], NUM_OPTIONS
.decrease
	dec [hl]
	scf
	ret

OptionsMenu_UpdateCursorPosition:
	hlcoord 1, 1
	ld de, SCREEN_WIDTH
	ld c, 16
.loop
	ld [hl], ' '
	add hl, de
	dec c
	jr nz, .loop
	hlcoord 1, OPTIONS_TOP_ROW
	ld bc, SCREEN_WIDTH
	ld a, [wOptionsCursorLocation]
	call AddNTimes
	ld [hl], '▶'
	ret

InitOptionsMenu:
	hlcoord 0, 0
	lb bc, SCREEN_HEIGHT - 2, SCREEN_WIDTH - 2
	call TextBoxBorder
	ldh a, [hUILayoutFlags]
	push af
	set BIT_SINGLE_SPACED_LINES, a
	ldh [hUILayoutFlags], a
	hlcoord 2, OPTIONS_TOP_ROW
	ld de, AllOptionsText
	call PlaceString
	pop af
	ldh [hUILayoutFlags], a
	hlcoord 2, OPTIONS_TOP_ROW + OPT_CANCEL
	ld de, OptionMenuCancelText
	call PlaceString
	xor a
	ld [wOptionsCursorLocation], a
	ld c, NUM_OPTIONS - 1 ; the number of options to loop through
.loop
	push bc
	call GetOptionPointer ; updates the next option
	pop bc
	ld hl, wOptionsCursorLocation
	inc [hl] ; moves the cursor for the highlighted option
	dec c
	jr nz, .loop
	xor a
	ld [wOptionsCursorLocation], a
	inc a
	ldh [hAutoBGTransferEnabled], a
	call Delay3
	ret

AllOptionsText:
	db   "VIT. TEXTE :"
	next "ANIMATION  :"
	next "STYLE COMB.:"
	next "SON:"
	next "IMPR.:"
	next "CAPT. AUTO :"
	next "MULTI. EXP :"
	next "COURSE AUTO:"
	next "RENCONTRES :"
	next "ARGENT ×2  :"
	next "EXP PARTAGE:@"

OptionMenuCancelText:
	db "RETOUR@"
