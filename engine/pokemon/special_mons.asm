SECTION "Special Mons", ROMX

; Pokémon « spéciaux » du joueur (hl = début de sa structure, conservé) :
; PIKACHU obtenu hors combat (celui du PROF.CHEN) = super, autres Pokémon
; obtenus hors combat (cadeaux, CASINO, fossiles...) et légendaires = stars.
; Ils reçoivent une marque (octet du taux de capture) et l'EXP de stats au
; maximum ; le bonus de stats est appliqué par CalcStats_.
MarkSpecialMon::
	push de
	call .mark_
	pop de
	ret
.mark_
	push hl
	ld a, [wIsInBattle]
	and a
	ld a, [wCurPartySpecies]
	jr nz, .caught
	cp PIKACHU
	ld c, SUPER_MON_MARK
	jr z, .mark
	ld c, STAR_MON_MARK
	jr .mark
.caught
	ld hl, SpecialWildMons
	ld de, 1
	call IsInArray
	pop hl
	ret nc
	push hl
	ld c, STAR_MON_MARK
.mark
	pop hl
	push hl
	ld de, MON_CATCH_RATE
	add hl, de
	ld [hl], c
	ld de, MON_HP_EXP - MON_CATCH_RATE
	add hl, de
	ld a, $ff
	ld b, NUM_STATS * 2
.statExpLoop
	ld [hli], a
	dec b
	jr nz, .statExpLoop
	pop hl
	push hl
	call SetPPUpsOfMon
	pop hl
	ret

MarkSpecialMonFromDE::
	ld h, d
	ld l, e
	jp MarkSpecialMon

MarkSpecialBoxMon::
	ld hl, wBoxMon1
	jp MarkSpecialMon

SpecialWildMons:
	db ARTICUNO, ZAPDOS, MOLTRES, MEWTWO, MEW, -1

; CalcStats (voir home/move_mon.asm) puis, pour les #MON du joueur (b = 1),
; bonus des Pokémon marqués : x1,5 (super) ou x1,25 (star), plafond 999.
CalcStats_::
	ld c, $0
.statsLoop
	inc c
	call CalcStat
	ldh a, [hMultiplicand+1]
	ld [de], a
	inc de
	ldh a, [hMultiplicand+2]
	ld [de], a
	inc de
	ld a, c
	cp NUM_STATS
	jr nz, .statsLoop
	ld a, b
	and a
	ret z ; ennemis (statistiques sans EXP de stats)
	push bc
	push de
	push hl
	ld bc, MON_CATCH_RATE - (MON_HP_EXP - 1)
	add hl, bc
	ld a, [hl]
	ld c, 1 ; x1,5 = x + x/2
	cp SUPER_MON_MARK
	jr z, .boost
	inc c   ; x1,25 = x + x/4
	cp STAR_MON_MARK
	jr nz, .done
.boost
	ld h, d
	ld l, e ; hl = fin des stats
	ld b, NUM_STATS
.boostLoop
	dec hl
	dec hl ; octet fort de la stat
	push bc
	push hl
	ld a, [hli]
	ld d, a
	ld e, [hl] ; de = stat
	ld b, d
	ld a, e
.shift
	srl b
	rra
	dec c
	jr nz, .shift
	add e
	ld e, a
	ld a, b
	adc d
	ld d, a ; de = stat + stat >> c
	cp HIGH(MAX_STAT_VALUE)
	jr c, .store
	jr nz, .cap
	ld a, e
	cp LOW(MAX_STAT_VALUE) + 1
	jr c, .store
.cap
	ld de, MAX_STAT_VALUE
.store
	pop hl
	ld a, d
	ld [hli], a
	ld [hl], e
	dec hl
	pop bc
	dec b
	jr nz, .boostLoop
.done
	pop hl
	pop de
	pop bc
	ret

; partie commencée avant cette version : le PIKACHU de départ de l'équipe
; devient « super » (marque, EXP de stats au maximum, stats recalculées)
UpgradeStarterPikachu::
	xor a
	ld [wWhichPokemon], a
.loop
	ld a, [wWhichPokemon]
	ld hl, wPartyCount
	cp [hl]
	ret nc
	callfar IsThisPartyMonStarterPikachu
	jr nc, .next
	ld a, [wWhichPokemon]
	ld hl, wPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	push hl
	ld bc, MON_CATCH_RATE
	add hl, bc
	ld a, [hl]
	pop hl
	cp SUPER_MON_MARK
	jr z, .next
	xor a
	ld [wIsInBattle], a
	ld a, PIKACHU
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	call MarkSpecialMon
	push hl
	call GetMonHeader
	pop hl
	ld bc, MON_LEVEL
	add hl, bc
	ld a, [hli]
	ld [wCurEnemyLevel], a
	ld d, h
	ld e, l ; de = stats
	ld bc, (MON_HP_EXP - 1) - MON_STATS
	add hl, bc
	ld b, 1
	call CalcStats
