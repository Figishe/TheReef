// **********************************************
// Standard	Voice Module
// **********************************************

// Diese Klasse	kann beliebig von den Skriptern	erweitert um
// "VAR	STRING xxxx" erweitert werden, diese kцnnen	dann in	den
// einzelnen SVM - Instanzen initialisiert werden.


CLASS C_SVM
{
// SC hat Waffe oder Magie gezogen oder zielt auf NSC
	VAR	STRING	StopMagic;					// NSC  sieht wie in seiner Nдhe gezaubert wird -> er fordert auf, damit aufzuhцren!
	VAR	STRING	ISaidStopMagic;				// NSC hat bereits mit $StopMagic gewarnt und greift nun an	(nachdem er	diesen Satz	gesagt hat;	WICHTIG: dies ist KEINE	letzte Warnung,	sonder sofort Angriff!)

	var string	WeaponDown				;	//ZS_AssessFighter: SC steht mit gezogener Waffe vor NSC -> NSC ist NEUTRAL zu SC	-> (herausfordernd,	bei	Pьnten-Stimme etwas	unsicher, trotzdem kernig)
	var string	ISaidWeaponDown			;	//Kommt nachdem der SC $WeaponDown ignoriert hat!

	VAR	STRING	WatchYourAim;				// ein FRIENDLY-SC zielt mit einer Fernkampfwaffe auf den NSC .	'PaЯ auf! Ziel woanders	hin!' B_Orc_AssessThreat hat das auch noch
	var string	WatchYourAimAngry		;	// SC zielt mit einer Fernkampfwaffe auf den Angry-NSC. (genervte Auffordern, damit	aufzuhцren)
	VAR	STRING	WhatAreYouDoing;			// NSC wird von einem FRIENDLY-SC/NSC geschlagen

// SC hat Waffe weggesteckt, NSC beendet Kampf
	VAR	STRING	LetsForgetOurLittleFight;	//Friede, kann direkt kommen ( Wenn freundliche kдmpfen und der Spieler die Waffe wegsteckt) oder als Reaction ьber das news-Gedдchtnis, sollte daher Zeitneutral sein (--> nicht wie jetzt lass uns den Streit von letztens vergessen

// NSC hat Gegner aus den Augen verloren
	VAR	STRING	Strange			;			// 1. NSC wird attackiert -> rennt mit gezogener Waffe zum Angreifer ->	kann ihn plцtzlich nicht mehr entdecken	-> (muttering to himself)
											// 2. NSC sieht	einen Mord -> rennt	mit	gezogener Waffe	zum	Mцrder -> kann ihn plцtzlich nicht mehr	entdecken

// NSC greift an!
	var string	DieMonster				;	// NSC greift Monster an -> "Aus dir mach ich Gulasch, Drecksvieh!"
	var string	DieMOrtalEnemy;				// Der Nsc greift an, da er durch die Story permanent Hostile ist, d.h. die Lager sind in Blutfehde

	VAR	STRING	NowWait;					// NSC hat den SC frьher noch NICHT besiegt -> SC greift den NSC an -> "Na warte!"
	VAR	STRING	YouStillNotHaveEnough	;	// NSC hat den SC frьher besiegt ->	SC greift den NSC an -> "Hast du immer noch nicht genug?!"

	var	string	YouAskedForIt			;	// 1. SC hat eine Aufforderung ignoriert: den Raum zu verlassen, ein Item zurьckzugeben, seine Waffe wegzustecken -> "Wer nicht hцren will muЯ fьhlen..."
	var string	NowWaitIntruder			;	// SC hat einen bewachten Durchgang durchbrochen...

	var	string	IWillTeachYouRespectForForeignProperty;	// 1. SC benutzt ein Besitz-Mob(Tьr,Fallgitter-Drehkreuz,Kiste,...) und	wird ohne Vorwarnung attackiert
											// 2. SC trдgt Waffe des NSCs -> NSC ist stдrker und holt sie sich mit Gewalt wieder ->	vorher dieser Spruch

	VAR	STRING	DirtyThief;					// 1. NSC ertappt den (schwдcheren)	SC mit den Fingern in den eigenen Taschen
											// 2. NSC sieht	wie	der	(schwдchere) SC	etwas nimmt, daЯ ihm gehцrt	(z.B. Waffe	auf	den	Tisch)
											// 3. NSC sieht	feindlichen, schwдcheren SC, der ihn vorher	mal	beklaut	hat	und	sagt ihm diesen	Spruch,	bevor er angreift "Da hab ich Dich also	wieder,	Du dreckiger Dieb"
											// 4. Nsc ist in einen Raum eingedrungen

	var string	YouAttackedMyCharge		;	// SC/NSC greift einen Schьtzling einer NSC-Wache an -> Wache attackiert den Angreifer danach
	var string	YouKilledOneOfUs;			// NSC erblickt feindlichen SC, der einen Freund des NSCs getцtet hat -> Angriff!

// im Kampf
	VAR	STRING	Dead			;			// Tцdlich verletzt
	VAR	STRING	Aargh_1			;			// Treffer kassiert im Kampf	
	VAR	STRING	Aargh_2			;			// Treffer kassiert im Kampf	
	VAR	STRING	Aargh_3			;			// Treffer kassiert im Kampf	

	var string	Berzerk			;			// Wahnsinnsschrei im Zustand der Raserei!

// SC hat NSC niedergeschlagen oder bedroht
	VAR	STRING	YoullBeSorryForThis;		// NSC wurde durch SC/aNSC besiegt und wacht aus der Ohnmacht wieder auf: 'Das wird	Dir	noch leidtun!'

	VAR	STRING	YesYes			;			// 1. NSC wurde	im Kampf besiegt ->	erwacht	wieder ist aber	schдcher als sein Kontrahent
											// 2. SC zieht Waffe oder nдhert sich mit Waffe und NSC ist schwдcher als SC
// NSC flieht
	var string	ShitWhatAMonster		;	// NSC flieht vor zu starkem Monster -> "ScheiЯe, was ein Hцllenvieh. Nichts wie weg!"
	VAR	STRING	Help;						// NSC flieht vor Gegner, Babe Nsc flieht vor Spieler, Orcs haben das auch
	var	STRING	WeWillMeetAgain;			// NSC flieht vor Gegner, ist aber eigentlich Stдrker als er, ist aber trotzdem besiegt worden

// SC wurde von NSC besiegt und wird geplьndert
	VAR	STRING	NeverTryThatAgain	;		// NSC hat Gegner besiegt -> ("Versuch das NIE wieder!!")
	var string	ITakeYourWeapon;			// NSC plьndert bewuЯtlosen SC/aNSC. Wдhrend er sich bьckt, um nach der vom Besiegten fallengelassenen Waffe zu greifen sagt er diesen Spruch.
	VAR	STRING	ITookYourOre	;			// NSC plьndert bewuЯtlosen SC/aNSC. Nachdem er sich einen Teil des Erzes genommen hat, sagt er diesen Spruch.
	var string	ShitNoOre		;			// NSC дrgert sich darьber, daЯ er beim Durchsuchen eines bewuЯtlosen/toten Kцrpers kein Erz gefunden hat!

// NSC verwarnt SC
	VAR	STRING	HandsOff;					// SC manipuliert ein MOB (Drehkreuz, Truhe, Tьr) und ein befreundeter bzw. gildengleicher NSC sieht das...
	VAR	STRING	GetOutOfHere		;		// NSC erwischt	schwдcheren	SC in seiner Hьtte -> ("Raus hier")	(SC	soll aus Raum gehen)
	var	string	YouViolatedForbiddenTerritory		;	// SC wird beim Betreten eines verbotenen Portalraums erwischt -> Warnung!

	var	STRING	YouWannaFoolMe;				// SC schnappt NSC ein Item vor der Nase weg und wird mit $GiveItToMe aufgefordert es zurьckzugeben -> SC gibt ein falsches Item an den NSC -> 'Willst Du mich verarschen'

	VAR	STRING	WhatsThisSupposedToBe	;	// 1. SC schleicht vor den Augen des NSCs -> "Was schleichst Du	hier rum?" (besser als "Was	soll das denn werden", weil	besseres Feedback!)
											// 2. SC bewegt	sich hinter	einer Wache	-> diese dreht sich	um und sagt	dann
	var string	WhyAreYouInHere			;	//im ZS_ClearRoom / SC steht in verbotenem Portalraum	-> schwдcherer NSC fragt
	var string	WhatDidYouInThere		;	// Wache sieht Sc aus einer Hьtte rauskommen und verwarnt ihn, ohne das ein Angriff folgt

	VAR	STRING	WiseMove;					// 1. NSC wurde	gewarnt, seine Waffe wegzustecken ($RemoveYourWeapon) -> SC	befolgt	dies und steckt	die	Waffe weg
											// 2. SC steht in verbotenem Raum und wird mit $GetOutOfHere aufgefordert, rauszugehen -> SC befolgt die Aufforderung
											// 3. SC hat NSC ein Item vor der Nase weggeschnappt und wurde mit $GiveItToMe aufgefordert	es zurьckzugeben ->	SC gehorcht

// NSC alarmiert/warnt andere NSCs vor SC
	VAR	STRING	Alarm;						// Wache alarmiert die Sichtung	eines permanent	HOSTILE	SC/aNSC	"Alaaaaaaarm!!!!!"
											// Nicht Wache sieht wie ein Portalraum betreten wird, der einer Gilde zugeordnet ist und ruft die Wachen
											// Gemьse (NpcWorker) ruft Wachen nach einem Diebstahl/beobachteten Diebstahl etc.
	var string	IntruderAlert;				// SC hat einen bewachten Durchgang durchbrochen und die Wache alarmiert alle umstehenden
	VAR	STRING	BehindYou;					// NSC sieht, wie ein anderer NSC vom SC bestohlen wird	und	warnt das Opfer

// NSC beobachtet Kampf
	var	string	TheresAFight	;			// NSC entdeckt	einen Kampf	und	will zuschauen (ZS_WatchFight) -> vorher ein Spruch	wie	"Hey da	drьben gibt's einen	Kampf"
	VAR	STRING	HeyHeyHey;					// Hintergrund anfeuern	beim Beobachten	eines Kampfes: 'Hau	ihm	aufs Maul!'	(kommt alle	paar Sekunden!)
	VAR	STRING	CheerFight;					// NSC ist im Zustand WatchFight: Neutraler	Kдmpfer	schlдgt irgendeinen Typen. '5 Erz auf den Dicken'
	VAR	STRING	CheerFriend;				// NSC ist im Zustand WatchFight: Freund landet	einen Treffer. 'Immer in die Fresse!'
	VAR	STRING	Ooh;						// NSC ist im Zustand WatchFight: Freund kriegt	aufs Maul. 'Mist - das tat weh.'
	var	STRING	YeahWellDone;				// NSC sieht, wie SC/aNSC, zu dem er ANGRY/HOSTILE ist getцtet wird. 'Gut gemacht, das hat sie Sau verdient.'

// NSC-Gegner flieht
	VAR	STRING	RunCoward;					// 1. Der NSC befindet sich	im Zustand WatchFight -> einer der Kдmpfer haut	ab
											// 2. Der Gegner des NSCs flieht
	var	string	HeDefeatedHim	;			// NSC sieht wie ein SC/aNSC einen anderen aNSC/SC besiegt 	(WICHTIG: dies ist der normale Ausgang!)
	var	string	HeDeservedIt	;			// NSC sieht wie ein SC/aNSC, zu dem er	ANGRY/HOSTILE steht, besiegt wird -> ("DAS hat er verdient!")
	var	string	HeKilledHim		;			// NSC sieht wie ein SC/aNSC einen anderen aNSC/SC tцtet	(WICHTIG: dies ist ein Skandal, niemand wird normalerweise	in einer "Schlдgerei" getцtet)
	var	string	ItWasAGoodFight	;			// NSC sieht wie ein FRIENDLY/NEUTRAL-SC/aNSC einen	anderen	besiegt

	VAR	STRING	Awake			;			// NSC wacht aus dem Zustand Sleep wieder auf (Aufwachen, rдkeln)

// GrьЯe
	VAR	STRING	FriendlyGreetings;			// 1. Am Anfang	eines Dialoges, wenn NSC FRIENDLY/NEUTRAL zum SC,  2. Wenn sie sich unterwegs begegnen.
	VAR	STRING	ALGreetings;				// 1. Am Anfang	eines Dialoges, wenn NSC und SC aus Altem Lager und FRIENDLY/NEUTRAL ('Fьr Gomez'), 2. Wenn sie sich unterwegs begegnen.
	var	STRING	MageGreetings;				// 1. Am Anfang	eines Dialoges, wenn NSC und SC beide Magier und FRIENDLY/NEUTRAL, 2. Wenn sie sich unterwegs begegnen.
	VAR	STRING	SectGreetings;				// 1. Am Anfang	eines Dialoges, wenn NSC aus Psi-Camp und FRIENDLY/NEUTRAL	zum	SC ('Erwache. Der Schlдfer erwache.') 2. Wenn sie sich unterwegs begegnen.

	var string	ThereHeIs;					// NSC zeigt SC wo ein anderer NSC steht nach dem der SC gefragt hat: "Da drьben ist er"

// Lehrer-Kommentare
	var string	NoLearnNoPoints			;	// NSC-Lehrer verbietet Steigerung - keine Lernpunkte!
	var string	NoLearnOverMax			;	// NSC-Lehrer verbietet Attribut-Steigerung ьber 100
	var string	NoLearnYouAlreadyKnow	;	// Du muЯt erst Fortgeschritten sein, bevor du ein Meister werden kannst!
	var string	NoLearnYoureBetter		;	// Du bist jetzt schon besser!

// NSC spricht SC an
	VAR	STRING	HeyYou;						// z.B. Wache, die den SC im Rдumen erwischt, wo er nicht hin darf sagt HeyYou, und geht dann zum SC

// NSC will nicht reden
	VAR	STRING	NotNow;						// NSC / Babe wird vom SC angesprochen,	lehnt aber ein Gesprдch	ab.

// SC zu nah
	VAR	STRING	WhatDoYouWant;				// SC rьckt NSC zu dicht auf die Pelle -> "Kann ich was fьr Dich tun?"
	VAR	STRING	ISaidWhatDoYouWant;			// NSC hat $WhatDoYouWant gesagt, aber der SC hat nicht reagiert -> "Was willst Du?"
// SC im Weg
	VAR	STRING	MakeWay;					// SC steht	schwдcherem NSC im Weg	-> Aufforderung, Platz zu	machen
	VAR	STRING	OutOfMyWay;					// SC steht stдrkerem NSC (Magier, Erzbaron) im Weg -> aggressive Aufforderung, Platz zu machen
	VAR	STRING	YouDeafOrWhat;				// SC folgt	nicht der Aufforderung des stдrkeren NSCs	-> letzte Warnung, danach Angriff

// SC spricht NSC an, der ihn besiegt hat
	VAR	STRING	LookingForTroubleAgain;		//Erster Satz eines Dialoges, nachdem der NSC und der SC gekдmpft haben (entweder wurde der SC besiegt oder es gab keinen klaren Ausgang des Kampfes)

// NSC ist schwдcher...
	var string	LookAway;					// Eingeschьchterter NSC guckt weg bei bedrohlichen Situationen
	VAR	STRING	OkayKeepIt;					// SC trдgt	Waffe des schдcheren NSCs -> NSCs verlangt die Waffe zurьck	($GiveItToMe) -> SC	bedroht	NSC	-> ("Okay, okay, du	kannst das Ding	behalten..." zurьckweichen)
	VAR	STRING	WhatsThat;					// Verwandelter SC wird vor den Augen des NSCs wieder zum Menschen (Erschreckter Ausruf) Nsc wird aus dem MagicSleep wieder wach und wundert sich...

	VAR	STRING	ThatsMyWeapon;				// SC trдgt	eine Waffe,	die	dem	NSC	gehцrt -> Folge: ZS_GetBackBelongings
	VAR	STRING	GiveItToMe;					// 1. SC trдgt Waffe des NSCs -> NSC ist schwдcher (also kein Kampf) ->	"Gib sie mir wieder"
	VAR	STRING	YouCanKeeptheCrap;			// 1. SC trдgt Waffe des schwдcheren NSCs ->	NSCs verlangt die Waffe	zurьck ($GiveItToMe) ->	SC geht	einfach	weg	-> ("Behalt	das	ScheiЯ-Ding	doch!)
											// 2. NSC will ein Item	aufheben und wird von einem	stдrkeren NSC gewarnt, der das auch	tun	will ->	unser NSC weicht zurьck

	VAR	STRING	TheyKilledMyFriend;			// NSC Tдter - NSC zu Opfer freundlich, zu Tдter freundlich oder neutral

	var	string	YouDisturbedMySlumber;		// NSC wurde vom SC	mittelsanft	aus	dem	Schlaf gerissen	(z.B. durch	Ansprechen)

// Angry NSCs kommentieren SC-Aktionen
	VAR	STRING	SuckerGotSome;				// Angry NSC hat gehцrt, daЯ der SC umgehauen wurde. "Das Dich jemand umgehauen hat, geschieht Dir Recht!"

	VAR	STRING	SuckerDefeatedEBr;			// Du hast einen	EBR	besiegt. Er war wirklich beeindruckt!
	VAR	STRING	SuckerDefeatedGur;			// Du hast einen	GUR	niedergeschlagen,	Du bist	ein	toter Mann
	VAR	STRING	SuckerDefeatedMage;			// (News) - im Stil von SuckerDefeatedXY

	var string	SuckerDefeatedNOV_Guard;	// Der Spieler hat einen Novizen umgehauen, Templer spricht den Spieler an, Templer ist ANGRY zu Spieler
	var string	SuckerDefeatedVLK_Guard;	// Der Spieler hat einen Schьtzling der Wache niedergeschlagen
	var string	YouDefeatedMyComrade;		// Wache stellt fest, das sie gesehen/gehцrt hat, daЯ ich eine andere Wache umgehauen habe
	var string	YouDefeatedNOV_Guard;		// Der Spieler hat einen Novizen umgehauen, Templer spricht den Spieler an, Templer ist NEUTRAL/FRIENDLY zu Spieler
	var string	YouDefeatedVLK_Guard;		// Der Spieler hat einen Buddler umgehauen, Wache spricht den Spieler an, Wache ist NEUTRAL/FRIENDLY zu Spieler
	VAR	STRING	YouStoleFromMe;				// Du Sau hast mich beklaut

//Wichtige Person (Lehrer, Auftraggeber?), hat davon gehцrt, daЯ Du Mist gebaut hat...
// FIXME: damit das so benutzt werden kann mьssen noch Anpassungen in der B_ReactToMemory.d gemacht werden
	VAR	STRING	YouStoleFromUs;				// eigene oder befreundete Gilde beklaut.
	VAR	STRING	YouStoleFromEBr;			// Erzbarone beklaut.
	VAR	STRING	YouStoleFromGur;			// Gurus beklaut.
	VAR	STRING	StoleFromMage;				// Magier beklaut.

	VAR	STRING	YouKilledMyFriend;			// jemand aus eigener oder befreundeter Gilde getцtet
	var	STRING	YouKilledEBr;				// Erzbaron getцtet
	VAR	STRING	YouKilledGur;				// Guru getцtet
	VAR	STRING	YouKilledMage;				// Guru getцtet

	VAR	STRING	YouKilledOCfolk;			// Gardist, Schatten oder Buddler getцtet.
	VAR	STRING	YouKilledNCfolk;			// Sцldner, Organisator, Schьrfer oder Bauer getцtet
	VAR	STRING	YouKilledPSIfolk;			// Templer oder Novize getцtet

	VAR	STRING	GetThingsRight;				//SC hat Mist gebaut. NSC sagt, "Das wieder hinzubiegen wird nicht einfach!"

	VAR	STRING	YouDefeatedMeWell;			//Zu SC	freundlich/neutral:	Du hast	mich ganz schцn	geplдttet

// Ambient-Unterhaltungen zwischen zwei NSCs (gemurmelte Wortfetzen, die zufдllig zu "Dialogen" zusammengewьrfelt werden...
	VAR	STRING	Smalltalk01;				// ...wenn Du meinst...
	VAR	STRING	Smalltalk02;				// ...kann schon sein...
	VAR	STRING	Smalltalk03;				// ...war nicht besonders schlau....
	VAR	STRING	Smalltalk04;				// ...ich halt mich da lieber raus...
	VAR	STRING	Smalltalk05;				// ...das ist wirklich nicht mein Problem...
	VAR	STRING	Smalltalk06;				// ...war doch klar, daЯ das Дrger gibt...
	VAR	STRING	Smalltalk07;				// ...aber behalt's fьr Dich, muЯ nicht gleich jeder wissen...
	VAR	STRING	Smalltalk08;				// ...das passiert mir nicht nochmal...
	VAR	STRING	Smalltalk09;				// ...an der Gechichte muЯ wohl doch was dran sein...
	VAR	STRING	Smalltalk10;				// ...man muЯ eben aufpassen was man rumerzдhlt...
	VAR	STRING	Smalltalk11;				// ...solange ich damit nichts zu tun habe...
	VAR	STRING	Smalltalk12;				// ...man darf auch nicht alles glauben, was man hцrt...
	VAR	STRING	Smalltalk13;				// ...in seiner Haut will ich trotzdem nicht stecken...
	VAR	STRING	Smalltalk14;				// ...immer wieder die selbe Leier...
	VAR	STRING	Smalltalk15;				// ...manche lernen eben garnichts dazu...
	VAR	STRING	Smalltalk16;				// ...frьher wдre das ganz anders gelaufen...
	VAR	STRING	Smalltalk17;				// ...gequatscht wird viel...
	VAR	STRING	Smalltalk18;				// ...ich hцr nicht mehr auf das Gefasel...
	VAR	STRING	Smalltalk19;				// ...verlaЯ Dich auf jemanden und Du bist verlassen, das ist eben so...
	VAR	STRING	Smalltalk20;				// ...ich glaube kaum, daЯ sich daran was дndern wird...
	VAR	STRING	Smalltalk21;				// ...wahrscheinlich hast Du recht...
	VAR	STRING	Smalltalk22;				// ...erstmal abwarten. Es wird nichts so heiЯ gegessen, wie es gekocht wird...
	VAR	STRING	Smalltalk23;				// ...ich dachte, das wдre schon lange geklдrt, aber das ist wohl nicht so...
	VAR	STRING	Smalltalk24;				// ...laЯ uns lieber ьber was anderes reden...
	VAR	STRING	HermitMutterWings01;			// Hermit muttering to himself
	VAR	STRING	HermitMutterWings02;			// Hermit muttering to himself
	VAR	STRING	HermitMutterWings03;			// Hermit muttering to himself
	VAR	STRING	HermitMutterHerbs01;			// Hermit muttering to himself
	VAR	STRING	HermitMutterHerbs02;			// Hermit muttering to himself
	VAR	STRING	HermitMutterHerbs03;			// Hermit muttering to himself
	VAR	STRING	HermitMutterHerbs04;			// Hermit muttering to himself
	VAR	STRING	HermitMutterHerbs05;			// Hermit muttering to himself
	VAR	STRING	HermitMutterShipwreck01;			// Hermit muttering to himself
	VAR	STRING	HermitMutterShipwreck02;			// Hermit muttering to himself
	VAR	STRING	HermitMutterShipwreck03;			// Hermit muttering to himself
	VAR	STRING	HermitMutterShipwreck04;			// Hermit muttering to himself
	VAR	STRING	HermitMutterShipwreck05;			// Hermit muttering to himself
	VAR	STRING	HermitMutterFoliant01;			// Hermit muttering to himself
	VAR	STRING	HermitMutterFoliant02;			// Hermit muttering to himself
	VAR	STRING	HermitMutterFoliant03;			// Hermit muttering to himself
	VAR	STRING	HermitMutterFoliant04;			// Hermit muttering to himself
	VAR	STRING	HermitMutterFoliant05;			// Hermit muttering to himself
	VAR	STRING	HermitMutterFoliant06;			// Hermit muttering to himself
	VAR	STRING	HermitMutterFoliant07;			// Hermit muttering to himself
	VAR	STRING	HermitMutterFoliant08;			// Hermit muttering to himself
	VAR	STRING	RiggerInspectRock01;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerInspectRock02;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerInspectRock03;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerInspectRock04;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerInspectRock05;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerInspectRock06;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerInspectRock07;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerInspectRock08;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerInspectRock09;			// Rigger inspecting the ascent route
	VAR	STRING	RiggerCombatLowHp01;			// Rigger low HP combat shout
	VAR	STRING	RiggerCombatLowHp02;			// Rigger low HP combat shout
	VAR	STRING	RiggerCombatLowHp03;			// Rigger low HP combat shout
	VAR	STRING	RiggerCombatLowHp04;			// Rigger low HP combat shout
	VAR	STRING	RiggerCombatLowHp05;			// Rigger low HP combat shout
	VAR	STRING	Om;							// Оммм... (Meditation)

// SC Dialog
	var string	SC_HeyTurnAround;			//SC: Hey du! (Nsc ansprechen, steht mit Rьcken zu dir)                                   
	var string	SC_HeyWaitASecond;			//SC: Warte mal! (Nsc im vorgeigehen anhalten)                                            
	var string DoesntWork;				
	var string PickBroke;				
	var string NeedKey;					
	var string NoMorePicks;				
	var string InvFull;

	var string Kurwa;					

	var string HeroCampObserve;
	var string HeroCampBenchWait;
	var string HeroStartsRaining;
	var string HeroBarnPlanksFound;
	var string HeroObserveRopeBridge;
	var string HeroCapeGrottoPlanksFoundKnown;
	var string HeroCapeGrottoPlanksFoundUnknown;
	var string HeroChainBetterGoDown;
	var string HeroShipDescentCaveSlope;

	var string FinalSmalltalkFear01;
	var string FinalSmalltalkFear02;
	var string FinalSmalltalkFear03;
	var string FinalSmalltalkFear04;
	var string FinalSmalltalkFear05;
	var string FinalSmalltalkFear06;
	var string FinalSmalltalkGreed01;
	var string FinalSmalltalkGreed02;
	var string FinalSmalltalkGreed03;
	var string FinalSmalltalkGreed04;
	var string FinalSmalltalkGreed05;
	var string FinalSmalltalkGreed06;
};


