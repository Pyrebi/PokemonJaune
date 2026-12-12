HealParty:
; Restore HP and PP.
	farcall SetSpecialMonsPPUps ; Pokémon spéciaux : 3 PP Plus sur chaque capacité

	ld hl, wPartySpecies
	ld de, wPartyMon1HP
.healmon
	ld a, [hli]
	cp $ff
	jr z, .done

	push hl
	push de

	ld hl, MON_STATUS - MON_HP
	add hl, de
	xor a
	ld [hl], a

	push de
	ld b, NUM_MOVES ; A Pokémon has 4 moves
.pp
	ld hl, MON_MOVES - MON_HP
	add hl, de

	ld a, [hl]
	and a
	jr z, .nextmove

	dec a
	ld hl, MON_PP - MON_HP
	add hl, de

	push hl
	push de
	push bc

	ld hl, Moves
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld de, wMoveData
	ld a, BANK(Moves)
	call FarCopyData
	ld a, [wMoveData + MOVE_PP]

	pop bc
	pop de
	pop hl

	inc de
	push bc
	ld b, a
	ld a, [hl]
	and PP_UP_MASK
	add b
	ld [hl], a
	pop bc

.nextmove
	dec b
	jr nz, .pp
	pop de

	ld hl, MON_MAXHP - MON_HP
	add hl, de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

	pop de
	pop hl

	push hl
	ld bc, PARTYMON_STRUCT_LENGTH
	ld h, d
	ld l, e
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	jr .healmon

.done
	xor a
	ld [wWhichPokemon], a
	ld [wUsingPPUp], a

	ld a, [wPartyCount]
	ld b, a
.ppup
	push bc
	call RestoreBonusPP
	pop bc
	ld hl, wWhichPokemon
	inc [hl]
	dec b
	jr nz, .ppup
	ret

; soigne le #MON [wWhichPokemon] de l'équipe (PV, statut, PP) : utilisé avant
; de le déposer dans le PC
HealPartyMon::
	ld a, [wWhichPokemon]
	ld hl, wPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, MON_STATUS - MON_HP
	add hl, de
	ld [hl], 0
	ld b, NUM_MOVES
.pp
	push bc
	ld a, NUM_MOVES
	sub b
	ld c, a
	ld b, 0
	ld hl, MON_MOVES - MON_HP
	add hl, de
	add hl, bc
	ld a, [hl]
	and a
	jr z, .nextMove
	push bc
	push de
	dec a
	ld hl, Moves
	ld bc, MOVE_LENGTH
	call AddNTimes
	push de
	ld de, wMoveData
	ld a, BANK(Moves)
	call FarCopyData
	pop de
	pop de
	pop bc
	ld hl, MON_PP - MON_HP
	add hl, de
	add hl, bc
	ld a, [hl]
	and PP_UP_MASK
	ld b, a
	ld a, [wMoveData + MOVE_PP]
	add b
	ld [hl], a
.nextMove
	pop bc
	dec b
	jr nz, .pp
	ld hl, MON_MAXHP - MON_HP
	add hl, de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ret