.next
	ld hl, wWhichPokemon
	inc [hl]
	jr .loop

; #MON emblématiques de la série, donnés une fois au niveau 5 dans la BOITE
; la première fois qu'un PC est allumé (stars : voir MarkSpecialMon)
DEF PC_GIFT_LEVEL EQU 5
DEF POST_LEAGUE_GIFT_LEVEL EQU 30
GivePCStarMons::
	ld a, [wPCGiftsGiven]
	and a
	jr nz, .hallOfFame
	ld a, [wBoxCount]
	cp MONS_PER_BOX - (PCGiftMons.end - PCGiftMons - 1) + 1
	jr nc, .boxFull
	ld hl, PCGiftMons
	ld d, PC_GIFT_LEVEL
	call SendGiftMonsToBox
	ld hl, .giftText
	call PrintText
.hallOfFame
; après la Ligue : les #MON des CHAMPIONS et du CONSEIL 4 (et le MIAOUSS de la TEAM ROCKET)
	ld a, [wNumHoFTeams]
	and a
	ret z
	CheckEvent EVENT_GOT_HOF_GIFT_MONS
	ret nz
	ld a, [wBoxCount]
	cp MONS_PER_BOX - (HoFGiftMons.end - HoFGiftMons - 1) + 1
	jr nc, .hofBoxFull
	ld hl, HoFGiftMons
	ld d, POST_LEAGUE_GIFT_LEVEL
	call SendGiftMonsToBox
	SetEvent EVENT_GOT_HOF_GIFT_MONS
	ld hl, .hofGiftText
	jp PrintText
.boxFull
	ld hl, .boxFullText
	jp PrintText
.hofBoxFull
	ld hl, .hofBoxFullText
	jp PrintText
.giftText
	text_far _PCGiftMonsText
	sound_get_item_1
	text_end
.boxFullText
	text_far _PCGiftBoxFullText
	text_end
.hofGiftText
	text_far _HoFGiftMonsText
	sound_get_item_1
	text_far _HoFGiftRocketText
	text_end
.hofBoxFullText
	text_far _HoFGiftBoxFullText
	text_end

; envoie dans la BOITE les #MON de la liste hl (terminée par -1) au niveau d,
; sans demande de surnom ; marque wPCGiftsGiven (cadeau du PROF.CHEN) comme fait
SendGiftMonsToBox:
	ld a, $ff ; en cours (pas de demande de surnom)
	ld [wPCGiftsGiven], a
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	push hl
	push de
	ld [wCurPartySpecies], a
	ld [wEnemyMonSpecies2], a
	ld a, d
	ld [wCurEnemyLevel], a
	xor a
	ld [wEnemyBattleStatus3], a
	callfar LoadEnemyMonData
; Pokédex : vu et possédé
	ld a, [wCurPartySpecies]
	ld [wPokedexNum], a
	predef IndexToPokedex
	ld a, [wPokedexNum]
	dec a
	ld c, a
	ld b, FLAG_SET
	push bc
	ld hl, wPokedexOwned
	predef FlagActionPredef
	pop bc
	ld hl, wPokedexSeen
	predef FlagActionPredef
	callfar SendNewMonToBox
	pop de
	pop hl
	jr .loop
.done
	ld a, 1
	ld [wPCGiftsGiven], a
	ret

; dans l'ordre inverse (chaque nouveau #MON prend la première place)
PCGiftMons:
	db SNORLAX, GRIMER, GASTLY, TAUROS, MANKEY, KRABBY, PIDGEY, CATERPIE, -1
.end

; MIAOUSS (TEAM ROCKET), PETER, AGATHA, ALDO, OLGA,
; GIOVANNI, AUGUSTE, MORGANE, KOGA, ERIKA, MAJOR BOB, ONDINE, PIERRE
HoFGiftMons:
	db MEOWTH, DRATINI, ZUBAT, MACHOP, SEEL
	db PERSIAN, MAGMAR, ABRA, KOFFING, ODDISH, RAICHU, STARYU, ONIX, -1
.end

