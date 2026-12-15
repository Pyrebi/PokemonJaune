_PokemonText::
	text "#MON!"
	done

_PokemartGreetingText::
	text "Bonjour!"
	next "Je peux t'aider?"
	done

_PokemonFaintedText::
	text_ram wNameBuffer
	text_start
	line "est K.O.!"
	done

_PlayerBlackedOutText::
	text "<PLAYER> n'a plus"
	line "de #MON en"
	cont "forme!"

	para "<PLAYER> est"
	line "hors-jeu!"
	prompt

_RepelWoreOffText::
	text "L'effet du"
	line "REPOUSSE s'est"
	cont "dissipé."
	done

_NoBicycleText::
	text "Tu n'as pas de"
	line "BICYCLETTE."
	prompt

_UseAnotherRepelText::
	text "Utiliser un autre"
	line "@"
	text_ram wNameBuffer
	text "?"
	done

_UsedAnotherRepelText::
	text "<PLAYER> utilise"
	line "@"
	text_ram wNameBuffer
	text "!"
	done

_PokemartBuyingGreetingText::
	text "Prends ton temps."
	done

_PokemartTellBuyPriceText::
	text_ram wStringBuffer
	text "?"
	line "Ca fera"
	cont "¥@"
	text_bcd hMoney, 3 | LEADING_ZEROES | LEFT_ALIGN
	text ". OK?"
	done

_PokemartBoughtItemText::
	text "Voilà! Merci"
	line "beaucoup!"
	prompt

_PokemartNotEnoughMoneyText::
	text "Tu n'as pas assez"
	line "d'argent."
	prompt

_PokemartItemBagFullText::
	text "Tu ne peux plus"
	line "porter d'objets."
	prompt

_PokemonSellingGreetingText::
	text "Que veux-tu"
	line "vendre?"
	done

_PokemartTellSellPriceText::
	text "Je t'en donne"
	line "¥@"
	text_bcd hMoney, 3 | LEADING_ZEROES | LEFT_ALIGN
	text "."
	done

_PokemartItemBagEmptyText::
	text "Tu n'as rien à"
	line "vendre."
	prompt

_PokemartUnsellableItemText::
	text "Je ne peux pas"
	line "acheter ça."
	prompt

_PokemartThankYouText::
	text "Merci!"
	done

_PokemartAnythingElseText::
	text "Puis-je faire"
	line "autre chose pour"
	cont "toi?"
	done

_LearnedMove1Text::
	text_ram wLearnMoveMonName
	text " apprend"
	line "@"
	text_ram wStringBuffer
	text "!@"
	text_end

_WhichMoveToForgetText::
	text "Quelle capacité"
	next "faut-il oublier?"
	done

_AbandonLearningText::
	text "Abandonner"
	line "@"
	text_ram wStringBuffer
	text "?"
	done

_DidNotLearnText::
	text_ram wLearnMoveMonName
	text_start
	line "n'a pas appris"
	cont "@"
	text_ram wStringBuffer
	text "!"
	prompt

_TryingToLearnText::
	text_ram wLearnMoveMonName
	text " veut"
	line "apprendre"
	cont "@"
	text_ram wStringBuffer
	text "!"
	cont "(PUISSANCE @"
	text_ram wMovePowerText
	text ")"

	para "Mais @"
	text_ram wLearnMoveMonName
	text_start
	line "ne peut connaître"
	cont "que 4 capacités!"

	para "Oublier une"
	line "capacité pour"
	cont "@"
	text_ram wStringBuffer
	text "?"
	done

_OneTwoAndText::
	text "1, 2 et...@"
	text_end

_PoofText::
	text " Tadaa!@"
	text_end

_ForgotAndText::
	text_start
	para "@"
	text_ram wLearnMoveMonName
	text " oublie"
	line "@"
	text_ram wNameBuffer
	text "!"

	para "Et..."
	prompt

_HMCantDeleteText::
	text "Les capacités CS"
	line "ne peuvent pas"
	cont "être oubliées!"
	prompt

_PokemonCenterWelcomeText::
	text "Bienvenue au"
	line "CENTRE #MON!"

	para "Nous soignons vos"
	line "#MON pour"
	cont "qu'ils soient en"
	cont "pleine forme!"
	prompt

_ShallWeHealYourPokemonText::
	text "Voulez-vous"
	line "soigner vos"
	cont "#MON?"
	done

_NeedYourPokemonText::
	text "OK. Confiez-nous"
	line "vos #MON."
	done

_PCGiftMonsText::
	text "Cadeau du PROF."
	line "CHEN: 8 #MON"
	cont "t'attendent dans"
	cont "la BOITE!"
	prompt