instance SVM_0 (C_SVM)				// wird nur intern gebraucht...
{

};


// ********************************
// 		Die SVM-Instanzen		(ToDo: News noch ьberarbeiten wie in Prototypen)
// ********************************

// Die einzelnen Instanzen der SVMs
// Diese mьssen	immer "SVM_x" heissen, wobei x die VoiceNummer ist.

instance SVM_1 (C_SVM)	//Malocher (Volk, Schьrfer)	Nцrgler, Alkoholiker, schimpft ьber	alles - zieht Kraft aus seinem Hass

{
};


//SVM_2	// Misstrauisch (Volk, Bauern, Novizen, MILTEN) Misstrauisch. Defensiv. Angst in was reingezogen zu werden. Klug. Nov: Glauben durch Einschьchterung

instance SVM_2 (C_SVM)				// Misstrauisch
{
};




instance SVM_3 (C_SVM)				 // Depressiv (Resigniert. Menschliches Gemьse. "Ich schau nochґn bisschen an die Decke.." , "Wir sind eh alle verloren..." Nov:Glauben an Drogen
{
};


instance SVM_4 (C_SVM)				// Alter Sack,  (Torrez, KDF-Magier, alte Buddler....), alter Hase. Kann Grьnschnдbeln noch was zeigen
{
	StopMagic					=	"SVM_4_StopMagic"					;//Перестань колдовать!
	ISaidStopMagic				=	"SVM_4_ISaidStopMagic"				;//Послушайся моего совета и перестань колдовать!
	WeaponDown					=	"SVM_4_WeaponDown"					;//Если не хочешь неприятностей, убери оружие!
	ISaidWeaponDown				=	"SVM_4_ISaidWeaponDown"				;//Убери оружие - немедленно!
	WatchYourAim				=	"SVM_4_WatchYourAim"				;//Не направляй его на меня!
	WatchYourAimAngry			=	"SVM_4_WatchYourAimAngry"			;//Если не прекратишь, я отниму у тебя эту игрушку!
	WhatAreYouDoing				=	"SVM_4_WhatAreYouDoing"				;//Эй, там! Смотри что делаешь!
	LetsForgetOurLittleFight	=	"SVM_4_LetsForgetOurLittleFight"	;//Забудем об этом!
	Strange						=	"SVM_4_Strange"						;//Выходи! Покажи себя!
	DieMonster					=	"SVM_4_DieMonster"					;//Не важно, скольких ты убьешь, - их будет все больше и больше!
	DieMortalEnemy				=	"SVM_4_DieMortalEnemy"				;//Да, тебе не суждено стать старше!
	NowWait						=	"SVM_4_NowWait"						;//Я научу тебя не связываться со мной...
	YouStillNotHaveEnough		=	"SVM_4_YouStillNotHaveEnough"		;//Тебе мало?
	YouAskedForIt				=	"SVM_4_YouAskedForIt"				;//Сам напросился!
	NowWaitIntruder				= 	"SVM_4_NowWaitIntruder"				;//Забираться сюда было очень глупо!
	IWillTeachYouRespectForForeignProperty	=	"SVM_4_IWillTeachYouRespectForForeignProperty"	;//Ты не можешь безнаказанно шляться здесь!
	DirtyThief					=	"SVM_4_DirtyThief"					;//Ты посмел обокрасть меня?!
	YouAttackedMyCharge			=	"SVM_4_YouAttackedMyCharge"			;//Нарываться на неприятности с нами - это не пойдет тебе на пользу.
	YouKilledOneOfUs			=	"SVM_4_YouKilledOneOfUs"			;//Ты убил одного из наших! Глаз за глаз!
	Dead						=	"SVM_4_Dead"						;//Аааргл!
	Aargh_1						=	"SVM_4_Aargh_1"						;//Ааргх!
	Aargh_2						=	"SVM_4_Aargh_2"						;//Ааргх!
	Aargh_3						=	"SVM_4_Aargh_3"						;//Ааргх!
	Berzerk						=	"SVM_4_Berzerk"						;//УУАААРРГГГХХХ!!!
	YoullBeSorryForThis			=	"SVM_4_YoullBeSorryForThis"			;//Ты об этом пожалеешь!
	YesYes						=	"SVM_4_YesYes"						;//Не волнуйся, ты победил!
	ShitWhatAMonster			=	"SVM_4_ShitWhatAMonster"			;//Сматываемся отсюда, быстро!
	Help						=	"SVM_4_Help"						;//Я слишком стар для всего этого!
	WeWillMeetAgain				=	"SVM_4_WeWillMeetAgain"				;//Я запомню это!
	NeverTryThatAgain			=	"SVM_4_NeverTryThatAgain"			;//Больше этого не делай!
	ITakeYourWeapon				=	"SVM_4_ITakeYourWeapon"				;//Пожалуй, я заберу это оружие!
	ITookYourOre				=	"SVM_4_ITookYourOre"				;//Не волнуйся: когда с тобой будет покончено, я позабочусь о твоей руде!
	ShitNoOre					=	"SVM_4_ShitNoOre"					;//Нет даже дрянного куска руды...
	HandsOff					=	"SVM_4_HandsOff"					;//Убери руки!
	GetOutOfHere				=	"SVM_4_GetOutOfHere"				;//Исчезни!
	YouViolatedForbiddenTerritory=	"SVM_4_YouViolatedForbiddenTerritory";//Тебе здесь нечего делать!
	YouWannaFoolMe				=	"SVM_4_YouWannaFoolMe"				;//У меня нет настроения шутить с тобой!
	WhatsThisSupposedToBe		=	"SVM_4_WhatsThisSupposedToBe"		;//Эй, ты! Что ты здесь шляешься?
	WhyAreYouInHere				=	"SVM_4_WhyYouAreInHere"				;//Убирайся или я позову стражу!
	WhatDidYouInThere			=	"SVM_4_WhatDidYouInThere"			;//Что ты там делаешь?
	WiseMove					=	"SVM_4_WiseMove"					;//Тебе еще повезло.
	Alarm						=	"SVM_4_Alarm"						;//Стража! Сюда!
	IntruderAlert				= 	"SVM_4_IntruderAlert"				;//ЧУЖОЙ!!!
	BehindYou					=	"SVM_4_BehindYou"					;//Сзади!
	TheresAFight				=	"SVM_4_TheresAFight"				;//Снова драка.
	HeyHeyHey					=	"SVM_4_HeyHeyHey"					;//Сильнее!
	CheerFight					=	"SVM_4_CheerFight"					;//И это все, на что ты способен?!
	CheerFriend					=	"SVM_4_CheerFriend"					;//Врежь ему!
	Ooh							=	"SVM_4_Ooh"							;//Бей в ответ!
	YeahWellDone				=	"SVM_4_YeahWellDone"				;//Хорошо!
	RunCoward					=	"SVM_4_RunCoward"					;//Этот трус убегает!
	HeDefeatedHim				=	"SVM_4_HeDefeatedHim"				;//Во времена моей молодости люди были покрепче!
	HeDeservedIt				=	"SVM_4_HeDeservedIt"				;//Это твоя вина!
	HeKilledHim					=	"SVM_4_HeKilledHim"					;//Ты убил его! Это была большая ошибка!
	ItWasAGoodFight				=	"SVM_4_ItWasAGoodFight"				;//В давние времена сражения были не чета теперешним.
	FriendlyGreetings			=	"SVM_4_FriendlyGreetings"			;//Приветствую.
	ThereHeIs					= 	"SVM_4_ThereHeIs"					;//Он там!
	NoLearnNoPoints				= 	"SVM_4_NoLearnNoPoints"				;//Я ничему не могу научить тебя. Тебе нехватает опыта. 
	NoLearnOverMax				= 	"SVM_4_NoLearnOverMax"				;//Ты на пределе своих возможностей. Тебе нужно научиться чему-нибудь еще.
	NoLearnYouAlreadyKnow		=	"SVM_4_NoLearnYouAlreadyKnow"		;//Прежде чем стать мастером, ты должен набраться опыта! 
	NoLearnYoureBetter			=	"SVM_4_NoLearnYoureBetter"			;//Уже лучше!
	HeyYou						=	"SVM_4_HeyYou"						;//Эй, ты!
	NotNow						=	"SVM_4_NotNow"						;//Не сейчас!
	WhatDoYouWant				=	"SVM_4_WhatDoYouWant"				;//Что ты хочешь?
	ISaidWhatDoYouWant			=	"SVM_4_ISaidWhatDoYouWant"			;//Тебе что-нибудь нужно?
	MakeWay						=	"SVM_4_MakeWay"						;//Дай мне пройти!
	OutOfMyWay					=	"SVM_4_OutOfMyWay"					;//С дороги!
	YouDeafOrWhat				=	"SVM_4_YouDeafOrWhat"				;//С дороги, или ты пожалеешь!
	LookingForTroubleAgain		=	"SVM_4_LookingForTroubleAgain"		;//Снова ищешь неприятностей?
	LookAway					=	"SVM_4_LookAway"					;//Ничего не видел, ничего не слышал и никому ничего не скажу...
	OkayKeepIt					=	"SVM_4_OkayKeepIt"					;//Возьми себе!
	WhatsThat					=	"SVM_4_WhatsThat"					;//Что это было?
	ThatsMyWeapon				=	"SVM_4_ThatsMyWeapon"				;//Будь хорошим мальчиком и верни мое оружие!
	GiveItToMe					=	"SVM_4_GiveItToMe"					;//Ну, дай сюда!
	YouCanKeeptheCrap			=	"SVM_4_YouCanKeeptheCrap"			;//Нет-нет! Я рад избавиться от этого!
	TheyKilledMyFriend			=	"SVM_4_TheyKilledMyFriend"			;//Если я узнаю, кто убил одного из наших...
	YouDisturbedMySlumber		=	"SVM_4_YouDisturbedMySlumber"		;//Ты потревожил мой сон!
	SuckerGotSome				=	"SVM_4_SuckerGotSome"				;//Не везет, а? Но тебе нужна была хорошая трепка!
	SuckerDefeatedEBr			=	"SVM_4_SuckerDefeatedEBr"			;//Ты победил Барона! 
	YouDefeatedMyComrade		=	"SVM_4_YouDefeatedMyComrade"		;//Ты ударил одного из моих друзей! Рискуешь, парень!
	YouStoleFromMe				=	"SVM_4_YouStoleFromMe"				;//Убери руки от моих вещей, понял?
	YouStoleFromUs				=	"SVM_4_YouStoleFromUs"				;//У тебя есть что-то, что принадлежит нам. Верни наши вещи!
	YouStoleFromEBr				=	"SVM_4_YouStoleFromEBr"				;//Парень! Ты обокрал Баронов! Они будут в ярости!
	YouStoleFromGur				=	"SVM_4_YouStoleFromGur"				;//Ты обокрал Гуру! Ну уж по крайней мере тебе не стоило попадаться!
	StoleFromMage				=	"SVM_4_StoleFromMage"				;//Маги не очень любят, когда кто-то роется в их вещах!
	YouKilledMyFriend			=	"SVM_4_YouKilledMyFriend"			;//На твоей совести жизнь одного из наших людей. Еще одна ошибка, и ты будешь следующим!
	YouKilledEBr				=	"SVM_4_YouKilledEBr"				;//Ты убил Барона! Парень, ты окончательно спятил?!
	GetThingsRight				=	"SVM_4_GetThingsRight"				;//Тебе будет нелегко оправдаться!
	YouDefeatedMeWell			=	"SVM_4_YouDefeatedMeWell"			;//Ты задал мне хорошую трепку, парень. Это был неплохой бой, но теперь он окончен!
	Smalltalk01					=	"SVM_4_Smalltalk01"					;// ...если ты думаешь...
	Smalltalk02					=	"SVM_4_Smalltalk02"					;// ...может быть...
	Smalltalk03					=	"SVM_4_Smalltalk03"					;// ...это было не слишком умно...
	Smalltalk04					=	"SVM_4_Smalltalk04"					;// ...я не хочу в это ввязываться...
	Smalltalk05					=	"SVM_4_Smalltalk05"					;// ...это точно не моя проблема...
	Smalltalk06					=	"SVM_4_Smalltalk06"					;// ...похоже, назревает проблема...
	Smalltalk07					=	"SVM_4_Smalltalk07"					;// ...держи это при себе, людям необязательно знать об этом.
	Smalltalk08					=	"SVM_4_Smalltalk08"					;// ...больше этого не случится...
	Smalltalk09					=	"SVM_4_Smalltalk09"					;// ...что-то не то в этой истории...
	Smalltalk10					=	"SVM_4_Smalltalk10"					;// ...ты должен следить за тем, что говоришь людям...
	Smalltalk11					=	"SVM_4_Smalltalk11"					;// ...пока меня не впутали...
	Smalltalk12					=	"SVM_4_Smalltalk12"					;// ...ты не должен верить всему...
	Smalltalk13					=	"SVM_4_Smalltalk13"					;// ...не хотел бы я оказаться на его месте...
	Smalltalk14					=	"SVM_4_Smalltalk14"					;// ...каждый раз одна и та же история...
	Smalltalk15					=	"SVM_4_Smalltalk15"					;// ...некоторых людей ничего не учит...
	Smalltalk16					=	"SVM_4_Smalltalk16"					;// ...были времена, когда все было совсем по-другому...
	Smalltalk17					=	"SVM_4_Smalltalk17"					;// ...люди всегда болтают...
	Smalltalk18					=	"SVM_4_Smalltalk18"					;// ...я больше не слушаю всякую трепотню...
	Smalltalk19					=	"SVM_4_Smalltalk19"					;// ...веришь кому-то - и в результате попадаешь в неприятности, так всегда и бывает...
	Smalltalk20					=	"SVM_4_Smalltalk20"					;// ...я сомневаюсь, что это когда-нибудь изменится...
	Smalltalk21					=	"SVM_4_Smalltalk21"					;// ...скорее всего, ты прав...
	Smalltalk22					=	"SVM_4_Smalltalk22"					;// ...держись. Лучше ни на что не натыкаться...
	Smalltalk23					=	"SVM_4_Smalltalk23"					;// ...я думал, это выяснили еще очень давно...
	Smalltalk24					=	"SVM_4_Smalltalk24"					;// ...давай поговорим о чем-нибудь еще...
	Om							= 	"SVM_4_Om"							;//Оммм...
};


