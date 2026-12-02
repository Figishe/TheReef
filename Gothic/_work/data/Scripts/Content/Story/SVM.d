// **********************************************
// Standard	Voice Module
// **********************************************

// Diese Klasse	kann beliebig von den Skriptern	erweitert um
// "VAR	STRING xxxx" erweitert werden, diese können	dann in	den
// einzelnen SVM - Instanzen initialisiert werden.


CLASS C_SVM
{
// SC hat Waffe oder Magie gezogen oder zielt auf NSC
	VAR	STRING	StopMagic;					// NSC  sieht wie in seiner Nähe gezaubert wird -> er fordert auf, damit aufzuhören!
	VAR	STRING	ISaidStopMagic;				// NSC hat bereits mit $StopMagic gewarnt und greift nun an	(nachdem er	diesen Satz	gesagt hat;	WICHTIG: dies ist KEINE	letzte Warnung,	sonder sofort Angriff!)

	var string	WeaponDown				;	//ZS_AssessFighter: SC steht mit gezogener Waffe vor NSC -> NSC ist NEUTRAL zu SC	-> (herausfordernd,	bei	Pünten-Stimme etwas	unsicher, trotzdem kernig)
	var string	ISaidWeaponDown			;	//Kommt nachdem der SC $WeaponDown ignoriert hat!

	VAR	STRING	WatchYourAim;				// ein FRIENDLY-SC zielt mit einer Fernkampfwaffe auf den NSC .	'Paß auf! Ziel woanders	hin!' B_Orc_AssessThreat hat das auch noch
	var string	WatchYourAimAngry		;	// SC zielt mit einer Fernkampfwaffe auf den Angry-NSC. (genervte Auffordern, damit	aufzuhören)
	VAR	STRING	WhatAreYouDoing;			// NSC wird von einem FRIENDLY-SC/NSC geschlagen

// SC hat Waffe weggesteckt, NSC beendet Kampf
	VAR	STRING	LetsForgetOurLittleFight;	//Friede, kann direkt kommen ( Wenn freundliche kämpfen und der Spieler die Waffe wegsteckt) oder als Reaction über das news-Gedächtnis, sollte daher Zeitneutral sein (--> nicht wie jetzt lass uns den Streit von letztens vergessen

// NSC hat Gegner aus den Augen verloren
	VAR	STRING	Strange			;			// 1. NSC wird attackiert -> rennt mit gezogener Waffe zum Angreifer ->	kann ihn plötzlich nicht mehr entdecken	-> (muttering to himself)
											// 2. NSC sieht	einen Mord -> rennt	mit	gezogener Waffe	zum	Mörder -> kann ihn plötzlich nicht mehr	entdecken

// NSC greift an!
	var string	DieMonster				;	// NSC greift Monster an -> "Aus dir mach ich Gulasch, Drecksvieh!"
	var string	DieMOrtalEnemy;				// Der Nsc greift an, da er durch die Story permanent Hostile ist, d.h. die Lager sind in Blutfehde

	VAR	STRING	NowWait;					// NSC hat den SC früher noch NICHT besiegt -> SC greift den NSC an -> "Na warte!"
	VAR	STRING	YouStillNotHaveEnough	;	// NSC hat den SC früher besiegt ->	SC greift den NSC an -> "Hast du immer noch nicht genug?!"

	var	string	YouAskedForIt			;	// 1. SC hat eine Aufforderung ignoriert: den Raum zu verlassen, ein Item zurückzugeben, seine Waffe wegzustecken -> "Wer nicht hören will muß fühlen..."
	var string	NowWaitIntruder			;	// SC hat einen bewachten Durchgang durchbrochen...

	var	string	IWillTeachYouRespectForForeignProperty;	// 1. SC benutzt ein Besitz-Mob(Tür,Fallgitter-Drehkreuz,Kiste,...) und	wird ohne Vorwarnung attackiert
											// 2. SC trägt Waffe des NSCs -> NSC ist stärker und holt sie sich mit Gewalt wieder ->	vorher dieser Spruch

	VAR	STRING	DirtyThief;					// 1. NSC ertappt den (schwächeren)	SC mit den Fingern in den eigenen Taschen
											// 2. NSC sieht	wie	der	(schwächere) SC	etwas nimmt, daß ihm gehört	(z.B. Waffe	auf	den	Tisch)
											// 3. NSC sieht	feindlichen, schwächeren SC, der ihn vorher	mal	beklaut	hat	und	sagt ihm diesen	Spruch,	bevor er angreift "Da hab ich Dich also	wieder,	Du dreckiger Dieb"
											// 4. Nsc ist in einen Raum eingedrungen

	var string	YouAttackedMyCharge		;	// SC/NSC greift einen Schützling einer NSC-Wache an -> Wache attackiert den Angreifer danach
	var string	YouKilledOneOfUs;			// NSC erblickt feindlichen SC, der einen Freund des NSCs getötet hat -> Angriff!

// im Kampf
	VAR	STRING	Dead			;			// Tödlich verletzt
	VAR	STRING	Aargh_1			;			// Treffer kassiert im Kampf	
	VAR	STRING	Aargh_2			;			// Treffer kassiert im Kampf	
	VAR	STRING	Aargh_3			;			// Treffer kassiert im Kampf	

	var string	Berzerk			;			// Wahnsinnsschrei im Zustand der Raserei!

// SC hat NSC niedergeschlagen oder bedroht
	VAR	STRING	YoullBeSorryForThis;		// NSC wurde durch SC/aNSC besiegt und wacht aus der Ohnmacht wieder auf: 'Das wird	Dir	noch leidtun!'

	VAR	STRING	YesYes			;			// 1. NSC wurde	im Kampf besiegt ->	erwacht	wieder ist aber	schächer als sein Kontrahent
											// 2. SC zieht Waffe oder nähert sich mit Waffe und NSC ist schwächer als SC
// NSC flieht
	var string	ShitWhatAMonster		;	// NSC flieht vor zu starkem Monster -> "Scheiße, was ein Höllenvieh. Nichts wie weg!"
	VAR	STRING	Help;						// NSC flieht vor Gegner, Babe Nsc flieht vor Spieler, Orcs haben das auch
	var	STRING	WeWillMeetAgain;			// NSC flieht vor Gegner, ist aber eigentlich Stärker als er, ist aber trotzdem besiegt worden

// SC wurde von NSC besiegt und wird geplündert
	VAR	STRING	NeverTryThatAgain	;		// NSC hat Gegner besiegt -> ("Versuch das NIE wieder!!")
	var string	ITakeYourWeapon;			// NSC plündert bewußtlosen SC/aNSC. Während er sich bückt, um nach der vom Besiegten fallengelassenen Waffe zu greifen sagt er diesen Spruch.
	VAR	STRING	ITookYourOre	;			// NSC plündert bewußtlosen SC/aNSC. Nachdem er sich einen Teil des Erzes genommen hat, sagt er diesen Spruch.
	var string	ShitNoOre		;			// NSC ärgert sich darüber, daß er beim Durchsuchen eines bewußtlosen/toten Körpers kein Erz gefunden hat!

// NSC verwarnt SC
	VAR	STRING	HandsOff;					// SC manipuliert ein MOB (Drehkreuz, Truhe, Tür) und ein befreundeter bzw. gildengleicher NSC sieht das...
	VAR	STRING	GetOutOfHere		;		// NSC erwischt	schwächeren	SC in seiner Hütte -> ("Raus hier")	(SC	soll aus Raum gehen)
	var	string	YouViolatedForbiddenTerritory		;	// SC wird beim Betreten eines verbotenen Portalraums erwischt -> Warnung!

	var	STRING	YouWannaFoolMe;				// SC schnappt NSC ein Item vor der Nase weg und wird mit $GiveItToMe aufgefordert es zurückzugeben -> SC gibt ein falsches Item an den NSC -> 'Willst Du mich verarschen'

	VAR	STRING	WhatsThisSupposedToBe	;	// 1. SC schleicht vor den Augen des NSCs -> "Was schleichst Du	hier rum?" (besser als "Was	soll das denn werden", weil	besseres Feedback!)
											// 2. SC bewegt	sich hinter	einer Wache	-> diese dreht sich	um und sagt	dann
	var string	WhyAreYouInHere			;	//im ZS_ClearRoom / SC steht in verbotenem Portalraum	-> schwächerer NSC fragt
	var string	WhatDidYouInThere		;	// Wache sieht Sc aus einer Hütte rauskommen und verwarnt ihn, ohne das ein Angriff folgt

	VAR	STRING	WiseMove;					// 1. NSC wurde	gewarnt, seine Waffe wegzustecken ($RemoveYourWeapon) -> SC	befolgt	dies und steckt	die	Waffe weg
											// 2. SC steht in verbotenem Raum und wird mit $GetOutOfHere aufgefordert, rauszugehen -> SC befolgt die Aufforderung
											// 3. SC hat NSC ein Item vor der Nase weggeschnappt und wurde mit $GiveItToMe aufgefordert	es zurückzugeben ->	SC gehorcht

// NSC alarmiert/warnt andere NSCs vor SC
	VAR	STRING	Alarm;						// Wache alarmiert die Sichtung	eines permanent	HOSTILE	SC/aNSC	"Alaaaaaaarm!!!!!"
											// Nicht Wache sieht wie ein Portalraum betreten wird, der einer Gilde zugeordnet ist und ruft die Wachen
											// Gemüse (NpcWorker) ruft Wachen nach einem Diebstahl/beobachteten Diebstahl etc.
	var string	IntruderAlert;				// SC hat einen bewachten Durchgang durchbrochen und die Wache alarmiert alle umstehenden
	VAR	STRING	BehindYou;					// NSC sieht, wie ein anderer NSC vom SC bestohlen wird	und	warnt das Opfer

// NSC beobachtet Kampf
	var	string	TheresAFight	;			// NSC entdeckt	einen Kampf	und	will zuschauen (ZS_WatchFight) -> vorher ein Spruch	wie	"Hey da	drüben gibt's einen	Kampf"
	VAR	STRING	HeyHeyHey;					// Hintergrund anfeuern	beim Beobachten	eines Kampfes: 'Hau	ihm	aufs Maul!'	(kommt alle	paar Sekunden!)
	VAR	STRING	CheerFight;					// NSC ist im Zustand WatchFight: Neutraler	Kämpfer	schlägt irgendeinen Typen. '5 Erz auf den Dicken'
	VAR	STRING	CheerFriend;				// NSC ist im Zustand WatchFight: Freund landet	einen Treffer. 'Immer in die Fresse!'
	VAR	STRING	Ooh;						// NSC ist im Zustand WatchFight: Freund kriegt	aufs Maul. 'Mist - das tat weh.'
	var	STRING	YeahWellDone;				// NSC sieht, wie SC/aNSC, zu dem er ANGRY/HOSTILE ist getötet wird. 'Gut gemacht, das hat sie Sau verdient.'

// NSC-Gegner flieht
	VAR	STRING	RunCoward;					// 1. Der NSC befindet sich	im Zustand WatchFight -> einer der Kämpfer haut	ab
											// 2. Der Gegner des NSCs flieht
	var	string	HeDefeatedHim	;			// NSC sieht wie ein SC/aNSC einen anderen aNSC/SC besiegt 	(WICHTIG: dies ist der normale Ausgang!)
	var	string	HeDeservedIt	;			// NSC sieht wie ein SC/aNSC, zu dem er	ANGRY/HOSTILE steht, besiegt wird -> ("DAS hat er verdient!")
	var	string	HeKilledHim		;			// NSC sieht wie ein SC/aNSC einen anderen aNSC/SC tötet	(WICHTIG: dies ist ein Skandal, niemand wird normalerweise	in einer "Schlägerei" getötet)
	var	string	ItWasAGoodFight	;			// NSC sieht wie ein FRIENDLY/NEUTRAL-SC/aNSC einen	anderen	besiegt

	VAR	STRING	Awake			;			// NSC wacht aus dem Zustand Sleep wieder auf (Aufwachen, räkeln)

// Grüße
	VAR	STRING	FriendlyGreetings;			// 1. Am Anfang	eines Dialoges, wenn NSC FRIENDLY/NEUTRAL zum SC,  2. Wenn sie sich unterwegs begegnen.
	VAR	STRING	ALGreetings;				// 1. Am Anfang	eines Dialoges, wenn NSC und SC aus Altem Lager und FRIENDLY/NEUTRAL ('Für Gomez'), 2. Wenn sie sich unterwegs begegnen.
	var	STRING	MageGreetings;				// 1. Am Anfang	eines Dialoges, wenn NSC und SC beide Magier und FRIENDLY/NEUTRAL, 2. Wenn sie sich unterwegs begegnen.
	VAR	STRING	SectGreetings;				// 1. Am Anfang	eines Dialoges, wenn NSC aus Psi-Camp und FRIENDLY/NEUTRAL	zum	SC ('Erwache. Der Schläfer erwache.') 2. Wenn sie sich unterwegs begegnen.

	var string	ThereHeIs;					// NSC zeigt SC wo ein anderer NSC steht nach dem der SC gefragt hat: "Da drüben ist er"

// Lehrer-Kommentare
	var string	NoLearnNoPoints			;	// NSC-Lehrer verbietet Steigerung - keine Lernpunkte!
	var string	NoLearnOverMax			;	// NSC-Lehrer verbietet Attribut-Steigerung über 100
	var string	NoLearnYouAlreadyKnow	;	// Du mußt erst Fortgeschritten sein, bevor du ein Meister werden kannst!
	var string	NoLearnYoureBetter		;	// Du bist jetzt schon besser!

// NSC spricht SC an
	VAR	STRING	HeyYou;						// z.B. Wache, die den SC im Räumen erwischt, wo er nicht hin darf sagt HeyYou, und geht dann zum SC

// NSC will nicht reden
	VAR	STRING	NotNow;						// NSC / Babe wird vom SC angesprochen,	lehnt aber ein Gespräch	ab.

// SC zu nah
	VAR	STRING	WhatDoYouWant;				// SC rückt NSC zu dicht auf die Pelle -> "Kann ich was für Dich tun?"
	VAR	STRING	ISaidWhatDoYouWant;			// NSC hat $WhatDoYouWant gesagt, aber der SC hat nicht reagiert -> "Was willst Du?"
// SC im Weg
	VAR	STRING	MakeWay;					// SC steht	schwächerem NSC im Weg	-> Aufforderung, Platz zu	machen
	VAR	STRING	OutOfMyWay;					// SC steht stärkerem NSC (Magier, Erzbaron) im Weg -> aggressive Aufforderung, Platz zu machen
	VAR	STRING	YouDeafOrWhat;				// SC folgt	nicht der Aufforderung des stärkeren NSCs	-> letzte Warnung, danach Angriff

// SC spricht NSC an, der ihn besiegt hat
	VAR	STRING	LookingForTroubleAgain;		//Erster Satz eines Dialoges, nachdem der NSC und der SC gekämpft haben (entweder wurde der SC besiegt oder es gab keinen klaren Ausgang des Kampfes)

// NSC ist schwächer...
	var string	LookAway;					// Eingeschüchterter NSC guckt weg bei bedrohlichen Situationen
	VAR	STRING	OkayKeepIt;					// SC trägt	Waffe des schächeren NSCs -> NSCs verlangt die Waffe zurück	($GiveItToMe) -> SC	bedroht	NSC	-> ("Okay, okay, du	kannst das Ding	behalten..." zurückweichen)
	VAR	STRING	WhatsThat;					// Verwandelter SC wird vor den Augen des NSCs wieder zum Menschen (Erschreckter Ausruf) Nsc wird aus dem MagicSleep wieder wach und wundert sich...

	VAR	STRING	ThatsMyWeapon;				// SC trägt	eine Waffe,	die	dem	NSC	gehört -> Folge: ZS_GetBackBelongings
	VAR	STRING	GiveItToMe;					// 1. SC trägt Waffe des NSCs -> NSC ist schwächer (also kein Kampf) ->	"Gib sie mir wieder"
	VAR	STRING	YouCanKeeptheCrap;			// 1. SC trägt Waffe des schwächeren NSCs ->	NSCs verlangt die Waffe	zurück ($GiveItToMe) ->	SC geht	einfach	weg	-> ("Behalt	das	Scheiß-Ding	doch!)
											// 2. NSC will ein Item	aufheben und wird von einem	stärkeren NSC gewarnt, der das auch	tun	will ->	unser NSC weicht zurück

	VAR	STRING	TheyKilledMyFriend;			// NSC Täter - NSC zu Opfer freundlich, zu Täter freundlich oder neutral

	var	string	YouDisturbedMySlumber;		// NSC wurde vom SC	mittelsanft	aus	dem	Schlaf gerissen	(z.B. durch	Ansprechen)

// Angry NSCs kommentieren SC-Aktionen
	VAR	STRING	SuckerGotSome;				// Angry NSC hat gehört, daß der SC umgehauen wurde. "Das Dich jemand umgehauen hat, geschieht Dir Recht!"

	VAR	STRING	SuckerDefeatedEBr;			// Du hast einen	EBR	besiegt. Er war wirklich beeindruckt!
	VAR	STRING	SuckerDefeatedGur;			// Du hast einen	GUR	niedergeschlagen,	Du bist	ein	toter Mann
	VAR	STRING	SuckerDefeatedMage;			// (News) - im Stil von SuckerDefeatedXY

	var string	SuckerDefeatedNOV_Guard;	// Der Spieler hat einen Novizen umgehauen, Templer spricht den Spieler an, Templer ist ANGRY zu Spieler
	var string	SuckerDefeatedVLK_Guard;	// Der Spieler hat einen Schützling der Wache niedergeschlagen
	var string	YouDefeatedMyComrade;		// Wache stellt fest, das sie gesehen/gehört hat, daß ich eine andere Wache umgehauen habe
	var string	YouDefeatedNOV_Guard;		// Der Spieler hat einen Novizen umgehauen, Templer spricht den Spieler an, Templer ist NEUTRAL/FRIENDLY zu Spieler
	var string	YouDefeatedVLK_Guard;		// Der Spieler hat einen Buddler umgehauen, Wache spricht den Spieler an, Wache ist NEUTRAL/FRIENDLY zu Spieler
	VAR	STRING	YouStoleFromMe;				// Du Sau hast mich beklaut

//Wichtige Person (Lehrer, Auftraggeber?), hat davon gehört, daß Du Mist gebaut hat...
// FIXME: damit das so benutzt werden kann müssen noch Anpassungen in der B_ReactToMemory.d gemacht werden
	VAR	STRING	YouStoleFromUs;				// eigene oder befreundete Gilde beklaut.
	VAR	STRING	YouStoleFromEBr;			// Erzbarone beklaut.
	VAR	STRING	YouStoleFromGur;			// Gurus beklaut.
	VAR	STRING	StoleFromMage;				// Magier beklaut.

	VAR	STRING	YouKilledMyFriend;			// jemand aus eigener oder befreundeter Gilde getötet
	var	STRING	YouKilledEBr;				// Erzbaron getötet
	VAR	STRING	YouKilledGur;				// Guru getötet
	VAR	STRING	YouKilledMage;				// Guru getötet

	VAR	STRING	YouKilledOCfolk;			// Gardist, Schatten oder Buddler getötet.
	VAR	STRING	YouKilledNCfolk;			// Söldner, Organisator, Schürfer oder Bauer getötet
	VAR	STRING	YouKilledPSIfolk;			// Templer oder Novize getötet

	VAR	STRING	GetThingsRight;				//SC hat Mist gebaut. NSC sagt, "Das wieder hinzubiegen wird nicht einfach!"

	VAR	STRING	YouDefeatedMeWell;			//Zu SC	freundlich/neutral:	Du hast	mich ganz schön	geplättet

// Ambient-Unterhaltungen zwischen zwei NSCs (gemurmelte Wortfetzen, die zufällig zu "Dialogen" zusammengewürfelt werden...
	VAR	STRING	Smalltalk01;				// ...wenn Du meinst...
	VAR	STRING	Smalltalk02;				// ...kann schon sein...
	VAR	STRING	Smalltalk03;				// ...war nicht besonders schlau....
	VAR	STRING	Smalltalk04;				// ...ich halt mich da lieber raus...
	VAR	STRING	Smalltalk05;				// ...das ist wirklich nicht mein Problem...
	VAR	STRING	Smalltalk06;				// ...war doch klar, daß das Ärger gibt...
	VAR	STRING	Smalltalk07;				// ...aber behalt's für Dich, muß nicht gleich jeder wissen...
	VAR	STRING	Smalltalk08;				// ...das passiert mir nicht nochmal...
	VAR	STRING	Smalltalk09;				// ...an der Gechichte muß wohl doch was dran sein...
	VAR	STRING	Smalltalk10;				// ...man muß eben aufpassen was man rumerzählt...
	VAR	STRING	Smalltalk11;				// ...solange ich damit nichts zu tun habe...
	VAR	STRING	Smalltalk12;				// ...man darf auch nicht alles glauben, was man hört...
	VAR	STRING	Smalltalk13;				// ...in seiner Haut will ich trotzdem nicht stecken...
	VAR	STRING	Smalltalk14;				// ...immer wieder die selbe Leier...
	VAR	STRING	Smalltalk15;				// ...manche lernen eben garnichts dazu...
	VAR	STRING	Smalltalk16;				// ...früher wäre das ganz anders gelaufen...
	VAR	STRING	Smalltalk17;				// ...gequatscht wird viel...
	VAR	STRING	Smalltalk18;				// ...ich hör nicht mehr auf das Gefasel...
	VAR	STRING	Smalltalk19;				// ...verlaß Dich auf jemanden und Du bist verlassen, das ist eben so...
	VAR	STRING	Smalltalk20;				// ...ich glaube kaum, daß sich daran was ändern wird...
	VAR	STRING	Smalltalk21;				// ...wahrscheinlich hast Du recht...
	VAR	STRING	Smalltalk22;				// ...erstmal abwarten. Es wird nichts so heiß gegessen, wie es gekocht wird...
	VAR	STRING	Smalltalk23;				// ...ich dachte, das wäre schon lange geklärt, aber das ist wohl nicht so...
	VAR	STRING	Smalltalk24;				// ...laß uns lieber über was anderes reden...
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
	VAR	STRING	Om;							// Îììì... (Meditation)

// SC Dialog
	var string	SC_HeyTurnAround;			//SC: Hey du! (Nsc ansprechen, steht mit Rücken zu dir)                                   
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
// 		Die SVM-Instanzen		(ToDo: News noch überarbeiten wie in Prototypen)
// ********************************

// Die einzelnen Instanzen der SVMs
// Diese müssen	immer "SVM_x" heissen, wobei x die VoiceNummer ist.

instance SVM_1 (C_SVM)	//Malocher (Volk, Schürfer)	Nörgler, Alkoholiker, schimpft über	alles - zieht Kraft aus seinem Hass

{
};


//SVM_2	// Misstrauisch (Volk, Bauern, Novizen, MILTEN) Misstrauisch. Defensiv. Angst in was reingezogen zu werden. Klug. Nov: Glauben durch Einschüchterung

instance SVM_2 (C_SVM)				// Misstrauisch
{
};




instance SVM_3 (C_SVM)				 // Depressiv (Resigniert. Menschliches Gemüse. "Ich schau noch´n bisschen an die Decke.." , "Wir sind eh alle verloren..." Nov:Glauben an Drogen
{
};


instance SVM_4 (C_SVM)				// Alter Sack,  (Torrez, KDF-Magier, alte Buddler....), alter Hase. Kann Grünschnäbeln noch was zeigen
{
	StopMagic					=	"SVM_4_StopMagic"					;//¯adnej magii!
	ISaidStopMagic				=	"SVM_4_ISaidStopMagic"				;//Pos³uchaj mojej rady i daruj sobie te czary-mary!
	WeaponDown					=	"SVM_4_WeaponDown"					;//Od³ó¿ broñ, chyba ¿e szukasz guza!
	ISaidWeaponDown				=	"SVM_4_ISaidWeaponDown"				;//No ju¿, od³ó¿ broñ!
	WatchYourAim				=	"SVM_4_WatchYourAim"				;//Uwa¿aj, jak tym wymachujesz!
	WatchYourAimAngry			=	"SVM_4_WatchYourAimAngry"			;//Jak siê nie uspokoisz, zabiorê ci tê zabawkê!
	WhatAreYouDoing				=	"SVM_4_WhatAreYouDoing"				;//Hej, ty! Uwa¿aj sobie!
	LetsForgetOurLittleFight	=	"SVM_4_LetsForgetOurLittleFight"	;//Zapomnijmy o naszej sprzeczce.
	Strange						=	"SVM_4_Strange"						;//WychodŸ! Poka¿ siê!
	DieMonster					=	"SVM_4_DieMonster"					;//Niewa¿ne ilu zabijesz. Wci¹¿ przychodz¹ nastêpni!
	DieMortalEnemy				=	"SVM_4_DieMortalEnemy"				;//To ju¿ koniec twojej drogi!
	NowWait						=	"SVM_4_NowWait"						;//Nauczê ciê, ¿e lepiej schodziæ mi z drogi...
	YouStillNotHaveEnough		=	"SVM_4_YouStillNotHaveEnough"		;//Ci¹gle nie masz doœæ?
	YouAskedForIt				=	"SVM_4_YouAskedForIt"				;//Sam siê o to prosi³eœ!
	NowWaitIntruder				= 	"SVM_4_NowWaitIntruder"				;//Biedny g³upcze. Lepiej mi by³o nie przeszkadzaæ.
	IWillTeachYouRespectForForeignProperty	=	"SVM_4_IWillTeachYouRespectForForeignProperty"	;//Jeœli myœlisz, ¿e pozwolê ci siê tu tak szwendaæ, to jesteœ w b³êdzie!
	DirtyThief					=	"SVM_4_DirtyThief"					;//Oœmieli³eœ siê mnie okraœæ!
	YouAttackedMyCharge			=	"SVM_4_YouAttackedMyCharge"			;//Wchodzenie nam w drogê nie wyjdzie ci na dobre.
	YouKilledOneOfUs			=	"SVM_4_YouKilledOneOfUs"			;//Zabi³eœ jednego z nas! Oko za oko!
	Dead						=	"SVM_4_Dead"						;//Aaarg!
	Aargh_1						=	"SVM_4_Aargh_1"						;//Aargh
	Aargh_2						=	"SVM_4_Aargh_2"						;//Aargh
	Aargh_3						=	"SVM_4_Aargh_3"						;//Aargh
	Berzerk						=	"SVM_4_Berzerk"						;//UUAAARRGGGHHH!!!
	YoullBeSorryForThis			=	"SVM_4_YoullBeSorryForThis"			;//Jeszcze po¿a³ujesz!
	YesYes						=	"SVM_4_YesYes"						;//Spokojnie, wygra³eœ!
	ShitWhatAMonster			=	"SVM_4_ShitWhatAMonster"			;//Wynoœmy siê st¹d i to szybko!
	Help						=	"SVM_4_Help"						;//Robiê siê na to za stary!
	WeWillMeetAgain				=	"SVM_4_WeWillMeetAgain"				;//Nie zapomnê ci tego zbyt szybko!
	NeverTryThatAgain			=	"SVM_4_NeverTryThatAgain"			;//Nigdy wiêcej tego nie próbuj!
	ITakeYourWeapon				=	"SVM_4_ITakeYourWeapon"				;//Chyba po¿yczê sobie twoj¹ broñ!
	ITookYourOre				=	"SVM_4_ITookYourOre"				;//Myœlê, ¿e lepiej wykorzystam twoj¹ rudê!
	ShitNoOre					=	"SVM_4_ShitNoOre"					;//Nie masz nawet marnej bry³ki rudy!
	HandsOff					=	"SVM_4_HandsOff"					;//£apy precz!
	GetOutOfHere				=	"SVM_4_GetOutOfHere"				;//Spadaj st¹d!
	YouViolatedForbiddenTerritory=	"SVM_4_YouViolatedForbiddenTerritory";//Nie masz tu czego szukaæ!
	YouWannaFoolMe				=	"SVM_4_YouWannaFoolMe"				;//Nie jestem w nastroju na takie wyg³upy!
	WhatsThisSupposedToBe		=	"SVM_4_WhatsThisSupposedToBe"		;//Hej, ty! Czemu siê tak skradasz?
	WhyAreYouInHere				=	"SVM_4_WhyYouAreInHere"				;//Wynoœ siê st¹d, zanim wezwê stra¿ników!
	WhatDidYouInThere			=	"SVM_4_WhatDidYouInThere"			;//Czego tu szuka³eœ?
	WiseMove					=	"SVM_4_WiseMove"					;//Masz szczêœcie...
	Alarm						=	"SVM_4_Alarm"						;//Stra¿! Tutaj!
	IntruderAlert				= 	"SVM_4_IntruderAlert"				;//INTRUZ!
	BehindYou					=	"SVM_4_BehindYou"					;//Za tob¹!
	TheresAFight				=	"SVM_4_TheresAFight"				;//Nastêpna bójka.
	HeyHeyHey					=	"SVM_4_HeyHeyHey"					;//Mocniej!
	CheerFight					=	"SVM_4_CheerFight"					;//Tylko na to ciê staæ?!
	CheerFriend					=	"SVM_4_CheerFriend"					;//Przy³ó¿ mu!
	Ooh							=	"SVM_4_Ooh"							;//Oddaj mu!
	YeahWellDone				=	"SVM_4_YeahWellDone"				;//Dobra robota!
	RunCoward					=	"SVM_4_RunCoward"					;//Ten tchórz ucieka!
	HeDefeatedHim				=	"SVM_4_HeDefeatedHim"				;//Za moich czasów walczono jak nale¿y!
	HeDeservedIt				=	"SVM_4_HeDeservedIt"				;//Sam sobie na to zas³u¿y³eœ!
	HeKilledHim					=	"SVM_4_HeKilledHim"					;//Zabi³eœ go! To wielki b³¹d!
	ItWasAGoodFight				=	"SVM_4_ItWasAGoodFight"				;//Dawniej walki by³y du¿o lepsze.
	FriendlyGreetings			=	"SVM_4_FriendlyGreetings"			;//Witaj.
	ThereHeIs					= 	"SVM_4_ThereHeIs"					;//Znajdziesz go tutaj!
	NoLearnNoPoints				= 	"SVM_4_NoLearnNoPoints"				;//Nie mogê ciê niczego nauczyæ. Brak ci doœwiadczenia.
	NoLearnOverMax				= 	"SVM_4_NoLearnOverMax"				;//Umiesz ju¿ wszystko. Spróbuj zaj¹æ siê czymœ innym.
	NoLearnYouAlreadyKnow		=	"SVM_4_NoLearnYouAlreadyKnow"		;//Musisz siê jeszcze wiele nauczyæ zanim zostaniesz Mistrzem!
	NoLearnYoureBetter			=	"SVM_4_NoLearnYoureBetter"			;//Jesteœ ju¿ lepszy!
	HeyYou						=	"SVM_4_HeyYou"						;//Hej tam!
	NotNow						=	"SVM_4_NotNow"						;//Nie teraz!
	WhatDoYouWant				=	"SVM_4_WhatDoYouWant"				;//Czego chcesz?
	ISaidWhatDoYouWant			=	"SVM_4_ISaidWhatDoYouWant"			;//Czego sobie ¿yczysz?
	MakeWay						=	"SVM_4_MakeWay"						;//Pozwól mi przejœæ!
	OutOfMyWay					=	"SVM_4_OutOfMyWay"					;//ZajdŸ mi z drogi, w tej chwili!
	YouDeafOrWhat				=	"SVM_4_YouDeafOrWhat"				;//Z³aŸ mi z drogi, albo oberwiesz w ucho!
	LookingForTroubleAgain		=	"SVM_4_LookingForTroubleAgain"		;//Nadal szukasz k³opotów?
	LookAway					=	"SVM_4_LookAway"					;//Nic nie widzia³em, nic nie s³ysza³em...
	OkayKeepIt					=	"SVM_4_OkayKeepIt"					;//Zatrzymaj to sobie!
	WhatsThat					=	"SVM_4_WhatsThat"					;//Co to by³o?
	ThatsMyWeapon				=	"SVM_4_ThatsMyWeapon"				;//B¹dŸ mi³ym ch³opcem i oddaj mi tê broñ!
	GiveItToMe					=	"SVM_4_GiveItToMe"					;//No ju¿, daj mi to!
	YouCanKeeptheCrap			=	"SVM_4_YouCanKeeptheCrap"			;//Albo nie! I tak chcia³em siê tego pozbyæ!
	TheyKilledMyFriend			=	"SVM_4_TheyKilledMyFriend"			;//Ja dopadnê tego, kto za³atwi³ jednego z naszych...
	YouDisturbedMySlumber		=	"SVM_4_YouDisturbedMySlumber"		;//Zak³ócasz mój odpoczynek!
	SuckerGotSome				=	"SVM_4_SuckerGotSome"				;//Dosta³eœ w ³eb? Od pocz¹tku nale¿a³o ci siê porz¹dne lanie!
	SuckerDefeatedEBr			=	"SVM_4_SuckerDefeatedEBr"			;//Pokona³eœ Magnata!
	YouDefeatedMyComrade		=	"SVM_4_YouDefeatedMyComrade"		;//Podpad³eœ mojemu kumplowi. Teraz masz przechlapane!
	YouStoleFromMe				=	"SVM_4_YouStoleFromMe"				;//Trzymaj ³apy z dala od moich rzeczy, zrozumiano?
	YouStoleFromUs				=	"SVM_4_YouStoleFromUs"				;//Masz coœ, co nale¿y do nas. Teraz nam to oddasz!
	YouStoleFromEBr				=	"SVM_4_YouStoleFromEBr"				;//Cz³owieku! Okrad³eœ Magnatów?! Ale siê wœciekn¹.
	YouStoleFromGur				=	"SVM_4_YouStoleFromGur"				;//Okrad³eœ Guru! Szkoda tylko, ¿e da³eœ siê z³apaæ.
	StoleFromMage				=	"SVM_4_StoleFromMage"				;//Magowie nie lubi¹ jak ktoœ grzebie w ich rzeczach!
	YouKilledMyFriend			=	"SVM_4_YouKilledMyFriend"			;//Masz na sumieniu jednego z naszych! Jeszcze jeden taki wybryk i trafisz do piachu!
	YouKilledEBr				=	"SVM_4_YouKilledEBr"				;//Zabi³eœ Magnata! Stary, odbi³o ci?!
	GetThingsRight				=	"SVM_4_GetThingsRight"				;//Nie bêdzie ³atwo to teraz odkrêciæ!
	YouDefeatedMeWell			=	"SVM_4_YouDefeatedMeWell"			;//NieŸle mnie spra³eœ, stary! To by³a uczciwa walka, ale ju¿ siê skoñczy³a!
	Smalltalk01					=	"SVM_4_Smalltalk01"					;// ... jeœli myœlisz, ¿e ...
	Smalltalk02					=	"SVM_4_Smalltalk02"					;// ... mo¿e ...
	Smalltalk03					=	"SVM_4_Smalltalk03"					;// ... to nie by³o zbyt m¹dre ...
	Smalltalk04					=	"SVM_4_Smalltalk04"					;// ... lepiej siê do tego nie mieszaæ ...
	Smalltalk05					=	"SVM_4_Smalltalk05"					;// ... to nie mój problem ...
	Smalltalk06					=	"SVM_4_Smalltalk06"					;// ... od razu wiedzia³em, ¿e bêd¹ k³opoty ...
	Smalltalk07					=	"SVM_4_Smalltalk07"					;// ... tylko zachowaj to dla siebie. Inni nie powinni wiedzieæ ...
	Smalltalk08					=	"SVM_4_Smalltalk08"					;// ... to siê ju¿ wiêcej nie powtórzy ...
	Smalltalk09					=	"SVM_4_Smalltalk09"					;// ... w tej historii musi byæ jednak ziarno prawdy ...
	Smalltalk10					=	"SVM_4_Smalltalk10"					;// ... musisz uwa¿aæ na to, co mówisz przy obcych ...
	Smalltalk11					=	"SVM_4_Smalltalk11"					;// ... tak d³ugo, jak mnie to nie dotyczy ...
	Smalltalk12					=	"SVM_4_Smalltalk12"					;// ... nie powinieneœ wierzyæ we wszystko ...
	Smalltalk13					=	"SVM_4_Smalltalk13"					;// ... nie chcia³bym byæ teraz w jego skórze ...
	Smalltalk14					=	"SVM_4_Smalltalk14"					;// ... zawsze to samo ...
	Smalltalk15					=	"SVM_4_Smalltalk15"					;// ... niektórzy nigdy siê nie naucz¹ ...
	Smalltalk16					=	"SVM_4_Smalltalk16"					;// ... kiedyœ takie sprawy za³atwia³o siê inaczej ...
	Smalltalk17					=	"SVM_4_Smalltalk17"					;// ... ludzie zawsze gadaj¹ ...
	Smalltalk18					=	"SVM_4_Smalltalk18"					;// ... mam ju¿ doœæ tej paplaniny ...
	Smalltalk19					=	"SVM_4_Smalltalk19"					;// ... w dzisiejszych czasach na nikim nie mo¿na polegaæ, ot co! ...
	Smalltalk20					=	"SVM_4_Smalltalk20"					;// ... to siê chyba nigdy nie skoñczy ...
	Smalltalk21					=	"SVM_4_Smalltalk21"					;// ... pewnie masz racjê ...
	Smalltalk22					=	"SVM_4_Smalltalk22"					;// ... czekaj. Lepiej siê w nic nie pakowaæ ...
	Smalltalk23					=	"SVM_4_Smalltalk23"					;// ... myœla³em, ¿e to siê skoñczy³o ju¿ dawno temu ...
	Smalltalk24					=	"SVM_4_Smalltalk24"					;// ... pogadajmy lepiej o czymœ innym ...
	Om							= 	"SVM_4_Om"							;//Ommm
};


instance SVM_5 (C_SVM)				//Lebenskünstler, offen, Fröhlich. humorvoller Verarscher. Auch: Fauler Verpisser. Selbstbewußt, wortgewandt, charismatisch. (Lester)
{
	StopMagic					=	"SVM_5_StopMagic"					;//¯adnego czarowania!
	ISaidStopMagic				=	"SVM_5_ISaidStopMagic"				;//Dobrze ci radzê! ¯adnej magii!
	WeaponDown					=	"SVM_5_WeaponDown"					;//Co chcesz zrobiæ z t¹ broni¹, cz³owieku?!
	ISaidWeaponDown				=	"SVM_5_ISaidWeaponDown"				;//No ju¿, schowaj tê broñ!
	WatchYourAim				=	"SVM_5_WatchYourAim"				;//Przestañ we mnie celowaæ, ba³wanie!
	WatchYourAimAngry			=	"SVM_5_WatchYourAimAngry"			;//Jak natychmiast nie przestaniesz, zrobiê z ciebie kotlety!
	WhatAreYouDoing				=	"SVM_5_WhatAreYouDoing"				;//Hej, œlepy jesteœ, czy co?
	LetsForgetOurLittleFight	=	"SVM_5_LetsForgetOurLittleFight"	;//Mo¿e zapomnijmy o naszej ma³ej sprzeczce, dobra?
	Strange						=	"SVM_5_Strange"						;//Ale by³ tutaj chwilê temu?! Dziwne!
	DieMonster					=	"SVM_5_DieMonster"					;//Twoja kolej, palancie!
	DieMortalEnemy				=	"SVM_5_DieMortalEnemy"				;//Czas zap³aty!
	NowWait						=	"SVM_5_NowWait"						;//Prosisz siê o solidne lanie!
	YouStillNotHaveEnough		=	"SVM_5_YouStillNotHaveEnough"		;//Nadal nie masz doœæ?
	YouAskedForIt				=	"SVM_5_YouAskedForIt"				;//Dobra, sam siê o to prosi³eœ!
	NowWaitIntruder				= 	"SVM_5_NowWaitIntruder"				;//Bêd¹ ciê wynosiæ na noszach!
	IWillTeachYouRespectForForeignProperty	=	"SVM_5_IWillTeachYouRespectForForeignProperty"	;//Ostrzega³em ciê! Jak bêdziesz grzeba³ w moich rzeczach, dostaniesz po ³apach!
	DirtyThief					=	"SVM_5_DirtyThief"					;//Ty z³odzieju! Ja ci poka¿ê!
	YouAttackedMyCharge			=	"SVM_5_YouAttackedMyCharge"			;//Zadzieranie z moimi ch³opakami nie wyjdzie ci na dobre!
	YouKilledOneOfUs			=	"SVM_5_YouKilledOneOfUs"			;//Zabi³eœ jednego z moich ludzi. Teraz ja zabijê ciebie!
	Dead						=	"SVM_5_Dead"					;//Aaarg!
	Aargh_1						=	"SVM_5_Aargh_1"						;//Aargh
	Aargh_2						=	"SVM_5_Aargh_2"						;//Aargh
	Aargh_3						=	"SVM_5_Aargh_3"						;//Aargh
	Berzerk						=	"SVM_5_Berzerk"						;//UUAAARRGGGHHH!!!
	YoullBeSorryForThis			=	"SVM_5_YoullBeSorryForThis"			;//Jeszcze po¿a³ujesz!
	YesYes						=	"SVM_5_YesYes"						;//Spokojnie, wygra³eœ!
	ShitWhatAMonster			=	"SVM_5_ShitWhatAMonster"			;//To jak dla mnie trochê za du¿o!
	Help						=	"SVM_5_Help"						;//Cholera!
	WeWillMeetAgain				=	"SVM_5_WeWillMeetAgain"				;//Nastêpnym razem bêdzie trochê inaczej!
	NeverTryThatAgain			=	"SVM_5_NeverTryThatAgain"			;//Nigdy wiêcej tego nie próbuj!
	ITakeYourWeapon				=	"SVM_5_ITakeYourWeapon"				;//Podoba mi siê twoja broñ!
	ITookYourOre				=	"SVM_5_ITookYourOre"				;//Ja siê lepiej zaopiekujê twoj¹ rud¹!
	ShitNoOre					=	"SVM_5_ShitNoOre"					;//Co za pech! ¯adnej rudy!
	HandsOff					=	"SVM_5_HandsOff"					;//£apy precz!
	GetOutOfHere				=	"SVM_5_GetOutOfHere"				;//Wynoœ siê st¹d!
	YouViolatedForbiddenTerritory=	"SVM_5_YouViolatedForbiddenTerritory";//Hej! Sk¹d siê tu wzi¹³eœ?
	YouWannaFoolMe				=	"SVM_5_YouWannaFoolMe"				;//Dobry ¿art!
	WhatsThisSupposedToBe		=	"SVM_5_WhatsThisSupposedToBe"		;//Czemu siê tak skradasz?
	WhyAreYouInHere				=	"SVM_5_WhyYouAreInHere"				;//Wynoœ siê st¹d, zanim wezwê stra¿ników!
	WhatDidYouInThere			=	"SVM_5_WhatDidYouInThere"			;//Nie masz tu czego szukaæ!
	WiseMove					=	"SVM_5_WiseMove"					;//Szybko siê uczysz!
	IntruderAlert				= 	"SVM_5_IntruderAlert"				;//ALARM!
	BehindYou					=	"SVM_5_BehindYou"					;//Hej, uwa¿aj!
	TheresAFight				=	"SVM_5_TheresAFight"				;//Rozróba!
	HeyHeyHey					=	"SVM_5_HeyHeyHey"					;//Dalej!
	CheerFight					=	"SVM_5_CheerFight"					;//Œwietnie!
	CheerFriend					=	"SVM_5_CheerFriend"					;//Przy³ó¿ mu wreszcie!
	Ooh							=	"SVM_5_Ooh"							;//Tylko uwa¿aj!
	YeahWellDone				=	"SVM_5_YeahWellDone"				;//Najwy¿szy czas!
	RunCoward					=	"SVM_5_RunCoward"					;//Oho! Bierze nogi za pas!
	HeDefeatedHim				=	"SVM_5_HeDefeatedHim"				;//Zwyciêzca, bez dwóch zdañ!
	HeDeservedIt				=	"SVM_5_HeDeservedIt"				;//Zas³u¿y³ na to!
	HeKilledHim					=	"SVM_5_HeKilledHim"					;//Tak po prostu zabiæ cz³owieka... Bêdziesz mia³ teraz niez³e k³opoty!
	ItWasAGoodFight				=	"SVM_5_ItWasAGoodFight"				;//Co za walka!
	FriendlyGreetings			=	"SVM_5_FriendlyGreetings"			;//Witaj, przyjacielu!
	ThereHeIs					= 	"SVM_5_ThereHeIs"					;//Tutaj.
	NoLearnNoPoints				= 	"SVM_5_NoLearnNoPoints"				;//Nie mogê ciê niczego nauczyæ. Brak ci doœwiadczenia.
	NoLearnOverMax				= 	"SVM_5_NoLearnOverMax"				;//Umiesz ju¿ wszystko. Spróbuj zaj¹æ siê czymœ innym.
	NoLearnYouAlreadyKnow		=	"SVM_5_NoLearnYouAlreadyKnow"		;//Musisz siê jeszcze wiele nauczyæ zanim zostaniesz Mistrzem!
	NoLearnYoureBetter			=	"SVM_5_NoLearnYoureBetter"			;//Jesteœ ju¿ lepszy!
	HeyYou						=	"SVM_5_HeyYou"						;//Hej, ty!
	NotNow						=	"SVM_5_NotNow"						;//Nie teraz!
	WhatDoYouWant				=	"SVM_5_WhatDoYouWant"				;//Czym mogê s³u¿yæ?
	ISaidWhatDoYouWant			=	"SVM_5_ISaidWhatDoYouWant"			;//Czego chcesz?
	MakeWay						=	"SVM_5_MakeWay"						;//Przepuœæ mnie.
	OutOfMyWay					=	"SVM_5_OutOfMyWay"					;//No rusz siê, chcê przejœæ.
	YouDeafOrWhat				=	"SVM_5_YouDeafOrWhat"				;//G³uchy jesteœ, czy szukasz k³opotów?
	LookingForTroubleAgain		=	"SVM_5_LookingForTroubleAgain"		;//Nadal szukasz k³opotów?
	LookAway					=	"SVM_5_LookAway"					;//Ja NIC nie widzia³em! Nawet nie wiem, co siê sta³o!
	OkayKeepIt					=	"SVM_5_OkayKeepIt"					;//Dobra, zatrzymaj to sobie!
	WhatsThat					=	"SVM_5_WhatsThat"					;//Co to by³o?
	ThatsMyWeapon				=	"SVM_5_ThatsMyWeapon"				;//Wola³bym dostaæ z powrotem moj¹ broñ.
	GiveItToMe					=	"SVM_5_GiveItToMe"					;//Daj mi to!
	YouCanKeeptheCrap			=	"SVM_5_YouCanKeeptheCrap"			;//Có¿, nie ma tego z³ego... Mam tego wiêcej!
	TheyKilledMyFriend			=	"SVM_5_TheyKilledMyFriend"			;//Dorwali jednego z naszych. Jak siê dowiem, kto to zrobi³...
	YouDisturbedMySlumber		=	"SVM_5_YouDisturbedMySlumber"		;//Hej, co siê dzieje? Czemu mnie budzisz?
	SuckerGotSome				=	"SVM_5_SuckerGotSome"				;//Hê? Dosta³eœ baty? I bardzo dobrze!
	SuckerDefeatedEBr			=	"SVM_5_SuckerDefeatedEBr"			;//Pokona³eœ Magnata. Facet by³ pod wra¿eniem.
	YouDefeatedMyComrade		=	"SVM_5_YouDefeatedMyComrade"		;//Powali³eœ mojego kumpla, a ja chcê wiedzieæ, dlaczego?
	YouStoleFromMe				=	"SVM_5_YouStoleFromMe"				;//Œmiesz siê tu jeszcze pokazywaæ, parszywy z³odzieju?
	YouStoleFromUs				=	"SVM_5_YouStoleFromUs"				;//Masz kilka rzeczy, które nale¿¹ do nas. Teraz je nam grzecznie oddasz.
	YouKilledMyFriend			=	"SVM_5_YouKilledMyFriend"			;//Masz na sumieniu jednego z naszych! Jeszcze jeden taki wybryk i bêdziesz gryz³ ziemiê!
	YouKilledEBr				=	"SVM_5_YouKilledEBr"				;//Zabi³eœ Magnata! Stary, odbi³o ci?!
	GetThingsRight				=	"SVM_5_GetThingsRight"				;//Nie ³atwo bêdzie to teraz odkrêciæ!
	YouDefeatedMeWell			=	"SVM_5_YouDefeatedMeWell"			;//Spuœci³eœ mi niez³e baty, stary. To by³a dobra walka, ale ju¿ siê skoñczy³a!
	Smalltalk01					=	"SVM_5_Smalltalk01"					;// ... jeœli myœlisz, ¿e ...
	Smalltalk02					=	"SVM_5_Smalltalk02"					;// ... mo¿e ...
	Smalltalk03					=	"SVM_5_Smalltalk03"					;// ... to nie by³o zbyt m¹dre ...
	Smalltalk04					=	"SVM_5_Smalltalk04"					;// ... lepiej siê do tego nie mieszaæ ...
	Smalltalk05					=	"SVM_5_Smalltalk05"					;// ... to nie mój problem ...
	Smalltalk06					=	"SVM_5_Smalltalk06"					;// ... od razu wiedzia³em, ¿e bêd¹ k³opoty ...
	Smalltalk07					=	"SVM_5_Smalltalk07"					;// ... tylko zachowaj to dla siebie. Inni nie powinni wiedzieæ ...
	Smalltalk08					=	"SVM_5_Smalltalk08"					;// ... to siê ju¿ wiêcej nie powtórzy ...
	Smalltalk09					=	"SVM_5_Smalltalk09"					;// ... w tej historii musi byæ jednak ziarno prawdy ...
	Smalltalk10					=	"SVM_5_Smalltalk10"					;// ... musisz uwa¿aæ na to, co mówisz przy obcych ...
	Smalltalk11					=	"SVM_5_Smalltalk11"					;// ... tak d³ugo, jak mnie to nie dotyczy ...
	Smalltalk12					=	"SVM_5_Smalltalk12"					;// ... nie powinieneœ wierzyæ we wszystko ...
	Smalltalk13					=	"SVM_5_Smalltalk13"					;// ... nie chcia³bym byæ teraz w jego skórze ...
	Smalltalk14					=	"SVM_5_Smalltalk14"					;// ... zawsze to samo ...
	Smalltalk15					=	"SVM_5_Smalltalk15"					;// ... niektórzy nigdy siê nie naucz¹ ...
	Smalltalk16					=	"SVM_5_Smalltalk16"					;// ... kiedyœ takie sprawy za³atwia³o siê inaczej ...
	Smalltalk17					=	"SVM_5_Smalltalk17"					;// ... ludzie zawsze gadaj¹ ...
	Smalltalk18					=	"SVM_5_Smalltalk18"					;// ... mam ju¿ doœæ tej paplaniny ...
	Smalltalk19					=	"SVM_5_Smalltalk19"					;// ... w dzisiejszych czasach na nikim nie mo¿na polegaæ, ot co! ...
	Smalltalk20					=	"SVM_5_Smalltalk20"					;// ... to siê chyba nigdy nie skoñczy ...
	Smalltalk21					=	"SVM_5_Smalltalk21"					;// ... pewnie masz racjê ...
	Smalltalk22					=	"SVM_5_Smalltalk22"					;// ... czekaj. Lepiej siê w nic nie pakowaæ ...
	Smalltalk23					=	"SVM_5_Smalltalk23"					;// ... myœla³em, ¿e to siê skoñczy³o ju¿ dawno temu ...
	Smalltalk24					=	"SVM_5_Smalltalk24"					;// ... pogadajmy lepiej o czymœ innym ...
	HermitMutterWings01			=	"DIA_HERMIT_WINDCATCHER_MUTTER_00_04"	;//Skrzyd³a, skrzyd³a...
	HermitMutterWings02			=	"DIA_HERMIT_WINDCATCHER_MUTTER_01_04"	;//Gdzie skrzyd³a? Nie ma skrzyde³!
	HermitMutterWings03			=	"DIA_HERMIT_WINDCATCHER_MUTTER_02_04"	;//Skrzyde³ka by siê zda³y...
	HermitMutterHerbs01			=	"DIA_HERMIT_HERBS_MUTTER_00_04"		;//Zió³ko zerwa³eœ.
	HermitMutterHerbs02			=	"DIA_HERMIT_HERBS_MUTTER_01_04"		;//Z korzeniem.
	HermitMutterHerbs03			=	"DIA_HERMIT_HERBS_MUTTER_02_04"		;//D³u¿nyœ mi.
	HermitMutterHerbs04			=	"DIA_HERMIT_HERBS_MUTTER_03_04"		;//£ody¿ki i korzonki.
	HermitMutterHerbs05			=	"DIA_HERMIT_HERBS_MUTTER_04_04"		;//Co za zió³ko.
	HermitMutterShipwreck01			=	"DIA_HERMIT_SHIPWRECK_MUTTER_00_04"	;//Statek umar³ych!
	HermitMutterShipwreck02			=	"DIA_HERMIT_SHIPWRECK_MUTTER_01_04"	;//Roztrzaska³ siê w drzazgi.
	HermitMutterShipwreck03			=	"DIA_HERMIT_SHIPWRECK_MUTTER_02_04"	;//Morze siê gniewa.
	HermitMutterShipwreck04			=	"DIA_HERMIT_SHIPWRECK_MUTTER_03_04"	;//Fala nadchodzi.
	HermitMutterShipwreck05			=	"DIA_HERMIT_SHIPWRECK_MUTTER_04_04"	;//Morska piana!
	HermitMutterFoliant01			=	"DIA_HERMIT_FOLIANT_MUTTER_00_04"	;//Cudze ksi¹¿eczki.
	HermitMutterFoliant02			=	"DIA_HERMIT_FOLIANT_MUTTER_01_04"	;//Cudze myœli.
	HermitMutterFoliant03			=	"DIA_HERMIT_FOLIANT_MUTTER_02_04"	;//W ³añcuchy!
	HermitMutterFoliant04			=	"DIA_HERMIT_FOLIANT_MUTTER_03_04"	;//Wy³owili z morza!
	HermitMutterFoliant05			=	"DIA_HERMIT_FOLIANT_MUTTER_04_04"	;//Magowie i ksiêgi.
	HermitMutterFoliant06			=	"DIA_HERMIT_FOLIANT_MUTTER_05_04"	;//Co mówi¹ ksi¹¿eczki?
	HermitMutterFoliant07			=	"DIA_HERMIT_FOLIANT_MUTTER_06_04"	;//Ko, ko, ko.
	HermitMutterFoliant08			=	"DIA_HERMIT_FOLIANT_MUTTER_07_04"	;//A co ja mam do tego?
	RiggerInspectRock01			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_00_05";//Trochê wysoko.
	RiggerInspectRock02			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_01_05";//Niez³y chwyt.
	RiggerInspectRock03			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_02_05";//Gdyby nie ten deszcz...
	RiggerInspectRock04			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_03_05";//Tu mokro.
	RiggerInspectRock05			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_04_05";//Uuu...
	RiggerInspectRock06			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_05_05";//Œlisko.
	RiggerInspectRock07			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_06_05";//A tutaj?
	RiggerInspectRock08			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_07_05";//Mo¿e tu...
	RiggerInspectRock09			=	"DIA_RIGGER_ASCENT_INSPECT_ROCK_MUTTER_08_05";//Muszê to przemyœleæ.
	RiggerCombatLowHp01			=	"DIA_RIGGER_COMBAT_LOW_HP_00_05";//Cholera!
	RiggerCombatLowHp02			=	"DIA_RIGGER_COMBAT_LOW_HP_01_05";//Pomó¿!
	RiggerCombatLowHp03			=	"DIA_RIGGER_COMBAT_LOW_HP_02_05";//Os³aniaj mnie!
	RiggerCombatLowHp04			=	"DIA_RIGGER_COMBAT_LOW_HP_03_05";//Gnoju!
	RiggerCombatLowHp05			=	"DIA_RIGGER_COMBAT_LOW_HP_04_05";//Kurwa maæ!
	Om							= 	"SVM_5_Om"							;//Ommm
	FinalSmalltalkFear01 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_00_05"; //Nie jestem pewien...
	FinalSmalltalkFear02 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_02_05"; //Mo¿e lepiej tego nie robiæ?
	FinalSmalltalkFear03 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_04_05"; //A jeœli siê nie uda?
	FinalSmalltalkFear04 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_06_05"; //Ja bym tego nie robi³...
	FinalSmalltalkFear05 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_08_05"; //Mam od tego ciarki.
	FinalSmalltalkFear06 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_10_05"; //Cholerna magia.
	FinalSmalltalkGreed01 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_00_05"; //Nie tak siê umawialiœmy!
	FinalSmalltalkGreed02 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_02_05"; //Obieca³eœ mi nagrodê.
	FinalSmalltalkGreed03 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_04_05"; //To zupe³nie co innego!
	FinalSmalltalkGreed04 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_06_05"; //I co wtedy?
	FinalSmalltalkGreed05 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_08_05"; //Nie zgadzam siê.
	FinalSmalltalkGreed06 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_10_05"; //Jeszcze zobaczymy.
};

//////////////////////////////////////////
instance SVM_6 (C_SVM)				//Raufbold	(Will saufen und raufen	(Matrose) Alkoholiker. Grölt viel)
{
};

//////////////////////////////////////////
instance SVM_7 (C_SVM)				//Freak, Aggressiv. Spielt mit seiner Macht. Sadist. Org: Abschaum, den im AL keiner wollte. Nov (selten): Durchgeknallter Abschaum.
{
	Smalltalk01					=	"SVM_7_Smalltalk01"					;// ... jeœli myœlisz, ¿e ...
	Smalltalk02					=	"SVM_7_Smalltalk02"					;// ... mo¿e ...
	Smalltalk03					=	"SVM_7_Smalltalk03"					;// ... to nie by³o zbyt m¹dre ...
	Smalltalk04					=	"SVM_7_Smalltalk04"					;// ... lepiej siê do tego nie mieszaæ ...
	Smalltalk05					=	"SVM_7_Smalltalk05"					;// ... to nie mój problem ...
	Smalltalk06					=	"SVM_7_Smalltalk06"					;// ... od razu wiedzia³em, ¿e bêd¹ k³opoty ...
	Smalltalk07					=	"SVM_7_Smalltalk07"					;// ... tylko zachowaj to dla siebie. Inni nie powinni wiedzieæ ...
	Smalltalk08					=	"SVM_7_Smalltalk08"					;// ... to siê ju¿ wiêcej nie powtórzy ...
	Smalltalk09					=	"SVM_7_Smalltalk09"					;// ... w tej historii musi byæ jednak ziarno prawdy ...
	Smalltalk10					=	"SVM_7_Smalltalk10"					;// ... musisz uwa¿aæ na to, co mówisz przy obcych ...
	Smalltalk11					=	"SVM_7_Smalltalk11"					;// ... tak d³ugo, jak mnie to nie dotyczy ...
	Smalltalk12					=	"SVM_7_Smalltalk12"					;// ... nie powinieneœ wierzyæ we wszystko ...
	Smalltalk13					=	"SVM_7_Smalltalk13"					;// ... nie chcia³bym byæ teraz w jego skórze ...
	Smalltalk14					=	"SVM_7_Smalltalk14"					;// ... zawsze to samo ...
	Smalltalk15					=	"SVM_7_Smalltalk15"					;// ... niektórzy nigdy siê nie naucz¹ ...
	Smalltalk16					=	"SVM_7_Smalltalk16"					;// ... kiedyœ takie sprawy za³atwia³o siê inaczej ...
	Smalltalk17					=	"SVM_7_Smalltalk17"					;// ... ludzie zawsze gadaj¹ ...
	Smalltalk18					=	"SVM_7_Smalltalk18"					;// ... mam ju¿ doœæ tej paplaniny ...
	Smalltalk19					=	"SVM_7_Smalltalk19"					;// ... w dzisiejszych czasach na nikim nie mo¿na polegaæ, ot co! ...
	Smalltalk20					=	"SVM_7_Smalltalk20"					;// ... to siê chyba nigdy nie skoñczy ...
	Smalltalk21					=	"SVM_7_Smalltalk21"					;// ... pewnie masz racjê ...
	Smalltalk22					=	"SVM_7_Smalltalk22"					;// ... czekaj. Lepiej siê w nic nie pakowaæ ...
	Smalltalk23					=	"SVM_7_Smalltalk23"					;// ... myœla³em, ¿e to siê skoñczy³o ju¿ dawno temu ...
	Smalltalk24					=	"SVM_7_Smalltalk24"					;// ... pogadajmy lepiej o czymœ innym ...
};

//////////////////////////////////////////
instance SVM_8 (C_SVM)				// Elite-Garde. Ultra-cool. Pflichtbewusst, ernst, nüchtern! Klare Stimme
{
};


instance SVM_9 (C_SVM)				// brummig		   gemütlicher Hüne, Besonnen, Brummiger Bär, Einfacher	Mensch
{
};



instance SVM_10	(C_SVM)				// Schlau, verschlagen,	heimlich, Zwielichtig, zynisch,	intrigant Dealer (RAVEN, KALOM)
{
	StopMagic					=	"SVM_10_StopMagic"						;//¯adnej magii!
	ISaidStopMagic				=	"SVM_10_ISaidStopMagic"					;//Natychmiast przestañ!
	WeaponDown					=	"SVM_10_WeaponDown"						;//Schowaj broñ!
	ISaidWeaponDown				=	"SVM_10_ISaidWeaponDown"				;//Co ty wyprawiasz? Szukasz guza?!
	WatchYourAim				=	"SVM_10_WatchYourAim"					;//Schowasz to sam, czy mam ci pomóc?!
	WatchYourAimAngry			=	"SVM_10_WatchYourAimAngry"				;//Jak nie przestaniesz we mnie celowaæ, to oberwiesz!
	WhatAreYouDoing				=	"SVM_10_WhatAreYouDoing"				;//Hej! Uwa¿aj! Chcesz dostaæ w ucho?!
	LetsForgetOurLittleFight	=	"SVM_10_LetsForgetOurLittleFight"		;//Hej, stary! Zapomnijmy o tej sprzeczce, dobra?
	Strange						=	"SVM_10_Strange"						;//Wy³aŸ! Poka¿ siê!
	DieMonster					=	"SVM_10_DieMonster"						;//Skurczybyki!
	DieMortalEnemy				=	"SVM_10_DieMortalEnemy"					;//Ju¿ po tobie!
	NowWait						=	"SVM_10_NowWait"						;//Czas zap³aty!
	YouStillNotHaveEnough		=	"SVM_10_YouStillNotHaveEnough"			;//Chyba bardzo chcesz dostaæ w dziób, co?
	YouAskedForIt				=	"SVM_10_YouAskedForIt"					;//Sam siê o to prosi³eœ!
	NowWaitIntruder				= 	"SVM_10_NowWaitIntruder"				;//Por¹biê ciê na dzwona!
	IWillTeachYouRespectForForeignProperty	=	"SVM_10_IWillTeachYouRespectForForeignProperty"	;//Ostrzega³em ciê! Jak bêdziesz grzeba³ w moich rzeczach, dostaniesz po ³apach!
	DirtyThief					=	"SVM_10_DirtyThief"						;//Ty z³odzieju! Zat³ukê ciê!
	YouAttackedMyCharge			=	"SVM_10_YouAttackedMyCharge"			;//Nikt nie bêdzie podskakiwa³ moim kumplom!
	YouKilledOneOfUs			=	"SVM_10_YouKilledOneOfUs"				;//Zabi³eœ jednego z moich ludzi. Teraz ja zabijê ciebie!
	Dead						=	"SVM_10_Dead"							;//Aaarg!
	Aargh_1						=	"SVM_10_Aargh_1"						;//Aargh
	Aargh_2						=	"SVM_10_Aargh_2"						;//Aargh
	Aargh_3						=	"SVM_10_Aargh_3"						;//Aargh
	Berzerk						=	"SVM_10_Berzerk"						;//UUAAARRGGGHHH!!!
	YoullBeSorryForThis			=	"SVM_10_YoullBeSorryForThis"			;//Jeszcze dostaniesz za swoje, bêkarcie!
	YesYes						=	"SVM_10_YesYes"							;//Dobra, dobra! Wygra³eœ!
	ShitWhatAMonster			=	"SVM_10_ShitWhatAMonster"				;//Co za potwór! W nogi!
	Help						=	"SVM_10_Help"							;//Odwrót!
	WeWillMeetAgain				=	"SVM_10_WeWillMeetAgain"				;//Jeszcze ci poka¿ê!
	NeverTryThatAgain			=	"SVM_10_NeverTryThatAgain"				;//Spróbuj tego jeszcze raz, a po¿a³ujesz!
	ITakeYourWeapon				=	"SVM_10_ITakeYourWeapon"				;//Zabieram twoj¹ broñ!
	ITookYourOre				=	"SVM_10_ITookYourOre"					;//Po¿yczê sobie trochê twojej rudy!
	ShitNoOre					=	"SVM_10_ShitNoOre"						;//Cholera, nawet nie masz rudy!
	HandsOff					=	"SVM_10_HandsOff"						;//£apy przy sobie, szkodniku!
	GetOutOfHere				=	"SVM_10_GetOutOfHere"					;//Wynoœ siê st¹d!
	YouViolatedForbiddenTerritory=	"SVM_10_YouViolatedForbiddenTerritory"	;//Hej! Sk¹d siê tu wzi¹³eœ?
	YouWannaFoolMe				=	"SVM_10_YouWannaFoolMe"					;//Myœlisz, ¿e jestem taki g³upi?!
	WhatsThisSupposedToBe		=	"SVM_10_WhatsThisSupposedToBe"			;//Hej, ty! Dlaczego tak siê skradasz?
	WhyAreYouInHere				=	"SVM_10_WhyYouAreInHere"				;//Wynoœ siê st¹d, albo zawo³am stra¿!
	WhatDidYouInThere			=	"SVM_10_WhatDidYouInThere"				;//Czego tu szuka³eœ?
	WiseMove					=	"SVM_10_WiseMove"						;//Twoje szczêœcie.
	IntruderAlert				= 	"SVM_10_IntruderAlert"					;//ALARM! INTRUZ!
	BehindYou					=	"SVM_10_BehindYou"						;//Za tob¹!
	TheresAFight				=	"SVM_10_TheresAFight"					;//O! Bójka!
	HeyHeyHey					=	"SVM_10_HeyHeyHey"						;//Mocniej!
	CheerFight					=	"SVM_10_CheerFight"						;//Nie oszczêdzaj go!
	CheerFriend					=	"SVM_10_CheerFriend"					;//Wykoñcz go!
	Ooh							=	"SVM_10_Ooh"							;//Nie daj sobie w kaszê dmuchaæ!
	YeahWellDone				=	"SVM_10_YeahWellDone"					;//Przy³ó¿ mu raz a dobrze!
	RunCoward					=	"SVM_10_RunCoward"						;//Wracaj, tchórzu!
	HeDefeatedHim				=	"SVM_10_HeDefeatedHim"					;//Wystarczy³o dmuchn¹æ, i goœæ sam by siê przewróci³.
	HeDeservedIt				=	"SVM_10_HeDeservedIt"					;//Nale¿a³o mu siê!
	HeKilledHim					=	"SVM_10_HeKilledHim"					;//Ju¿ nie ¿yjesz! To ciê oduczy zabijania niewinnych ludzi!
	ItWasAGoodFight				=	"SVM_10_ItWasAGoodFight"				;//Da³eœ mu nauczkê, nie ma co!
	FriendlyGreetings			=	"SVM_10_FriendlyGreetings"				;//Witaj.
	ThereHeIs					= 	"SVM_10_ThereHeIs"						;//Jest tam!
	NoLearnNoPoints				= 	"SVM_10_NoLearnNoPoints"				;//Nie mogê ciê niczego nauczyæ. Brak ci doœwiadczenia.
	NoLearnOverMax				= 	"SVM_10_NoLearnOverMax"					;//Umiesz ju¿ wszystko. Spróbuj zaj¹æ siê czymœ innym.
	NoLearnYouAlreadyKnow		=	"SVM_10_NoLearnYouAlreadyKnow"			;//Musisz siê jeszcze wiele nauczyæ zanim zostaniesz Mistrzem!
	NoLearnYoureBetter			=	"SVM_10_NoLearnYoureBetter"				;//Jesteœ ju¿ lepszy!
	HeyYou						=	"SVM_10_HeyYou"							;//Hej, ty!
	NotNow						=	"SVM_10_NotNow"							;//Nie teraz!
	WhatDoYouWant				=	"SVM_10_WhatDoYouWant"					;//Czego chcesz?
	ISaidWhatDoYouWant			=	"SVM_10_ISaidWhatDoYouWant"				;//Jak mogê ci pomóc?
	MakeWay						=	"SVM_10_MakeWay"						;//Przepuœæ mnie.
	OutOfMyWay					=	"SVM_10_OutOfMyWay"						;//ZejdŸ mi z drogi!
	YouDeafOrWhat				=	"SVM_10_YouDeafOrWhat"					;//Mam ci to wbiæ do tej zakutej pa³y? Rusz siê!
	LookingForTroubleAgain		=	"SVM_10_LookingForTroubleAgain"			;//Znowu szukasz k³opotów?
	LookAway					=	"SVM_10_LookAway"						;//Mnie tu nie ma...
	OkayKeepIt					=	"SVM_10_OkayKeepIt"						;//Zatrzymaj to sobie!
	WhatsThat					=	"SVM_10_WhatsThat"						;//Co to by³o?
	ThatsMyWeapon				=	"SVM_10_ThatsMyWeapon"					;//Oddaj mi moj¹ broñ!
	GiveItToMe					=	"SVM_10_GiveItToMe"						;//Oddawaj!
	YouCanKeeptheCrap			=	"SVM_10_YouCanKeeptheCrap"				;//WeŸ to sobie. I tak tego nie potrzebujê!
	TheyKilledMyFriend			=	"SVM_10_TheyKilledMyFriend"				;//Za³atwili jednego z naszych. Jak dorwê tego, co to zrobi³...
	YouDisturbedMySlumber		=	"SVM_10_YouDisturbedMySlumber"			;//Dlaczego mnie obudzi³eœ?
	SuckerGotSome				=	"SVM_10_SuckerGotSome"					;//Hê? Dosta³eœ baty? I bardzo dobrze!
	SuckerDefeatedEBr			=	"SVM_10_SuckerDefeatedEBr"				;//Powali³eœ jednego z Magnatów!
	YouDefeatedMyComrade		=	"SVM_10_YouDefeatedMyComrade"			;//Powali³eœ mojego przyjaciela!
	YouStoleFromMe				=	"SVM_10_YouStoleFromMe"					;//Nigdy wiêcej tego nie próbuj, z³odzieju!
	YouStoleFromUs				=	"SVM_10_YouStoleFromUs"					;//Masz kilka rzeczy, które nale¿¹ do nas. Teraz je nam grzecznie oddasz.
	YouKilledMyFriend			=	"SVM_10_YouKilledMyFriend"				;//Masz na sumieniu jednego z naszych! Jeszcze jeden taki wybryk i bêdziesz gryz³ ziemiê!
	GetThingsRight				=	"SVM_10_GetThingsRight"					;//Nie ³atwo bêdzie to teraz odkrêciæ!
	YouDefeatedMeWell			=	"SVM_10_YouDefeatedMeWell"				;//Gratulujê! Wygra³eœ! To by³a piêkna walka.
	Smalltalk01					=	"SVM_10_Smalltalk01"					;// ... jeœli myœlisz, ¿e ...
	Smalltalk02					=	"SVM_10_Smalltalk02"					;// ... mo¿e ...
	Smalltalk03					=	"SVM_10_Smalltalk03"					;// ... to nie by³o zbyt m¹dre ...
	Smalltalk04					=	"SVM_10_Smalltalk04"					;// ... lepiej siê do tego nie mieszaæ ...
	Smalltalk05					=	"SVM_10_Smalltalk05"					;// ... to nie mój problem ...
	Smalltalk06					=	"SVM_10_Smalltalk06"					;// ... od razu wiedzia³em, ¿e bêd¹ k³opoty ...
	Smalltalk07					=	"SVM_10_Smalltalk07"					;// ... tylko zachowaj to dla siebie. Inni nie powinni wiedzieæ ...
	Smalltalk08					=	"SVM_10_Smalltalk08"					;// ... to siê ju¿ wiêcej nie powtórzy ...
	Smalltalk09					=	"SVM_10_Smalltalk09"					;// ... w tej historii musi byæ jednak ziarno prawdy ...
	Smalltalk10					=	"SVM_10_Smalltalk10"					;// ... musisz uwa¿aæ na to, co mówisz przy obcych ...
	Smalltalk11					=	"SVM_10_Smalltalk11"					;// ... tak d³ugo, jak mnie to nie dotyczy ...
	Smalltalk12					=	"SVM_10_Smalltalk12"					;// ... nie powinieneœ wierzyæ we wszystko ...
	Smalltalk13					=	"SVM_10_Smalltalk13"					;// ... nie chcia³bym byæ teraz w jego skórze ...
	Smalltalk14					=	"SVM_10_Smalltalk14"					;// ... zawsze to samo ...
	Smalltalk15					=	"SVM_10_Smalltalk15"					;// ... niektórzy nigdy siê nie naucz¹ ...
	Smalltalk16					=	"SVM_10_Smalltalk16"					;// ... kiedyœ takie sprawy za³atwia³o siê inaczej ...
	Smalltalk17					=	"SVM_10_Smalltalk17"					;// ... ludzie zawsze gadaj¹ ...
	Smalltalk18					=	"SVM_10_Smalltalk18"					;// ... mam ju¿ doœæ tej paplaniny ...
	Smalltalk19					=	"SVM_10_Smalltalk19"					;// ... w dzisiejszych czasach na nikim nie mo¿na polegaæ, ot co! ...
	Smalltalk20					=	"SVM_10_Smalltalk20"					;// ... to siê chyba nigdy nie zmieni ...
	Smalltalk21					=	"SVM_10_Smalltalk21"					;// ... pewnie masz racjê ...
	Smalltalk22					=	"SVM_10_Smalltalk22"					;// ... czekaj. Lepiej siê w nic nie pakowaæ ...
	Smalltalk23					=	"SVM_10_Smalltalk23"					;// ... myœla³em, ¿e to siê skoñczy³o ju¿ dawno temu ...
	Smalltalk24					=	"SVM_10_Smalltalk24"					;// ... pogadajmy lepiej o czymœ innym ...
	FinalSmalltalkFear01 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_01_10"; //Spokojnie.
	FinalSmalltalkFear02 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_03_10"; //Musimy je opuœciæ.
	FinalSmalltalkFear03 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_05_10"; //Wszystko idzie zgodnie z planem.
	FinalSmalltalkFear04 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_07_10"; //Tak trzeba.
	FinalSmalltalkFear05 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_09_10"; //Nie przesadzaj.
	FinalSmalltalkFear06 = "DIA_RIGGER_FINAL_SMALLTALK_FEAR_11_10"; //Po prostu mnie pos³uchaj.
	FinalSmalltalkGreed01 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_01_10"; //Uspokój siê!
	FinalSmalltalkGreed02 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_03_10"; //Dostaniesz swoje.
	FinalSmalltalkGreed03 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_05_10"; //Nie przeginaj.
	FinalSmalltalkGreed04 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_07_10"; //Najpierw robota.
	FinalSmalltalkGreed05 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_09_10"; //Oszala³eœ!
	FinalSmalltalkGreed06 = "DIA_RIGGER_FINAL_SMALLTALK_GREED_11_10"; //Zamilcz.
};



//////////////////////////////////////////
instance SVM_11	(C_SVM)				//Profi				Ruhig, abgezockt, Vernünftig aberknallhart
{
};


instance SVM_12	(C_SVM)		//Bazaar-Händler		Nach außen freundlich,jovial,Innen hinterhältig, raffgierig
{
	Smalltalk01					=	"SVM_12_Smalltalk01"					;// ... jeœli myœlisz, ¿e ...
	Smalltalk02					=	"SVM_12_Smalltalk02"					;// ... mo¿e ...
	Smalltalk03					=	"SVM_12_Smalltalk03"					;// ... to nie by³o zbyt m¹dre ...
	Smalltalk04					=	"SVM_12_Smalltalk04"					;// ... lepiej siê do tego nie mieszaæ ...
	Smalltalk05					=	"SVM_12_Smalltalk05"					;// ... to nie mój problem ...
	Smalltalk06					=	"SVM_12_Smalltalk06"					;// ... od razu wiedzia³em, ¿e bêd¹ k³opoty ...
	Smalltalk07					=	"SVM_12_Smalltalk07"					;// ... tylko zachowaj to dla siebie. Inni nie powinni wiedzieæ ...
	Smalltalk08					=	"SVM_12_Smalltalk08"					;// ... to siê ju¿ wiêcej nie powtórzy ...
	Smalltalk09					=	"SVM_12_Smalltalk09"					;// ... w tej historii musi byæ jednak ziarno prawdy ...
	Smalltalk10					=	"SVM_12_Smalltalk10"					;// ... musisz uwa¿aæ na to, co mówisz przy obcych ...
	Smalltalk11					=	"SVM_12_Smalltalk11"					;// ... tak d³ugo, jak mnie to nie dotyczy ...
	Smalltalk12					=	"SVM_12_Smalltalk12"					;// ... nie powinieneœ wierzyæ we wszystko ...
	Smalltalk13					=	"SVM_12_Smalltalk13"					;// ... nie chcia³bym byæ teraz w jego skórze ...
	Smalltalk14					=	"SVM_12_Smalltalk14"					;// ... zawsze to samo ...
	Smalltalk15					=	"SVM_12_Smalltalk15"					;// ... niektórzy nigdy siê nie naucz¹ ...
	Smalltalk16					=	"SVM_12_Smalltalk16"					;// ... kiedyœ takie sprawy za³atwia³o siê inaczej ...
	Smalltalk17					=	"SVM_12_Smalltalk17"					;// ... ludzie zawsze gadaj¹ ...
	Smalltalk18					=	"SVM_12_Smalltalk18"					;// ... mam ju¿ doœæ tej paplaniny ...
	Smalltalk19					=	"SVM_12_Smalltalk19"					;// ... w dzisiejszych czasach na nikim nie mo¿na polegaæ, ot co! ...
	Smalltalk20					=	"SVM_12_Smalltalk20"					;// ... to siê chyba nigdy nie zmieni ...
	Smalltalk21					=	"SVM_12_Smalltalk21"					;// ... pewnie masz racjê ...
	Smalltalk22					=	"SVM_12_Smalltalk22"					;// ... czekaj. Lepiej siê w nic nie pakowaæ ...
	Smalltalk23					=	"SVM_12_Smalltalk23"					;// ... myœla³em, ¿e to siê skoñczy³o ju¿ dawno temu ...
	Smalltalk24					=	"SVM_12_Smalltalk24"					;// ... pogadajmy lepiej o czymœ innym ...
};


instance SVM_13	(C_SVM)					// Fanatiker	Agressiv, übereifrig, Ähnlich wie Stimme7Freak,	aber klarer, Ruhm-und-Ehre-Typ,	Nov: Glauben an	Y´berion blind,	Mitläufer
{
};



//////////////////////////////////////////
instance SVM_14	(C_SVM)				// Xardas(DMB),Corristo,Erzähler	alt	arrogant, gebildet
{
};


//////////////////////////////////////////
INSTANCE SVM_15	(C_SVM)		//	PLAYER	trocken,ernst
{
	SC_HeyTurnAround		= 	"SVM_15_SC_HeyTurnAround"			;//Hej, ty!
	SC_HeyWaitASecond		= 	"SVM_15_SC_HeyWaitASecond"			;//Czekaj no!

	SectGreetings			=	"SVM_15_SectGreetings"				;//ZbudŸ siê!
	ALGreetings				=	"SVM_15_ALGreetings"				;//Za Gomeza!
	MageGreetings			=	"SVM_15_MageGreetings"				;//Witaj!
	FriendlyGreetings		=	"SVM_15_FriendlyGreetings"			;//Czeœæ!
	Aargh_1					=	"SVM_15_Aargh_1"					;//Aargh
	Aargh_2					=	"SVM_15_Aargh_2"					;//Aargh
	Aargh_3					=	"SVM_15_Aargh_3"					;//Aargh
	Dead					=	"SVM_15_Dead"						;//Aaarg!
	DoesntWork				= 	"SVM_15_DoesntWork"					;//Nie dzia³a.
	PickBroke				= 	"SVM_15_PickBroke"					;// Hm, zepsuty.
	NeedKey					= 	"SVM_15_NeedKey"					;// Bêdê potrzebowa³ klucza...
	NoMorePicks				= 	"SVM_15_NoMorePicks"				;// Nie mam ju¿ ¿adnych uniwersalnych kluczy...
	InvFull					= 	"SVM_15_InvFull"					;// Wiêcej nie dam rady unieœæ.

	Kurwa					=	"DIA_HERO_ROPE_BRIDGE_EARTHQUAKE_00_15"	;//Cholera!

	HeroCampObserve = "DIA_HERO_CAMP_OBSERVE_00_15"; //Mo¿na siê zatrzymaæ pod tamt¹ wiat¹.
	HeroCampBenchWait = "DIA_HERO_CAMP_BENCH_WAIT_00_15"; //Niez³e miejsce na obóz. Mo¿e usi¹dê i poczekam na resztê?
	HeroStartsRaining = "DIA_HERO_STARTS_RAINING_00_15"; // Pogoda siê psuje. Mam nadziejê, ¿e reszta dotar³a ju¿ do obozu.
	HeroBarnPlanksFound = "DIA_HERO_BARN_PLANKS_FOUND_00_15"; //Beczki i skrzynie. Bêd¹ z tego deski.
	HeroObserveRopeBridge = "DIA_HERO_OBSERVE_ROPE_BRIDGE_00_15"; //No proszê, przegapi³em ca³¹ zabawê.
	HeroCapeGrottoPlanksFoundKnown = "DIA_HERO_CAPE_GROTTO_PLANKS_FOUND_00_15"; //To naprawdê kryjówka pirata! I s¹ tu deski.
	HeroCapeGrottoPlanksFoundUnknown = "DIA_HERO_CAPE_GROTTO_PLANKS_FOUND_01_15"; //S¹ tu deski. Ciekawe, czyja to kryjówka?
	HeroChainBetterGoDown = "DIA_BARON_CHAIN_BETTER_GO_DOWN_00_15"; //Lepiej sprawdzê, co jest na dole!
	HeroShipDescentCaveSlope = "DIA_RIGGER_SHIP_DESCENT_CAVE_SLOPE_00_15"; //Ciê¿ko bêdzie siê têdy wdrapaæ z powrotem.
};

//////////////////////////////////////////
INSTANCE SVM_16	(C_SVM)				// Stimmbeschreibung	:		Babes halt!!!!!
{
};

//////////////////////////////////////////
INSTANCE SVM_17	(C_SVM)							//Ork-Stimme (alle SVMs werden auf wenige guturalen, unverständlichen Laute umgeleitet)
												//Die Dialoge mit dem verbannten Ork-Shamanen im Kastell und dem Ork-Sklaven in der Freien Mine laufen auch
												//über Stimme 17, sind aber in halbwegsverständlichem orkisch-deutsch
												//Das hier überall vergebene SVM_17_OrcSound01 wird noch durch 9 weitere Variationen ergänzt

// FIXME: mehr Varianten!?
{
};



// ***********************
// 		Maximale SVMs
// ***********************

CONST INT SVM_MODULES =	18;




