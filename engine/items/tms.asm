; tests if mon [wCurPartySpecies] can learn move [wMoveNum]
CanLearnTM:
; le Super PIKACHU (PIKACHU de départ) peut apprendre SURF, comme le PIKACHU
; surfeur de l'événement d'origine
	ld a, [wMoveNum]
	cp SURF
	jr nz, .normal
	ld a, [wWhichPokemon]
	ld hl, wPartyMon1CatchRate
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld a, [hl]
	cp SUPER_MON_MARK
	jr nz, .normal
	ld c, 1
	ret
.normal
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetMonHeader
	ld hl, wMonHLearnset
	push hl
	ld a, [wMoveNum]
	ld b, a
	ld c, $0
	ld hl, TechnicalMachines
.findTMloop
	ld a, [hli]
	cp -1 ; reached terminator?
	jr z, .done
	cp b
	jr z, .TMfoundLoop
	inc c
	jr .findTMloop
.TMfoundLoop
	pop hl
	ld b, FLAG_TEST
	predef_jump FlagActionPredef
.done
	pop hl
	ld c, 0
	ret

; converts TM/HM number in [wTempTMHM] into move number
; HMs start at 51
TMToMove::
	ld a, [wTempTMHM]
	dec a
	ld hl, TechnicalMachines
	ld b, $0
	ld c, a
	add hl, bc
	ld a, [hl]
	ld [wTempTMHM], a
	ret

INCLUDE "data/moves/tmhm_moves.asm"