instance SVM_5 (C_SVM)				//Lebenskьnstler, offen, Frцhlich. humorvoller Verarscher. Auch: Fauler Verpisser. SelbstbewuЯt, wortgewandt, charismatisch. (Lester)
{
	StopMagic					=	"SVM_5_StopMagic"					;//Перестань колдовать!
	ISaidStopMagic				=	"SVM_5_ISaidStopMagic"				;//Кажется, я сказал: 'Перестань колдовать!'
	WeaponDown					=	"SVM_5_WeaponDown"					;//Что ты собираешься делать с оружем, парень?
	ISaidWeaponDown				=	"SVM_5_ISaidWeaponDown"				;//Давай, убирай его!
	WatchYourAim				=	"SVM_5_WatchYourAim"				;//Ты целишься в меня, клоун!
	WatchYourAimAngry			=	"SVM_5_WatchYourAimAngry"			;//Если не прекратишь, я тоже потренируюсь на тебе!
	WhatAreYouDoing				=	"SVM_5_WhatAreYouDoing"				;//Эй, ты слепой или как?
	LetsForgetOurLittleFight	=	"SVM_5_LetsForgetOurLittleFight"	;//Забудем об этом, ладно?
	Strange						=	"SVM_5_Strange"						;//Но он был здесь секунду назад!? Странно! 
	DieMonster					=	"SVM_5_DieMonster"					;//Твоя очередь, ублюдок!
	DieMortalEnemy				=	"SVM_5_DieMortalEnemy"				;//Пришло время расплаты!
	NowWait						=	"SVM_5_NowWait"						;//Ты напрашиваешься на хорошую взбучку!
	YouStillNotHaveEnough		=	"SVM_5_YouStillNotHaveEnough"		;//Тебе все еще мало?
	YouAskedForIt				=	"SVM_5_YouAskedForIt"				;//Ну, ты сам напросился!
	NowWaitIntruder				= 	"SVM_5_NowWaitIntruder"				;//Тебя должны вынести отсюда!
	IWillTeachYouRespectForForeignProperty	=	"SVM_5_IWillTeachYouRespectForForeignProperty"	;//Я предупредил тебя. Дотронешься до моих вещей, и будет худо!
	DirtyThief					=	"SVM_5_DirtyThief"					;//Вор! Я научу тебя хорошим манерам!
	YouAttackedMyCharge			=	"SVM_5_YouAttackedMyCharge"			;//Все, кто обижал моих друзей, потом сильно раскаивались в этом!
	YouKilledOneOfUs			=	"SVM_5_YouKilledOneOfUs"			;//Ты убил одного из моих людей. Теперь я убью ТЕБЯ!
	Dead						=	"SVM_5_Dead"					;//Аааргл!
	Aargh_1						=	"SVM_5_Aargh_1"						;//Ааарг!
	Aargh_2						=	"SVM_5_Aargh_2"						;//Ааарг!
	Aargh_3						=	"SVM_5_Aargh_3"						;//Ааарг!
	Berzerk						=	"SVM_5_Berzerk"						;//УУАААРРГГГХХХ!!!
	YoullBeSorryForThis			=	"SVM_5_YoullBeSorryForThis"			;//Ты об этом пожалеешь!
	YesYes						=	"SVM_5_YesYes"						;//Спокойно! Ты победил.
	ShitWhatAMonster			=	"SVM_5_ShitWhatAMonster"			;//Этот мне не по зубам!
	Help						=	"SVM_5_Help"						;//Черт!
	WeWillMeetAgain				=	"SVM_5_WeWillMeetAgain"				;//Поговорим в следующий раз!
	NeverTryThatAgain			=	"SVM_5_NeverTryThatAgain"			;//Больше не делай этого!
	ITakeYourWeapon				=	"SVM_5_ITakeYourWeapon"				;//Мне нравится это оружие!
	ITookYourOre				=	"SVM_5_ITookYourOre"				;//Я постараюсь с пользой потратить твою руду!
	ShitNoOre					=	"SVM_5_ShitNoOre"					;//Неудачно. Руды нет!
	HandsOff					=	"SVM_5_HandsOff"					;//Убери руки!
	GetOutOfHere				=	"SVM_5_GetOutOfHere"				;//Убирайся отсюда!
	YouViolatedForbiddenTerritory=	"SVM_5_YouViolatedForbiddenTerritory";//Эй! Откуда ты?
	YouWannaFoolMe				=	"SVM_5_YouWannaFoolMe"				;//Хорошая шутка!
	WhatsThisSupposedToBe		=	"SVM_5_WhatsThisSupposedToBe"		;//Что ты здесь шляешься?
	WhyAreYouInHere				=	"SVM_5_WhyYouAreInHere"				;//Убирайся отсюда, или я позову стражу!
	WhatDidYouInThere			=	"SVM_5_WhatDidYouInThere"			;//Тебе здесь нечего делать!
	WiseMove					=	"SVM_5_WiseMove"					;//Ты быстро учишься!
	IntruderAlert				= 	"SVM_5_IntruderAlert"				;//ТРЕВОГА!!!
	BehindYou					=	"SVM_5_BehindYou"					;//Эй, смотри!
	TheresAFight				=	"SVM_5_TheresAFight"				;//Драка!
	HeyHeyHey					=	"SVM_5_HeyHeyHey"					;//Как тебе это?!
	CheerFight					=	"SVM_5_CheerFight"					;//Хорошо!
	CheerFriend					=	"SVM_5_CheerFriend"					;//Врежь ему еще разок!
	Ooh							=	"SVM_5_Ooh"							;//Осторожней!
	YeahWellDone				=	"SVM_5_YeahWellDone"				;//Как раз вовремя!
	RunCoward					=	"SVM_5_RunCoward"					;//Парень удирает!
	HeDefeatedHim				=	"SVM_5_HeDefeatedHim"				;//Я бы сказал, чистая победа!
	HeDeservedIt				=	"SVM_5_HeDeservedIt"				;//Он это заслужил!
	HeKilledHim					=	"SVM_5_HeKilledHim"					;//Ты убиваешь людей. Теперь у тебя большие неприятности!
	ItWasAGoodFight				=	"SVM_5_ItWasAGoodFight"				;//Что за бой!
	FriendlyGreetings			=	"SVM_5_FriendlyGreetings"			;//Привет, друг!
	ThereHeIs					= 	"SVM_5_ThereHeIs"					;//Сюда.
	NoLearnNoPoints				= 	"SVM_5_NoLearnNoPoints"				;//Я не могу учить тебя, ты слишком неопытен.
	NoLearnOverMax				= 	"SVM_5_NoLearnOverMax"				;//Ты на пределе своих возможностей. Тебе нужно научиться чему-нибудь еще.
	NoLearnYouAlreadyKnow		=	"SVM_5_NoLearnYouAlreadyKnow"		;//Тебе нужно набраться опыта, прежде чем ты сможешь стать мастером.
	NoLearnYoureBetter			=	"SVM_5_NoLearnYoureBetter"			;//Уже лучше!
	HeyYou						=	"SVM_5_HeyYou"						;//Эй, ты!
	NotNow						=	"SVM_5_NotNow"						;//Не сейчас.
	WhatDoYouWant				=	"SVM_5_WhatDoYouWant"				;//Тебе помочь?
	ISaidWhatDoYouWant			=	"SVM_5_ISaidWhatDoYouWant"			;//Что ты хочешь?
	MakeWay						=	"SVM_5_MakeWay"						;//Дай мне пройти!
	OutOfMyWay					=	"SVM_5_OutOfMyWay"					;//Ну же, мне нужно пройти!
	YouDeafOrWhat				=	"SVM_5_YouDeafOrWhat"				;//Ты глухой или ищешь неприятностей?
	LookingForTroubleAgain		=	"SVM_5_LookingForTroubleAgain"		;//Снова ищешь неприятностей?
	LookAway					=	"SVM_5_LookAway"					;//Я НИЧЕГО не видел... И вообще, что произошло?
	OkayKeepIt					=	"SVM_5_OkayKeepIt"					;//Ладно, забирай это!
	WhatsThat					=	"SVM_5_WhatsThat"					;//Что это было?
	ThatsMyWeapon				=	"SVM_5_ThatsMyWeapon"				;//Я хочу получить назад свое оружие!
	GiveItToMe					=	"SVM_5_GiveItToMe"					;//Давай сюда!
	YouCanKeeptheCrap			=	"SVM_5_YouCanKeeptheCrap"			;//Ну, не так уж плохо! У меня есть еще!
	TheyKilledMyFriend			=	"SVM_5_TheyKilledMyFriend"			;//Убили одного из наших! Если я доберусь до этого наглеца...
	YouDisturbedMySlumber		=	"SVM_5_YouDisturbedMySlumber"		;//Эй, это еще зачем? Зачем ты меня разбудил?
	SuckerGotSome				=	"SVM_5_SuckerGotSome"				;//А? Получил в морду? Это послужит тебе уроком!
	SuckerDefeatedEBr			=	"SVM_5_SuckerDefeatedEBr"			;//Ты ударил Барона. Это его впечатлило, да еще как!
	YouDefeatedMyComrade		=	"SVM_5_YouDefeatedMyComrade"		;//Ты ударил моего друга - какого черта?!
	YouStoleFromMe				=	"SVM_5_YouStoleFromMe"				;//Как ты посмел появиться здесь, грязный воришка?
	YouStoleFromUs				=	"SVM_5_YouStoleFromUs"				;//У тебя есть что-то, что принадлежит нам. Лучше бы тебе вернуть это назад!
	YouKilledMyFriend			=	"SVM_5_YouKilledMyFriend"			;//Жизнь одного из наших людей на твоей совести. Еще одна ошибка, и настанет твоя очередь!
	YouKilledEBr				=	"SVM_5_YouKilledEBr"				;//Ты убил Барона! Парень, ты окончательно спятил?!
	GetThingsRight				=	"SVM_5_GetThingsRight"				;//Тебе будет нелегко оправдаться!
	YouDefeatedMeWell			=	"SVM_5_YouDefeatedMeWell"			;//Ты задал мне хорошу трепку, парень. Это был хороший бой, но сейчас он окончен!
	Smalltalk01					=	"SVM_5_Smalltalk01"					;// ...если ты думаешь...
	Smalltalk02					=	"SVM_5_Smalltalk02"					;// ...может быть...
	Smalltalk03					=	"SVM_5_Smalltalk03"					;// ...это было не слишком умно...
	Smalltalk04					=	"SVM_5_Smalltalk04"					;// ...я не хочу в это ввязываться...
	Smalltalk05					=	"SVM_5_Smalltalk05"					;// ...это точно не моя проблема...
	Smalltalk06					=	"SVM_5_Smalltalk06"					;// ...похоже, назревает проблема...
	Smalltalk07					=	"SVM_5_Smalltalk07"					;// ...держи это при себе, людям необязательно знать об этом.
	Smalltalk08					=	"SVM_5_Smalltalk08"					;// ...больше этого не случится...
	Smalltalk09					=	"SVM_5_Smalltalk09"					;// ...что-то не то в этой истории...
	Smalltalk10					=	"SVM_5_Smalltalk10"					;// ...ты должен следить за тем, что говоришь людям...
	Smalltalk11					=	"SVM_5_Smalltalk11"					;// ...пока меня не впутали...
	Smalltalk12					=	"SVM_5_Smalltalk12"					;// ...ты не должен верить всему...
	Smalltalk13					=	"SVM_5_Smalltalk13"					;// ...не хотел бы я оказаться на его месте...
	Smalltalk14					=	"SVM_5_Smalltalk14"					;// ...каждый раз одна и та же история...
	Smalltalk15					=	"SVM_5_Smalltalk15"					;// ...некоторых людей ничего не учит...
	Smalltalk16					=	"SVM_5_Smalltalk16"					;// ...были времена, когда все было совсем по-другому...
	Smalltalk17					=	"SVM_5_Smalltalk17"					;// ...люди всегда болтают...
	Smalltalk18					=	"SVM_5_Smalltalk18"					;// ...я больше не слушаю всякую трепотню...
	Smalltalk19					=	"SVM_5_Smalltalk19"					;// ...веришь кому-то - и в результате попадаешь в неприятности, так всегда и бывает...
	Smalltalk20					=	"SVM_5_Smalltalk20"					;// ...я сомневаюсь, что это когда-нибудь изменится...
	Smalltalk21					=	"SVM_5_Smalltalk21"					;// ...скорее всего, ты прав...
	Smalltalk22					=	"SVM_5_Smalltalk22"					;// ...держись. Лучше ни на что не натыкаться...
	Smalltalk23					=	"SVM_5_Smalltalk23"					;// ...я думал, это выяснили еще очень давно...
	Smalltalk24					=	"SVM_5_Smalltalk24"					;// ...давай поговорим о чем-нибудь еще...
	HermitMutterWings01			=	"DIA_HERMIT_WINDCATCHER_MUTTER_00_04"	;//Крылья, крылья...
	HermitMutterWings02			=	"DIA_HERMIT_WINDCATCHER_MUTTER_01_04"	;//Где крылья? Нет крыльев!
	HermitMutterWings03			=	"DIA_HERMIT_WINDCATCHER_MUTTER_02_04"	;//Крылышки бы...
	HermitMutterHerbs01			=	"DIA_HERMIT_HERBS_MUTTER_00_04"		;//Травку сорвал.
	HermitMutterHerbs02			=	"DIA_HERMIT_HERBS_MUTTER_01_04"		;//С корнем.
	HermitMutterHerbs03			=	"DIA_HERMIT_HERBS_MUTTER_02_04"		;//Должок.
	HermitMutterHerbs04			=	"DIA_HERMIT_HERBS_MUTTER_03_04"		;//Вершки да корешки.
	HermitMutterHerbs05			=	"DIA_HERMIT_HERBS_MUTTER_04_04"		;//Какая травка.
	HermitMutterShipwreck01			=	"DIA_HERMIT_SHIPWRECK_MUTTER_00_04"	;//Корабль мертвецов!
	HermitMutterShipwreck02			=	"DIA_HERMIT_SHIPWRECK_MUTTER_01_04"	;//Разбился в дребезги.
	HermitMutterShipwreck03			=	"DIA_HERMIT_SHIPWRECK_MUTTER_02_04"	;//Море-то гневается.
	HermitMutterShipwreck04			=	"DIA_HERMIT_SHIPWRECK_MUTTER_03_04"	;//Волна идет.
	HermitMutterShipwreck05			=	"DIA_HERMIT_SHIPWRECK_MUTTER_04_04"	;//Пена морская!
	HermitMutterFoliant01			=	"DIA_HERMIT_FOLIANT_MUTTER_00_04"	;//Чужие книжки.
	HermitMutterFoliant02			=	"DIA_HERMIT_FOLIANT_MUTTER_01_04"	;//Чужие мысли.
	HermitMutterFoliant03			=	"DIA_HERMIT_FOLIANT_MUTTER_02_04"	;//В цепи!
	HermitMutterFoliant04			=	"DIA_HERMIT_FOLIANT_MUTTER_03_04"	;//Достали из моря!
	HermitMutterFoliant05			=	"DIA_HERMIT_FOLIANT_MUTTER_04_04"	;//Маги и книги.
	HermitMutterFoliant06			=	"DIA_HERMIT_FOLIANT_MUTTER_05_04"	;//Книжки что говорят?
	HermitMutterFoliant07			=	"DIA_HERMIT_FOLIANT_MUTTER_06_04"	;//Ко-ко-ко.
	HermitMutterFoliant08			=	"DIA_HERMIT_FOLIANT_MUTTER_07_04"	;//Причем тут я?
	RiggerInspectRock01			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_00_05";//Высоковато.
	RiggerInspectRock02			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_01_05";//Неплохая зацепка.
	RiggerInspectRock03			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_02_05";//Если бы не дождь...
	RiggerInspectRock04			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_03_05";//Тут мокро.
	RiggerInspectRock05			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_04_05";//у-у-у...
	RiggerInspectRock06			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_05_05";//Скользко.
	RiggerInspectRock07			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_06_05";//А здесь?
	RiggerInspectRock08			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_07_05";//Может, тут...
	RiggerInspectRock09			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_08_05";//Надо прикинуть.
	RiggerCombatLowHp01			=	"DIA_RIGGER_COMBAT_LOW_HP_00_05";//Черт!
	RiggerCombatLowHp02			=	"DIA_RIGGER_COMBAT_LOW_HP_01_05";//Помоги!
	RiggerCombatLowHp03			=	"DIA_RIGGER_COMBAT_LOW_HP_02_05";//Прикрой!
	RiggerCombatLowHp04			=	"DIA_RIGGER_COMBAT_LOW_HP_03_05";//Паскуда!
	RiggerCombatLowHp05			=	"DIA_RIGGER_COMBAT_LOW_HP_04_05";//Твою мать!
	Om							= 	"SVM_5_Om"							;//Оммм...
	FinalSmalltalkFear01 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_00_05"; //Я не уверен...
	FinalSmalltalkFear02 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_02_05"; //Может, не стоит?
	FinalSmalltalkFear03 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_04_05"; //А если не выйдет?
	FinalSmalltalkFear04 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_06_05"; //Я бы не стал...
	FinalSmalltalkFear05 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_08_05"; //Мурашки от этой штуки.
	FinalSmalltalkFear06 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_10_05"; //Чертова магия.
	FinalSmalltalkGreed01 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_00_05"; //Мы не так договаривались!
	FinalSmalltalkGreed02 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_02_05"; //Ты обещал награду.
	FinalSmalltalkGreed03 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_04_05"; //Это совсем другое!
	FinalSmalltalkGreed04 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_06_05"; //И что тогда?
	FinalSmalltalkGreed05 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_08_05"; //Я не согласен.
	FinalSmalltalkGreed06 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_10_05"; //Мы еще посмотрим.
};