; cadeau d'un personnage après la Ligue (e = numéro POST_LEAGUE_GIFT_*).
; renvoie carry si le personnage a parlé du cadeau (son texte habituel est alors sauté)
PostLeagueGift::
	ld a, [wNumHoFTeams]
	and a
	ret z
	ASSERT EVENT_POST_LEAGUE_GIFT_MOM + NUM_POST_LEAGUE_GIFTS <= $100
	push de
	ld a, e
	add EVENT_POST_LEAGUE_GIFT_MOM
	ld c, a
	ld b, FLAG_TEST
	ld hl, wEventFlags
	predef FlagActionPredef
	pop de
	ld a, c
	and a
	ret nz ; déjà donné (carry nul)
	push de
	ld d, 0
	ld hl, PostLeagueGiftMons
	add hl, de
	add hl, de
	add hl, de
	ld a, [hli]
	push af
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call PrintText
	pop af
	ld b, a
	ld c, POST_LEAGUE_GIFT_LEVEL
	call GivePokemon
	pop de
	jr nc, .notGiven
	ld a, e
	add EVENT_POST_LEAGUE_GIFT_MOM
	ld c, a
	ld b, FLAG_SET
	ld hl, wEventFlags
	predef FlagActionPredef
.notGiven
	scf
	ret

; #MON, texte d'introduction (dans l'ordre des POST_LEAGUE_GIFT_*)
PostLeagueGiftMons:
	dbw MR_MIME, .mom
	dbw CLEFAIRY, .bill
	dbw CUBONE, .fuji
	dbw CHANSEY, .chansey
	dbw GROWLITHE, .jenny
	dbw DITTO, .copycat
	dbw JIGGLYPUFF, .jigglypuff
	dbw SANDSHREW, .melanie
	dbw KANGASKHAN, .warden
.mom
	text_far _PostLeagueGiftMomText
	text_end
.bill
	text_far _PostLeagueGiftBillText
	text_end
.fuji
	text_far _PostLeagueGiftFujiText
	text_end
.chansey
	text_far _PostLeagueGiftChanseyText
	text_end
.jenny
	text_far _PostLeagueGiftJennyText
	text_end
.copycat
	text_far _PostLeagueGiftCopycatText
	text_end
.jigglypuff
	text_far _PostLeagueGiftJigglypuffText
	text_end
.melanie
	text_far _PostLeagueGiftMelanieText
	text_end
.warden
	text_far _PostLeagueGiftWardenText
	text_end

; Pokémon spéciaux de l'équipe : 3 PP Plus sur chaque capacité (bits PP_UP_MASK),
; les PP correspondants sont ajoutés ensuite par HealParty (RestoreBonusPP)
SetSpecialMonsPPUps::
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld hl, wPartyMon1
.monLoop
	push hl
	ld de, MON_CATCH_RATE
	add hl, de
	ld a, [hl]
	cp SUPER_MON_MARK
	jr z, .special
	cp STAR_MON_MARK
	jr nz, .next
.special
	pop hl
	push hl
	call SetPPUpsOfMon
.next
	pop hl
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	dec c
	jr nz, .monLoop
	ret

; hl = début de la structure du #MON : bits PP Plus au maximum pour ses capacités
SetPPUpsOfMon:
	push bc
	ld de, MON_MOVES
	add hl, de
	ld b, NUM_MOVES
.moveLoop
	ld a, [hl]
	and a
	jr z, .nextMove
	push hl
	ld de, MON_PP - MON_MOVES
	add hl, de
	ld a, [hl]
	or PP_UP_MASK
	ld [hl], a
	pop hl
.nextMove
	inc hl
	dec b
	jr nz, .moveLoop
	pop bc
	ret

; EXP PARTAGEE : chaque #MON en forme qui n'a pas combattu gagne la moitié de
; l'EXP (après celle des combattants). d = #MON ayant combattu (bits)
GiveExpShareToParty::
	ld hl, wEnemyMonBaseStats
	ld b, wEnemyMonBaseExp + 1 - wEnemyMonBaseStats
.halve
	srl [hl]
	inc hl
	dec b
	jr nz, .halve
	ld a, TRUE
	ld [wBoostExpByExpAll], a
	ld e, 0
.loop
	ld a, [wPartyCount]
	cp e
	jr z, .done
	push de
	ld a, d
	ld b, e
	inc b
.shift
	dec b
	jr z, .tested
	rrca
	jr .shift
.tested
	and 1
	jr nz, .skip ; a combattu : déjà servi
	ld a, 1
	ld b, e
	inc b
.mask
	dec b
	jr z, .gotMask
	add a
	jr .mask
.gotMask
	ld [wPartyGainExpFlags], a
	callfar GainExperience
.skip
	pop de
	inc e
	jr .loop
.done
	xor a
	ld [wBoostExpByExpAll], a
	ret