_PCGiftBoxFullText::
	text "Cadeau du PROF."
	line "CHEN: libère 8"
	cont "places dans la"
	cont "BOITE!"
	prompt

_HoFGiftMonsText::
	text "Les CHAMPIONS et"
	line "le CONSEIL 4 te"
	cont "confient leurs"
	cont "#MON!"

	para "13 #MON"
	line "t'attendent dans"
	cont "la BOITE!"
	prompt

_HoFGiftRocketText::
	text "Il y a aussi un"
	line "mot: Prends soin"
	cont "de MIAOUSS!"
	cont "JESSIE et JAMES"
	prompt

_HoFGiftBoxFullText::
	text "Les CHAMPIONS ont"
	line "un cadeau pour"
	cont "toi: libère 13"
	cont "places dans la"
	cont "BOITE!"
	prompt

_PostLeagueGiftMomText::
	text "MAMAN: Ce M.MIME"
	line "m'aide beaucoup à"
	cont "la maison..."

	para "Mais je crois"
	line "qu'il rêve"
	cont "d'aventure."
	cont "Emmène-le!"
	prompt

_PostLeagueGiftBillText::
	text "LEO: Tu te"
	line "souviens de mon"
	cont "accident?"

	para "Le MELOFEE avec"
	line "qui j'ai été"
	cont "fusionné ne veut"
	cont "plus me quitter!"

	para "Mais il t'admire,"
	line "champion! Prends-"
	cont "en soin!"
	prompt

_PostLeagueGiftFujiText::
	text "M.FUJI: Ce petit"
	line "OSSELAIT a perdu"
	cont "sa mère à la TOUR"
	cont "#MON..."

	para "Grâce à toi, son"
	line "esprit repose en"
	cont "paix. Il veut te"
	cont "suivre."
	prompt

_PostLeagueGiftChanseyText::
	text "JOELLE: Mon"
	line "LEVEINARD veut"
	cont "voyager avec le"
	cont "nouveau champion!"

	para "Il saura soigner"
	line "tes #MON."
	prompt

_PostLeagueGiftJennyText::
	text "AGENT JENNY:"
	line "Félicitations,"
	cont "champion!"

	para "Mon CANINOS a"
	line "flairé un vrai"
	cont "héros. Il veut"
	cont "faire équipe avec"
	cont "toi!"
	prompt

_PostLeagueGiftCopycatText::
	text "La COPIEUSE: Un"
	line "champion! Je vais"
	cont "t'imiter!"

	para "Mon METAMORPH,"
	line "lui, imite tout"
	cont "le monde. Prends-"
	cont "le, il copiera"
	cont "tes adversaires!"
	prompt

_PostLeagueGiftJigglypuffText::
	text "RONDOUDOU: Rondou"
	line "dou dou..."

	para "Tu es le seul à"
	line "avoir écouté sa"
	cont "chanson jusqu'au"
	cont "bout!"

	para "RONDOUDOU veut te"
	line "suivre!"
	prompt

_PostLeagueGiftMelanieText::
	text "MELANIE: Ce"
	line "SABELETTE avait"
	cont "été abandonné..."

	para "Il a retrouvé le"
	line "sourire. Un"
	cont "champion comme"
	cont "toi saura le"
	cont "rendre fort!"
	prompt

_PostLeagueGiftWardenText::
	text "GARDIEN: Grâce à"
	line "mon dentier, je"
	cont "parle enfin bien!"

	para "Ce KANGOUREX du"
	line "PARC SAFARI veut"
	cont "partir à"
	cont "l'aventure avec"
	cont "toi!"
	prompt

_PCHealedText::
	text "Tes #MON sont"
	line "en pleine forme!"
	prompt

_PokemonFightingFitText::
	text "Merci! Vos"
	line "#MON sont en"
	cont "pleine forme!"
	prompt

_PokemonCenterFarewellText::
	text "A bientôt!"
	done

_LooksContentText::
	text "Il a l'air de"
	line "dormir"
	cont "paisiblement."
	done

_CableClubNPCAreaReservedFor2FriendsLinkedByCableText::
	text "Cette zone est"
	line "réservée à 2 amis"
	cont "reliés par un"
	cont "câble."
	done

_CableClubNPCWelcomeText::
	text "Bienvenue au Club"
	line "Câble!"
	done

_CableClubNPCPleaseApplyHereHaveToSaveText::
	text "Inscris-toi ici."

	para "Avant la"
	line "connexion, il"
	cont "faut sauvegarder"
	cont "la partie."
	done