//////////////////////////////////////////
instance SVM_6 (C_SVM)				//Raufbold	(Will saufen und raufen	(Matrose) Alkoholiker. Grцlt viel)
{
};

//////////////////////////////////////////
instance SVM_7 (C_SVM)				//Freak, Aggressiv. Spielt mit seiner Macht. Sadist. Org: Abschaum, den im AL keiner wollte. Nov (selten): Durchgeknallter Abschaum.
{
	Smalltalk01					=	"SVM_7_Smalltalk01"					;// ...если ты думаешь...
	Smalltalk02					=	"SVM_7_Smalltalk02"					;// ...может быть...
	Smalltalk03					=	"SVM_7_Smalltalk03"					;// ...это было не слишком умно...
	Smalltalk04					=	"SVM_7_Smalltalk04"					;// ...я не хочу в это ввязываться...
	Smalltalk05					=	"SVM_7_Smalltalk05"					;// ...это точно не моя проблема...
	Smalltalk06					=	"SVM_7_Smalltalk06"					;// ...похоже, назревает проблема...
	Smalltalk07					=	"SVM_7_Smalltalk07"					;// ...держи это при себе, людям необязательно знать об этом.
	Smalltalk08					=	"SVM_7_Smalltalk08"					;// ...больше этого не случится...
	Smalltalk09					=	"SVM_7_Smalltalk09"					;// ...что-то не то в этой истории...
	Smalltalk10					=	"SVM_7_Smalltalk10"					;// ...ты должен следить за тем, что говоришь людям...
	Smalltalk11					=	"SVM_7_Smalltalk11"					;// ...пока меня не впутали...
	Smalltalk12					=	"SVM_7_Smalltalk12"					;// ...ты не должен верить всему...
	Smalltalk13					=	"SVM_7_Smalltalk13"					;// ...не хотел бы я оказаться на его месте...
	Smalltalk14					=	"SVM_7_Smalltalk14"					;// ...каждый раз одна и та же история...
	Smalltalk15					=	"SVM_7_Smalltalk15"					;// ...некоторых людей ничего не учит...
	Smalltalk16					=	"SVM_7_Smalltalk16"					;// ...были времена, когда все было совсем по-другому...
	Smalltalk17					=	"SVM_7_Smalltalk17"					;// ...люди всегда болтают...
	Smalltalk18					=	"SVM_7_Smalltalk18"					;// ...я больше не слушаю всякую трепотню...
	Smalltalk19					=	"SVM_7_Smalltalk19"					;// ...веришь кому-то - и в результате попадаешь в неприятности, так всегда и бывает...
	Smalltalk20					=	"SVM_7_Smalltalk20"					;// ...я сомневаюсь, что это когда-нибудь изменится...
	Smalltalk21					=	"SVM_7_Smalltalk21"					;// ...скорее всего, ты прав...
	Smalltalk22					=	"SVM_7_Smalltalk22"					;// ...держись. Лучше ни на что не натыкаться...
	Smalltalk23					=	"SVM_7_Smalltalk23"					;// ...я думал, это выяснили еще очень давно...
	Smalltalk24					=	"SVM_7_Smalltalk24"					;// ...давай поговорим о чем-нибудь еще...
};

//////////////////////////////////////////
instance SVM_8 (C_SVM)				// Elite-Garde. Ultra-cool. Pflichtbewusst, ernst, nьchtern! Klare Stimme
{
};


instance SVM_9 (C_SVM)				// brummig		   gemьtlicher Hьne, Besonnen, Brummiger Bдr, Einfacher	Mensch
{
};



instance SVM_10	(C_SVM)				// Schlau, verschlagen,	heimlich, Zwielichtig, zynisch,	intrigant Dealer (RAVEN, KALOM)
{
	StopMagic					=	"SVM_10_StopMagic"						;//Перестань колдовать!
	ISaidStopMagic				=	"SVM_10_ISaidStopMagic"					;//Перестань немедленно!
	WeaponDown					=	"SVM_10_WeaponDown"						;//Убери оружие!
	ISaidWeaponDown				=	"SVM_10_ISaidWeaponDown"				;//Что ты делаешь? Нарываешься на неприятности?
	WatchYourAim				=	"SVM_10_WatchYourAim"					;//Убери эту штуковину, или я сделаю это за тебя!
	WatchYourAimAngry			=	"SVM_10_WatchYourAimAngry"				;//Если ищешь неприятностей, продолжай целиться в меня!
	WhatAreYouDoing				=	"SVM_10_WhatAreYouDoing"				;//Эй! Смотри, что делаешь! Еще один раз, и у тебя будут проблемы!
	LetsForgetOurLittleFight	=	"SVM_10_LetsForgetOurLittleFight"		;//Эй, парень! Забудем об этом, ладно?
	Strange						=	"SVM_10_Strange"						;//Выходи! Покажи себя!
	DieMonster					=	"SVM_10_DieMonster"						;//Грязные твари!
	DieMortalEnemy				=	"SVM_10_DieMortalEnemy"					;//Теперь тебе крышка!
	NowWait						=	"SVM_10_NowWait"						;//Час расплаты!
	YouStillNotHaveEnough		=	"SVM_10_YouStillNotHaveEnough"			;//Похоже, ты хочешь получить в морду!
	YouAskedForIt				=	"SVM_10_YouAskedForIt"					;//Ты сам напросился!
	NowWaitIntruder				= 	"SVM_10_NowWaitIntruder"				;//Теперь ты попался, чужак!
	IWillTeachYouRespectForForeignProperty	=	"SVM_10_IWillTeachYouRespectForForeignProperty"	;//Я предупредил тебя. Дотронешься до моих вещей, и будет худо!
	DirtyThief					=	"SVM_10_DirtyThief"						;//Вор! Я прикончу тебя!
	YouAttackedMyCharge			=	"SVM_10_YouAttackedMyCharge"			;//Никто не смеет обижать моих людей!
	YouKilledOneOfUs			=	"SVM_10_YouKilledOneOfUs"				;//Ты убил одного из моих людей. Теперь я убью ТЕБЯ!
	Dead						=	"SVM_10_Dead"							;//Аааргл!
	Aargh_1						=	"SVM_10_Aargh_1"						;//Ааарг!
	Aargh_2						=	"SVM_10_Aargh_2"						;//Ааарг!
	Aargh_3						=	"SVM_10_Aargh_3"						;//Ааарг!
	Berzerk						=	"SVM_10_Berzerk"						;//УУАААРРГГГХХХ!!!
	YoullBeSorryForThis			=	"SVM_10_YoullBeSorryForThis"			;//Ты об этом пожалеешь, ублюдок!
	YesYes						=	"SVM_10_YesYes"							;//Да, да! Без паники! Ты победил.
	ShitWhatAMonster			=	"SVM_10_ShitWhatAMonster"				;//Что за тварь! Беги, быстрее!
	Help						=	"SVM_10_Help"							;//Отступаем!
	WeWillMeetAgain				=	"SVM_10_WeWillMeetAgain"				;//Ты меня еще узнаешь!
	NeverTryThatAgain			=	"SVM_10_NeverTryThatAgain"				;//Еще один раз, и ты об этом пожалеешь!
	ITakeYourWeapon				=	"SVM_10_ITakeYourWeapon"				;//Теперь это мое оружие!
	ITookYourOre				=	"SVM_10_ITookYourOre"					;//Я возьму у тебя немного руды!
	ShitNoOre					=	"SVM_10_ShitNoOre"						;//Руды нет, вот черт!
	HandsOff					=	"SVM_10_HandsOff"						;//Ты, крыса! Убери руки!
	GetOutOfHere				=	"SVM_10_GetOutOfHere"					;//Убирайся отсюда!
	YouViolatedForbiddenTerritory=	"SVM_10_YouViolatedForbiddenTerritory"	;//Эй! Откуда ты?
	YouWannaFoolMe				=	"SVM_10_YouWannaFoolMe"					;//Ты должно быть думаешь, что я тупой!
	WhatsThisSupposedToBe		=	"SVM_10_WhatsThisSupposedToBe"			;//Эй, ты! Что ты здесь шляешься?
	WhyAreYouInHere				=	"SVM_10_WhyYouAreInHere"				;//Убирайся отсюда, или я позову стражу!
	WhatDidYouInThere			=	"SVM_10_WhatDidYouInThere"				;//Что ты там делаешь?
	WiseMove					=	"SVM_10_WiseMove"						;//Тебе повезло.
	IntruderAlert				= 	"SVM_10_IntruderAlert"					;//ТРЕВОГА!!! ЧУЖОЙ!!!
	BehindYou					=	"SVM_10_BehindYou"						;//Сзади!
	TheresAFight				=	"SVM_10_TheresAFight"					;//А, драка!
	HeyHeyHey					=	"SVM_10_HeyHeyHey"						;//Сильнее!
	CheerFight					=	"SVM_10_CheerFight"						;//Никакой пощады!
	CheerFriend					=	"SVM_10_CheerFriend"					;//Прикончи его!
	Ooh							=	"SVM_10_Ooh"							;//Не отвлекайся!
	YeahWellDone				=	"SVM_10_YeahWellDone"					;//Дай ему в морду!
	RunCoward					=	"SVM_10_RunCoward"						;//Вернись, трус!
	HeDefeatedHim				=	"SVM_10_HeDefeatedHim"					;//Небольшой порыв ветра, и он упадет сам.
	HeDeservedIt				=	"SVM_10_HeDeservedIt"					;//Это послужит ему уроком!
	HeKilledHim					=	"SVM_10_HeKilledHim"					;//Считай, ты уже покойник! Это отучит тебя убивать людей.
	ItWasAGoodFight				=	"SVM_10_ItWasAGoodFight"				;//Ты преподал ему хороший урок!
	FriendlyGreetings			=	"SVM_10_FriendlyGreetings"				;//Привет!
	ThereHeIs					= 	"SVM_10_ThereHeIs"						;//Он там.
	NoLearnNoPoints				= 	"SVM_10_NoLearnNoPoints"				;//Я не могу учить тебя, ты слишком неопытен.
	NoLearnOverMax				= 	"SVM_10_NoLearnOverMax"					;//Ты на пределе своих возможностей. Тебе нужно научиться чему-нибудь еще.
	NoLearnYouAlreadyKnow		=	"SVM_10_NoLearnYouAlreadyKnow"			;//Тебе нужно набраться опыта, прежде чем ты сможешь стать мастером.
	NoLearnYoureBetter			=	"SVM_10_NoLearnYoureBetter"				;//Уже лучше!
	HeyYou						=	"SVM_10_HeyYou"							;//Эй, ты!
	NotNow						=	"SVM_10_NotNow"							;//Не сейчас.
	WhatDoYouWant				=	"SVM_10_WhatDoYouWant"					;//Тебе помочь?
	ISaidWhatDoYouWant			=	"SVM_10_ISaidWhatDoYouWant"				;//Я могу чем-то помочь?
	MakeWay						=	"SVM_10_MakeWay"						;//Дай мне пройти!
	OutOfMyWay					=	"SVM_10_OutOfMyWay"						;//Прочь с дороги!
	YouDeafOrWhat				=	"SVM_10_YouDeafOrWhat"					;//Я что, должен вбить это в твою тупую башку? Убирайся отсюда!
	LookingForTroubleAgain		=	"SVM_10_LookingForTroubleAgain"			;//Снова ищешь неприятностей?
	LookAway					=	"SVM_10_LookAway"						;//Меня здесь не было...
	OkayKeepIt					=	"SVM_10_OkayKeepIt"						;//Забирай это себе!
	WhatsThat					=	"SVM_10_WhatsThat"						;//Что это было?
	ThatsMyWeapon				=	"SVM_10_ThatsMyWeapon"					;//Отдай мое оружие!
	GiveItToMe					=	"SVM_10_GiveItToMe"						;//Дай сюда!
	YouCanKeeptheCrap			=	"SVM_10_YouCanKeeptheCrap"				;//Возьми. Мне это все равно не нужно.
	TheyKilledMyFriend			=	"SVM_10_TheyKilledMyFriend"				;//Убили одного из наших. Теперь я действительно зол! 
	YouDisturbedMySlumber		=	"SVM_10_YouDisturbedMySlumber"			;//Зачем ты меня разбудил?
	SuckerGotSome				=	"SVM_10_SuckerGotSome"					;//А? Получил в морду? Это послужит тебе уроком!
	SuckerDefeatedEBr			=	"SVM_10_SuckerDefeatedEBr"				;//Ты ударил Барона!
	YouDefeatedMyComrade		=	"SVM_10_YouDefeatedMyComrade"			;//Ты ударил моего друга.
	YouStoleFromMe				=	"SVM_10_YouStoleFromMe"					;//Не вздумай появиться здесь еще раз, вор!
	YouStoleFromUs				=	"SVM_10_YouStoleFromUs"					;//У тебя есть что-то, что принадлежит нам. Лучше бы тебе вернуть это назад!
	YouKilledMyFriend			=	"SVM_10_YouKilledMyFriend"				;//Жизнь одного из наших людей на твоей совести. Еще одна ошибка, и настанет твоя очередь!
	GetThingsRight				=	"SVM_10_GetThingsRight"					;//Тебе будет нелегко оправдаться!
	YouDefeatedMeWell			=	"SVM_10_YouDefeatedMeWell"				;//Поздравляю! Ты победил. Это был хороший бой.
	Smalltalk01					=	"SVM_10_Smalltalk01"					;// ...если ты думаешь...
	Smalltalk02					=	"SVM_10_Smalltalk02"					;// ...может быть...
	Smalltalk03					=	"SVM_10_Smalltalk03"					;// ...это было не слишком умно...
	Smalltalk04					=	"SVM_10_Smalltalk04"					;// ...я не хочу в это ввязываться...
	Smalltalk05					=	"SVM_10_Smalltalk05"					;// ...это точно не моя проблема...
	Smalltalk06					=	"SVM_10_Smalltalk06"					;// ...похоже, назревает проблема...
	Smalltalk07					=	"SVM_10_Smalltalk07"					;// ...держи это при себе, людям необязательно знать об этом.
	Smalltalk08					=	"SVM_10_Smalltalk08"					;// ...больше этого не случится...
	Smalltalk09					=	"SVM_10_Smalltalk09"					;// ...что-то не то в этой истории...
	Smalltalk10					=	"SVM_10_Smalltalk10"					;// ...ты должен следить за тем, что говоришь людям...
	Smalltalk11					=	"SVM_10_Smalltalk11"					;// ...пока меня не впутали...
	Smalltalk12					=	"SVM_10_Smalltalk12"					;// ...ты не должен верить всему...
	Smalltalk13					=	"SVM_10_Smalltalk13"					;// ...не хотел бы я оказаться на его месте...
	Smalltalk14					=	"SVM_10_Smalltalk14"					;// ...каждый раз одна и та же история...
	Smalltalk15					=	"SVM_10_Smalltalk15"					;// ...некоторых людей ничего не учит...
	Smalltalk16					=	"SVM_10_Smalltalk16"					;// ...были времена, когда все было совсем по-другому...
	Smalltalk17					=	"SVM_10_Smalltalk17"					;// ...люди всегда болтают...
	Smalltalk18					=	"SVM_10_Smalltalk18"					;// ...я больше не слушаю всякую трепотню...
	Smalltalk19					=	"SVM_10_Smalltalk19"					;// ...веришь кому-то - и в результате попадаешь в неприятности, так всегда и бывает...
	Smalltalk20					=	"SVM_10_Smalltalk20"					;// ...я сомневаюсь, что это когда-нибудь изменится...
	Smalltalk21					=	"SVM_10_Smalltalk21"					;// ...скорее всего, ты прав...
	Smalltalk22					=	"SVM_10_Smalltalk22"					;// ...держись. Лучше ни на что не натыкаться...
	Smalltalk23					=	"SVM_10_Smalltalk23"					;// ...я думал, это выяснили еще очень давно...
	Smalltalk24					=	"SVM_10_Smalltalk24"					;// ...давай поговорим о чем-нибудь еще...
	FinalSmalltalkFear01 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_01_10"; //Спокойно.
	FinalSmalltalkFear02 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_03_10"; //Нам нужно опустить его.
	FinalSmalltalkFear03 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_05_10"; //Все идет по плану.
	FinalSmalltalkFear04 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_07_10"; //Так нужно.
	FinalSmalltalkFear05 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_09_10"; //Не преувеличивай.
	FinalSmalltalkFear06 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_11_10"; //Просто послушай меня.
	FinalSmalltalkGreed01 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_01_10"; //Успокойся!
	FinalSmalltalkGreed02 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_03_10"; //Ты свое получишь.
	FinalSmalltalkGreed03 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_05_10"; //Не перегибай палку.
	FinalSmalltalkGreed04 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_07_10"; //Сначала дело.
	FinalSmalltalkGreed05 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_09_10"; //Ты не в себе!
	FinalSmalltalkGreed06 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_11_10"; //Помолчи.
};



//////////////////////////////////////////
instance SVM_11	(C_SVM)				//Profi				Ruhig, abgezockt, Vernьnftig aberknallhart
{
};


instance SVM_12	(C_SVM)		//Bazaar-Hдndler		Nach auЯen freundlich,jovial,Innen hinterhдltig, raffgierig
{
	Smalltalk01					=	"SVM_12_Smalltalk01"					;// ...если ты думаешь...
	Smalltalk02					=	"SVM_12_Smalltalk02"					;// ...может быть...
	Smalltalk03					=	"SVM_12_Smalltalk03"					;// ...это было не слишком умно...
	Smalltalk04					=	"SVM_12_Smalltalk04"					;// ...я не хочу в это ввязываться...
	Smalltalk05					=	"SVM_12_Smalltalk05"					;// ...это точно не моя проблема...
	Smalltalk06					=	"SVM_12_Smalltalk06"					;// ...похоже, назревает проблема...
	Smalltalk07					=	"SVM_12_Smalltalk07"					;// ...держи это при себе, людям необязательно знать об этом.
	Smalltalk08					=	"SVM_12_Smalltalk08"					;// ...больше этого не случится...
	Smalltalk09					=	"SVM_12_Smalltalk09"					;// ...что-то не то в этой истории...
	Smalltalk10					=	"SVM_12_Smalltalk10"					;// ...ты должен следить за тем, что говоришь людям...
	Smalltalk11					=	"SVM_12_Smalltalk11"					;// ...пока меня не впутали...
	Smalltalk12					=	"SVM_12_Smalltalk12"					;// ...ты не должен верить всему...
	Smalltalk13					=	"SVM_12_Smalltalk13"					;// ...не хотел бы я оказаться на его месте...
	Smalltalk14					=	"SVM_12_Smalltalk14"					;// ...каждый раз одна и та же история...
	Smalltalk15					=	"SVM_12_Smalltalk15"					;// ...некоторых людей ничего не учит...
	Smalltalk16					=	"SVM_12_Smalltalk16"					;// ...были времена, когда все было совсем по-другому...
	Smalltalk17					=	"SVM_12_Smalltalk17"					;// ...люди всегда болтают...
	Smalltalk18					=	"SVM_12_Smalltalk18"					;// ...я больше не слушаю всякую трепотню...
	Smalltalk19					=	"SVM_12_Smalltalk19"					;// ...веришь кому-то - и в результате попадаешь в неприятности, так всегда и бывает...
	Smalltalk20					=	"SVM_12_Smalltalk20"					;// ...я сомневаюсь, что это когда-нибудь изменится...
	Smalltalk21					=	"SVM_12_Smalltalk21"					;// ...скорее всего, ты прав...
	Smalltalk22					=	"SVM_12_Smalltalk22"					;// ...держись. Лучше ни на что не натыкаться...
	Smalltalk23					=	"SVM_12_Smalltalk23"					;// ...я думал, это выяснили еще очень давно...
	Smalltalk24					=	"SVM_12_Smalltalk24"					;// ...давай поговорим о чем-нибудь еще...
};


instance SVM_13	(C_SVM)					// Fanatiker	Agressiv, ьbereifrig, Дhnlich wie Stimme7Freak,	aber klarer, Ruhm-und-Ehre-Typ,	Nov: Glauben an	Yґberion blind,	Mitlдufer
{
};



//////////////////////////////////////////
instance SVM_14	(C_SVM)				// Xardas(DMB),Corristo,Erzдhler	alt	arrogant, gebildet
{
};


//////////////////////////////////////////
INSTANCE SVM_15	(C_SVM)		//	PLAYER	trocken,ernst
{
	SC_HeyTurnAround		= 	"SVM_15_SC_HeyTurnAround"			;//Эй, ты!
	SC_HeyWaitASecond		= 	"SVM_15_SC_HeyWaitASecond"			;//Подождика-ка!

	SectGreetings			=	"SVM_15_SectGreetings"				;//Проснись!
	ALGreetings				=	"SVM_15_ALGreetings"				;//За Гомеза!
	MageGreetings			=	"SVM_15_MageGreetings"				;//Приветствую!
	FriendlyGreetings		=	"SVM_15_FriendlyGreetings"			;//Привет!
	Aargh_1					=	"SVM_15_Aargh_1"					;//Ааргх!
	Aargh_2					=	"SVM_15_Aargh_2"					;//Ааргх!
	Aargh_3					=	"SVM_15_Aargh_3"					;//Ааргх!
	Dead					=	"SVM_15_Dead"						;//Ааргхл!
	DoesntWork				= 	"SVM_15_DoesntWork"					;//Не работает.
	PickBroke				= 	"SVM_15_PickBroke"					;// Хм, он сломан.
	NeedKey					= 	"SVM_15_NeedKey"					;// Для этого мне нужен ключ...
	NoMorePicks				= 	"SVM_15_NoMorePicks"				;// Костяных ключей больше нет...
	InvFull					= 	"SVM_15_InvFull"					;// Я не могу нести еще больше.

	Kurwa					=	"DIA_HERO_ROPE_BRIDGE_EARTHQUAKE_00_15"	;//Черт!

	HeroCampObserve = "DIA_HERO_CAMP_OBSERVE_00_15"; //Можно остановиться под тем навесом.
	HeroCampBenchWait = "DIA_HERO_CAMP_BENCH_WAIT_00_15"; //Неплохое место для лагеря. Может, посидеть, подождать тут остальных?
	HeroStartsRaining = "DIA_HERO_STARTS_RAINING_00_15"; // Погода портится. Надеюсь, остальные уже добрались до лагеря.
	HeroBarnPlanksFound = "DIA_HERO_BARN_PLANKS_FOUND_00_15"; //Бочки и ящики. На доски сгодится.
	HeroObserveRopeBridge = "DIA_HERO_OBSERVE_ROPE_BRIDGE_00_15"; //Ну вот, пропустил все самое интересное.
	HeroCapeGrottoPlanksFoundKnown = "DIA_HERO_CAPE_GROTTO_PLANKS_FOUND_00_15"; //А тут и правда логово пирата! И есть доски.
	HeroCapeGrottoPlanksFoundUnknown = "DIA_HERO_CAPE_GROTTO_PLANKS_FOUND_01_15"; //Тут есть доски. Интересно, чье это логово?
	HeroChainBetterGoDown = "DIA_BARON_CHAIN_BETTER_GO_DOWN_00_15"; //Лучше посмотрю, что там снизу!
	HeroShipDescentCaveSlope = "DIA_RIGGER_SHIP_DESCENT_CAVE_SLOPE_00_15"; //Подняться тут назад будет непросто.
};

//////////////////////////////////////////
INSTANCE SVM_16	(C_SVM)				// Stimmbeschreibung	:		Babes halt!!!!!
{
};

//////////////////////////////////////////
INSTANCE SVM_17	(C_SVM)							//Ork-Stimme (alle SVMs werden auf wenige guturalen, unverstдndlichen Laute umgeleitet)
												//Die Dialoge mit dem verbannten Ork-Shamanen im Kastell und dem Ork-Sklaven in der Freien Mine laufen auch
												//ьber Stimme 17, sind aber in halbwegsverstдndlichem orkisch-deutsch
												//Das hier ьberall vergebene SVM_17_OrcSound01 wird noch durch 9 weitere Variationen ergдnzt

// FIXME: mehr Varianten!?
{
};



// ***********************
// 		Maximale SVMs
// ***********************

CONST INT SVM_MODULES =	18;




