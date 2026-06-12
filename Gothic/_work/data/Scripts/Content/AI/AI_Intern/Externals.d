// *** Phoenix Externals  ***


// *******************************************************************************************
// *** PRINT                                         ***
// *******************************************************************************************

FUNC VOID Print 				( VAR STRING s0 ) { };
// Output command that writes text into the game (like OutputunitTexts)
FUNC VOID PrintMulti 			( VAR STRING s0, VAR STRING s1, VAR STRING s2, VAR STRING s3, VAR STRING s4 ) { };
// Print command that selects one of the specified strings and writes it to the screen
FUNC VOID PrintDebug			(VAR STRING s)	 { };
// Print output that is only output in the Spy/logfile when debug mode (Alt+D) is enabled
func void IntroduceChapter (var string chapterTitle, var string chapterText, var string chapterTexture, var string chapterSound, var int waitTime) { };
func VOID PrintScreen           (var INT dialogNr, VAR STRING msg, VAR INT posx, VAR INT posy, VAR STRING font, VAR INT timeSec) { };
// Outputs the text 'msg' on the screen using the font 'font'.
// The position is a number between 0 and 99 for each coordinate and specifies the percentage position.
// The origin is at the top left (i.e. 0% X and 0% Y)

// *******************************************************************************************
// *** MISC                                       ***
// *******************************************************************************************

FUNC INT 	Hlp_Random 			( VAR INT n0 ) { return 0; };
// generates a random value (where n0 is the upper limit: [0..n0-1]) return value integer 
FUNC INT    Hlp_StrCmp			(VAR STRING s1, VAR STRING s2) { return 0; };
// Helper function to compare two strings with each other; returns one if they are equal
FUNC INT  	Hlp_IsValidNpc			(VAR C_NPC self)					{ return 0; };
// Check if NPC instance is valid and initialized. True/False
FUNC INT  	Hlp_IsValidItem			(VAR C_ITEM item)					{ return 0; };
// Check if item instance is valid and initialized. True/False
// -------------------------------------------------------------------------------------------
FUNC INT 	Hlp_IsItem 				(VAR C_Item item, VAR INT instanceName)
// Checks whether the item 'item' has the instance name 'instanceName'. If you want to test, for example,
// whether the global variable item is arrows (ItMuArrow), you call Hlp_IsItem(item,ItMuArrow).
// Returns TRUE if equal, otherwise FALSE.
FUNC C_NPC 	Hlp_GetNpc				(VAR INT instanceName) { };
// Determine an NPC via the instance name. This can be assigned to a variable and is thus specifically available
FUNC INT 	Hlp_GetInstanceID 		( VAR C_NPC npc ) { return 0; };
// returns the internal ID (not the Var from the instance) in order to be able to compare other with self, for example (integer comparison)
FUNC INT 	Hlp_GetInstanceID 		( VAR C_ITEM item ) { return 0; };
// returns the internal ID (not the Var from the instance) in order to be able to compare two items with each other (integer comparison)
// *******************************************************************************************
// *** WAIT / TIME                                    ***
// *******************************************************************************************

FUNC VOID 	AI_Wait 			( VAR C_NPC n0, VAR float n1 ) { };
// Character is placed in a wait state for n1 seconds, 
// i.e. he does nothing, but hits etc. (passive perception) are registered

FUNC INT	Npc_GetStateTime		(VAR C_NPC self) { return 0; };
// Returns the number of seconds the NPC has been in the "loop" of this state.
FUNC VOID	Npc_SetStateTime		(VAR C_NPC self, VAR INT seconds) { };
// _Sets_ the number of seconds the NPC is in the "loop" of this state. 
//--> This can then be queried via Npc_GetStateTime.

FUNC INT	Wld_GetDay			() {};
// Returns the current day (counter), where the start day (game start) = 0.
FUNC INT    Wld_IsTime			(VAR INT hour1, VAR INT min1, VAR INT hour2, VAR INT min2) { return 0; };
// Returns "1" if the current world time is between the two specified times (from - to)



// *******************************************************************************************
// *** NPC CONTROL                                   ***
// *******************************************************************************************

// --------------------------------------- INSERT NPC -------------------------------------
FUNC VOID 	Wld_InsertNpc				(VAR INT npcInstance, VAR STRING spawnPoint) 		{ };
// Insert NPC into the world. Where spawnPoint can be either a WP or an FP.
func void 	Wld_InsertNpcAndRespawn (VAR INT instance, VAR STRING spawnPoint, VAR FLOAT spawnDelay)
// Insert NPC into the world. Where spawnPoint can be either a WP or an FP. If this NPC dies,
// a new NPC is created at the spawnPoint after "spawnDelay" seconds.

// ------------------------------------- PLAY ANIMATIONS ---------------------------------

FUNC VOID 	AI_PlayAni 				(var C_NPC n0, VAR STRING s0 ) { };
// NPC instance plays the specified animation
FUNC VOID	AI_StandUp				(VAR C_NPC self) {};
// - If the NPC is in an animation state, the matching backward transition is played.
// - If the NPC is currently using a MOBSI, he pops into standing.	
func void	AI_StandUpQuick 		(VAR C_NPC self)
// Like AI_StandUp(), but no backward transitions are played; instead, it immediately
// "pops" into the basic state. Important for very urgent situations!
FUNC VOID 	AI_Quicklook			(VAR C_NPC self, VAR C_NPC other) { };
// Look at NPC briefly (2 sec) (only the head moves)
FUNC VOID 	AI_LookAt				(VAR C_NPC self, VAR STRING name) { };
// Look at a waypoint (specify waypoint name) or another object (specify vob name)
FUNC VOID 	AI_LookAtNpc			(VAR C_NPC self, VAR C_NPC other) { };
// Look at an NPC
FUNC VOID 	AI_StopLookAt			(VAR C_NPC self) { };
// Look straight ahead again
FUNC VOID 	AI_PointAt				(VAR C_NPC self, VAR STRING name) { };
// Point at a waypoint (specify waypoint name) or another object (specify vob name)
FUNC VOID 	AI_PointAtNpc			(VAR C_NPC self, VAR C_NPC other) { };
// Point at an NPC
FUNC VOID 	AI_StopPointAt			(VAR C_NPC self) { };
// Stop pointing at something

// ------------------------------------- NPC TAKES / PUTS AWAY -------------------------------
FUNC VOID 	AI_TakeItem				(VAR C_NPC self, VAR C_ITEM item) {};
// the NPC picks up the global item instance with this function 
FUNC VOID	AI_DropItem				(VAR C_NPC self, VAR INT itemid) {};
// Item(itemid) is dropped onto the ground

// ------------------------------------------- USE ITEM -------------------------------------
FUNC VOID 	AI_UseItem				(VAR C_NPC self, VAR INT itemInstance) { };
// Use item until the end
FUNC VOID 	AI_UseItemToState		(VAR C_NPC self, VAR INT itemInstance, VAR INT state) 	{ };
// Use item up to the specified state

// ---------------------------------------- NPC USES MOB ---------------------------------

FUNC INT	AI_UseMob				(VAR C_NPC self, VAR STRING schemeName, VAR INT targetState) { return 0; };
// Use MOB with the specified scheme name up to the state "targetState". If this function is called
// and the specified 'targetState' already exists, the NPC still walks to the MOB but then does nothing
FUNC INT  	Wld_IsMobAvailable		(VAR C_NPC self, VAR STRING schemeName) {};
// Looks for a MOBSI within a 10m radius and returns TRUE if found. MOB is only returned if it is not occupied.
func int	Wld_GetMobState			(var C_NPC self, var string schemeName );
// Returns the state of the nearest MOB with 'schemeName', or '-1' if no such MOB was found 

// -------------------------------------------- MOVEMENT ----------------------------------------

FUNC VOID 	AI_SetWalkmode 			(VAR C_NPC n, VAR INT n0 ) { };
// specifies which walkmode (Run etc.) the character uses to walk through the level
//NPC_RUN			: Running
//NPC_WALK			: Walking
//NPC_SNEAK			: Sneaking
//NPC_RUN_WEAPON	: Running with drawn weapon
//NPC_WALK_WEAPON	: Walking with drawn weapon
//NPC_SNEAK_WEAPON	: Sneaking with drawn weapon
// -------------------------------------------------------------------------------------------
FUNC VOID 	AI_GotoWP 				(VAR C_NPC n0, VAR STRING s0 ) { };
// NPC instance walks to the specified waypoint name
FUNC VOID 	AI_GotoFP				(VAR C_NPC self, VAR STRING fpName) {};
// Looks for a freepoint within a 20m radius of the NPC, moves there, and aligns itself accordingly.
// Search criterion same as Wld_IsFPAvailable()
FUNC VOID AI_GotoNextFP 			(var C_NPC self, VAR STRING fpName ) { };
// like AI_GotoFP() but search criterion same as Wld_IsNextFPAvailable()
FUNC VOID 	AI_GotoNpc				(VAR C_NPC self, VAR C_NPC other) {};
// "self" goes to "other"
FUNC VOID 	AI_GotoItem				(VAR C_NPC self, VAR C_ITEM item) {};
// "self" goes to "item"
FUNC VOID 	AI_GotoSound 			(VAR C_NPC n0 ) { };
// NPC walks to the sound
func void AI_Teleport				(var C_NPC self, var string waypoint);
// teleports the NPC to the specified location

// -------------------------------------------------------------------------------------------
FUNC STRING Npc_GetNearestWP		(VAR C_NPC self) { return ""; };
// returns the name of the nearest waypoint
FUNC string	Npc_GetNextWP			(VAR C_NPC self) {return ""; };
// Returns the second closest WP from the NPC
// -------------------------------------------------------------------------------------------
FUNC INT  Wld_IsFPAvailable			(VAR C_NPC self, VAR STRING fpName) {};
// Looks for a freepoint within a 20m radius of the NPC and returns TRUE if available and free ('self' does not count as a blocker!) and visible 
func int  Wld_IsNextFPAvailable     (var C_NPC self, VAR STRING fpName)
// like Wld_IsFPAvailable(), but the closest one is always taken and 'self' counts as a blocker!
FUNC INT  Npc_IsOnFP				(VAR C_NPC self, VAR STRING name)
// Query whether the NPC is standing on a freepoint with name as a substring
FUNC INT  Npc_IsWayBlocked			(VAR C_NPC self) {};
// Returns "1" if the NPC's path is blocked by an obstacle.

// -------------------------------- ROTATE / ALIGN -------------------------------------

FUNC VOID 	AI_TurnToNpc 			(VAR C_NPC n0, VAR C_NPC n1 ) { };
// turn towards the specified (second) NPC
FUNC VOID 	AI_TurnAway 			(VAR C_NPC n0, VAR C_NPC n1 ) { };
// The NPC "self" turns his back to the NPC "other".
FUNC VOID	AI_WhirlAround			(VAR C_NPC self, VAR C_NPC other) {};
// fast turn to other
FUNC VOID 	AI_TurnToSound			(VAR C_NPC self) { };
// Character turns to the sound source
FUNC VOID   AI_AlignToWP			(VAR C_NPC self) { };
// aligns the NPC at the waypoint (arrow direction set in Spacer)
FUNC VOID 	AI_Dodge 				(var C_NPC npc ) { };
// The NPC dodges back a bit

// ----------------------------------- OVERLAY-MDS -------------------------------------------

FUNC VOID 	Mdl_ApplyOverlayMds 	(var C_NPC n0, VAR STRING s1 ) { };
// with this command, animations are started on a higher layer 
// (e.g. the zombie has an overlay over the normal human animations)
FUNC VOID 	Mdl_RemoveOverlayMDS	(VAR C_NPC self, VAR STRING overlayName) {};
// Remove an overlay MDS
func VOID	Mdl_ApplyOverlayMDSTimed	(VAR C_NPC self, VAR STRING overlayname, VAR FLOAT timeTicks );
// Overlay MDS is started and automatically turned off after the specified time

// ----------------------------------- RANDOM-ANIS -------------------------------------------

FUNC VOID 	Mdl_ApplyRandomAni 		(VAR C_NPC n0, VAR STRING s1, VAR STRING s2 ) { };
// Inserts random animations (scratching head, grabbing balls etc. (s2)) for specific animation states (s1)
FUNC VOID 	Mdl_ApplyRandomAniFreq 	(VAR C_NPC n0, VAR STRING s1, VAR FLOAT f2 ) { };
// this can determine the frequency of how often the random anis declared for the animation state (s1) are played

// ----------------------------------- FACE-ANIS ----------------------------------------------

FUNC VOID	Mdl_StartFaceAni	(VAR C_NPC self, VAR STRING name, VAR FLOAT intensity, VAR FLOAT holdTime) {};
// Start face animation // intensity 1 = 100% // holdTime -1 = forever
FUNC VOID	Mdl_ApplyRandomFaceAni	(VAR C_NPC self, VAR STRING name, VAR FLOAT timeMin, VAR FLOAT timeMinVar, VAR FLOAT timeMax, VAR FLOAT timeMaxVar, VAR FLOAT probMin) {};
// Start random face animation
// Mdl_ApplyRandomFaceAni ( self, ANINAME, minTime, minTimeVar, maxTime, maxTimeVar, probMin)
// minTime  = Minimum time before ani starts (in seconds)
// maxTime  = Maximum time before ani starts (in seconds)
// minTimeVar = Deviation from minTime (in seconds)
// maxTimeVar = Deviation from maxTime (in seconds)
// probMin  = Probability [0..1] whether the upper or lower limit of the deviation is used

// --------------------------------------- BODYSTATES ----------------------------------------

FUNC INT  	Npc_GetBodyState			(VAR C_NPC self)					{ return 0; };
// Determine BodyState (returns BS_ constants)
// !!! CAUTION !!!: This function returns the bodystate with all possible
// OR-ed modifiers like "burning". Better use 'C_BodyStateContains(self,bodystate)'
FUNC INT 	Npc_HasBodyFlag				(VAR C_NPC self, VAR INT bodyFlag) 			{};
// Returns >0 if BodyFlag is set.
func VOID AI_PlayAniBS ( VAR C_NPC npc, VAR STRING aniname, VAR INT bodystate ) { };
// When playing an ani with this command, a bodystate can be registered

// *******************************************************************************************
// *** COMBAT                                        ***
// *******************************************************************************************

// --------------------------------------- COMBAT MODE ----------------------------------------

FUNC VOID 	Npc_SetToFistMode 		(VAR C_NPC self ) { };
// Sets the NPC to fist fight mode at start (e.g. monster)
FUNC VOID 	Npc_SetToFightMode 		(VAR C_NPC self, VAR INT weapon ) { };
// Sets the NPC to the combat mode corresponding to the weapon at start (weapon is generated)
FUNC INT	Npc_IsInFightMode		(VAR C_NPC self, VAR INT fmode)	  { return 0; };
// returns one if the character is in the specified fightmode (e.g. FMODE_MAGIC)

// ----------------------------------------- WEAPONS -----------------------------------------

FUNC VOID 	AI_DrawWeapon 				(VAR C_NPC n0 ) { };
// Equipped weapon is drawn
FUNC VOID 	AI_ReadyMeleeWeapon			(VAR C_NPC self) {};
// Draw equipped melee weapon
FUNC VOID 	AI_ReadyRangedWeapon		(var C_NPC self) {};
// Draw equipped ranged weapon
FUNC VOID 	AI_RemoveWeapon 			(VAR C_NPC n0 ) { };
// Drawn weapon is sheathed
// -------------------------------------------------------------------------------------------
FUNC C_Item Npc_GetReadiedWeapon		(VAR C_NPC n0 ) { };
// Returns the drawn weapon of the NPC.
// -------------------------------------------------------------------------------------------
FUNC INT  	Npc_HasReadiedWeapon		(VAR C_NPC self) { return 0; };
// returns one if the weapon is already in hand
FUNC INT  	Npc_HasReadiedMeleeWeapon 	(VAR C_NPC self) { return 0; };
// Melee weapon in hand
FUNC INT  	Npc_HasReadiedRangedWeapon	(VAR C_NPC self) { return 0; };
// Ranged weapon in hand
FUNC INT	Npc_HasRangedWeaponWithAmmo	(VAR C_NPC npc)
// Returns TRUE if 'npc' has any ranged weapon in inventory or in hand AND
// matching ammo is also available. Otherwise FALSE.

// ----------------------------------------- ATTACK -----------------------------------------
FUNC INT  	Npc_GetTarget				(VAR C_NPC self)
// Fills 'other' with the current target. The current target is stored internally, set
// by Npc_SetTarget() or Npc_GetNextTarget().
// - return:	current target stored       -> TRUE
//				no target stored            -> FALSE
FUNC INT 	Npc_GetNextTarget 			(var C_NPC self ) 
// Active search for an enemy. If an enemy is found, it is taken as the internal target
// and written into 'other'; if no enemy was found, the internal target
// is cleared and 'other' is made invalid.
// Criteria:	1. set enemy who is not dead/unconscious is taken...
//				2. ...then the next best NPC to whom 'self' is HOSTILE (also neither dead nor unconscious)
// - return:	new target found    -> TRUE
//				no target found     -> FALSE
// CAUTION:	Based on the most recent VOB list created by active perceptions or by
//				Npc_PerceiveAll(). If this function is used in a state without active
//				perceptions, an Npc_PerceiveAll() must be called beforehand
FUNC INT 	Npc_IsNextTargetAvailable 	(var C_NPC self )
// Searches for a new target exactly like Npc_GetNextTarget, but overrides neither
// the internal target nor 'other'
// - return:	new target found    -> TRUE
//				no target found     -> FALSE
// CAUTION:	Based on the most recent VOB list created by active perceptions or by
//				Npc_PerceiveAll(). If this function is used in a state without active
//				perceptions, an Npc_PerceiveAll() must be called beforehand
FUNC VOID 	Npc_SetTarget 				(var C_NPC self, VAR C_NPC other )
// Gives the NPC 'self' the internal target 'other'. --> Only if 'other' is also fetched via GetTarget is it available, since internal variables that do not exist in the scripts are used here
FUNC VOID 	AI_Attack					(VAR C_NPC self)
// Starts combat AI (should be in the ZS_Attack loop)
// The internal target set with Npc_SetTarget() or Npc_GetNextTarget() is used.
FUNC VOID 	AI_FinishingMove 			(var C_NPC self, VAR C_NPC other )
// Executes the logical finishing move including animations from within the scripts
func void	AI_Defend					(var C_NPC self)
// The command is implemented as an overlay message. This means that it remains active alongside other
// messages. It only ends when the NPC has performed a parry (triggered by the attack of
// another NPC).

func void	AI_Flee						(var C_NPC self) {};
// The command, like AI_Attack(), must be called regularly in the ZS loop and requires that
// an enemy was previously set with Npc_SetTarget( self, <var c_npc enemy> ) from whom the NPC should flee.
func void  	AI_AimAt					(VAR C_NPC attacker, VAR C_NPC target )	{};
// NPC aims at target NPC with a ranged weapon
func void 	AI_ShootAt					(VAR C_NPC attacker, VAR C_NPC target )	{ };
// NPC fires a ranged weapon at target NPC
func void	AI_StopAim					(VAR C_NPC attacker )	{ };
// NPC ends previously started aiming with a ranged weapon.
// ------------------------------------- OTHER CHECKS ------------------------------------

func INT  	Npc_AreWeStronger			(VAR C_NPC self, VAR C_NPC other)			{ return 0; };
// determines the stronger NPC, 
// If the sum of the levels of all NPCs (human, monster) that are hostile to me and friendly to <other>
// is MORE THAN TWICE AS HIGH (x > 2*y) as the sum of the levels of all people who are friendly to me and
// hostile to <other>, then NO,
// otherwise YES (= we ARE stronger, not really, but fleeing from double the enemy strength is early enough, otherwise
// the guys won't get out of the race anymore)
// Note:
// 1) Monsters can be hostile to both humans --> doesn't matter, they count on both sides
// 2) Someone who is e.g. friendly to me and hostile to <other> is therefore counted twice --> ok that way
func INT	Npc_IsAiming				(VAR C_NPC self, VAR C_NPC other) { return 0; };
// returns one if the second character aims at the first (ranged weapons and spells)



// *******************************************************************************************
// *** ITEMS                                         ***
// *******************************************************************************************

// ------------------------------------ ITEMS IN THE WORLD ------------------------------------
FUNC VOID 	Wld_InsertItem				(VAR INT itemInstance, VAR STRING spawnPoint) 		{ };
// Insert item into the world either at a WP or an FP
// Caution, does not work, items are always inserted at the center of the world
FUNC VOID	AI_LookForItem				(VAR C_NPC self, VAR INT instance) {};
// gives the opportunity to search for specific items (e.g.: The Golden Sword of Destruction, if available)
func INT  	Wld_RemoveItem          	(VAR C_ITEM item)		{ };
// This removes the specified item from the world and deletes it

// ---------------------------------------- INVENTORY ----------------------------------------
FUNC VOID 	CreateInvItem 				(VAR C_NPC n0, VAR INT n1 ) { };
// gives an item to the specified instance (self or other) into the inventory
FUNC VOID 	CreateInvItems 				(VAR C_NPC n0, VAR INT n1, VAR INT n2 ) { };
// like previous function, only that multi-items (e.g.: 100 arrows) are created in the inventory
FUNC C_Item Npc_GetInvItem				(VAR C_NPC self, VAR INT itemInstance) 	{};
// Determine item instance from inventory
FUNC INT	Npc_HasItems				(VAR C_NPC n0, VAR INT itemInstance) { return 0; };
// Returns "1" if the NPC possesses the specified amount of items. -> NpcHasItem is thus obsolete
func INT  	Npc_GetInvItemBySlot    	(VAR C_NPC self, VAR INT category, VAR INT slotNr)
// This command lets you check if an item is present in a specific slot of a specific category
// if that is the case, this item is written to the global variable item
// now returns the amount if the item is stackable
// . You then do the transfer via Npc_RemoveInvItems() and Npc_CreateInvItems().
func void 	Npc_RemoveInvItem			(VAR C_NPC owner, VAR int itemInstance )	{};
// the specified item is removed from the NPC's inventory and deleted
func void	Npc_RemoveInvItems			(VAR C_NPC owner, VAR int itemInstance, VAR INT amount )	{ };
// the specified amount of multi-items is removed from the NPC's inventory and deleted

// ------------------------------------------ CHESTS ----------------------------------------- 
FUNC VOID 	Mob_CreateItems				(VAR STRING mobName, VAR INT itemInstance, VAR INT amount) {};
// Create "amount" items of instance "itemInstance" in oCMobContainer with specified vob name.
FUNC INT  	Mob_HasItems				(var STRING mobName, VAR INT itemInstance ) { return 0; };
// Return amount of items of instance "itemInstance" in oCMobContainer with specified vob name

// ------------------------------------ EQUIP / UNEQUIP --------------------------------
FUNC VOID 	EquipItem 					(VAR C_NPC n0, VAR INT n1 ) { };
// puts the specified item directly on the NPC's belt
FUNC VOID 	AI_EquipBestMeleeWeapon		(VAR C_NPC self) {};
// searches the inventory for the best melee weapon and equips it to the belt
FUNC VOID 	AI_EquipBestRangedWeapon	(VAR C_NPC self) {};
// searches the inventory for the best ranged weapon and pops it onto the back of the instance
FUNC VOID 	AI_EquipBestArmor			(VAR C_NPC self) {};
// Wonder of wonders, here the best armor available in the inventory is equipped
FUNC VOID 	AI_UnequipWeapons			(VAR C_NPC self) {};
// Unequip all weapons
FUNC VOID 	AI_UnequipArmor				(VAR C_NPC self) {};
// Unequip current armor
func void	AI_EquipArmor				(VAR C_NPC owner, VAR C_ITEM armor_from_owners_inventory )
// Equip the specified armor on the NPC "owner", this must be in his inventory.
// -------------------------------------------------------------------------------------------
FUNC C_Item Npc_GetEquippedMeleeWeapon 	(VAR C_NPC n0 ) { };
// Returns the equipped melee weapon of the NPC.
FUNC C_Item Npc_GetEquippedRangedWeapon (VAR C_NPC n0 ) { };
// Returns the equipped ranged weapon of the NPC.
FUNC C_Item Npc_GetEquippedArmor 		(VAR C_NPC n0 ) { };
// Returns the equipped armor of the NPC.
// -------------------------------------------------------------------------------------------
FUNC INT  	Npc_HasEquippedWeapon		(VAR C_NPC self) { return 0; };
// returns one if the queried instance (self or other) visibly carries a weapon
FUNC INT  	Npc_HasEquippedMeleeWeapon	(VAR C_NPC self) { return 0; };
// returns one if a melee weapon is equipped
FUNC INT  	Npc_HasEquippedRangedWeapon	(VAR C_NPC self) { return 0; };
// Ranged weapon on the back True/False
FUNC INT  	Npc_HasEquippedArmor		(VAR C_NPC self) { return 0; };
// Armor equipped True/False

// ------------------------------------------- OWNERSHIP ---------------------------------------
FUNC INT  	Npc_OwnedByNpc				(VAR C_ITEM item, VAR C_NPC npc) { return 0; };
// Returns "1" if the item belongs to the NPC (personal ownership flag)
FUNC INT  	Npc_OwnedByGuild			(VAR C_ITEM item, VAR int guild) { return 0; };
// Returns "1" if the item belongs to the specified guild (guild ownership)
FUNC INT 	Npc_IsDetectedMobOwnedByNpc	(var C_NPC user, VAR C_NPC owner ) { return 0; };
// Returns >0 if "owner" is the owner of the MOB used by "user".
// CAUTION: This function is only allowed in connection with PERC_MOVEMOB !!!
FUNC INT 	Npc_IsDetectedMobOwnedByGuild(var C_NPC user, VAR INT ownerguild ) { return 0; };
// Returns >0 if "ownerguild" is the owner of the MOB used by "user".
// CAUTION: This function is only allowed in connection with PERC_MOVEMOB !!!
// ------------------------------------------ TRADE -----------------------------------------
FUNC VOID 	Npc_GiveItem 				(VAR C_NPC n0, VAR C_ITEM n1, VAR C_NPC n2 ) { };
// The NPC "self" gives the NPC "other" the specified item "item". The item immediately moves into the other's inventory.
FUNC INT 	Npc_StartItemReactModules	(VAR C_NPC self, VAR C_NPC other, VAR C_ITEM item) { return 0; };
// Check all ItemReact modules of "self" for item "item" from giver "other" and start matching reaction function 
// returns True upon finding a module
FUNC INT  	Npc_HasOffered				(VAR C_NPC self, VAR C_NPC other, VAR INT itemInstance) { return 0; };
// Does the player offer the NPC an item via the trade module? True/False

// ---------------------------------------- MAPS & DOCS -------------------------------------
FUNC VOID 	Doc_Open					(VAR STRING picName ) {};
// Opens a document with the image "picName" as background
FUNC VOID 	Doc_Font					(VAR STRING fontName ) {};
// Uses the specified font for subsequent "Doc_Print"s.
FUNC VOID 	Doc_Print					(VAR STRING text ) {};
// Specified text is written into the current document (previously opened with Doc_Open)
FUNC VOID 	Doc_MapCoordinates			(VAR STRING levelName, VAR FLOAT gamex1, VAR FLOAT gamey1, VAR FLOAT pixelx1, VAR FLOAT pixely1, VAR FLOAT gamex2, VAR FLOAT gamey2, VAR FLOAT pixelx2, VAR FLOAT pixely2) {};
// Initialize map: levelName = Name of the level (.ZEN) from which the map shows a section 
// gamex1,gamey1 : Coordinates in the game (top-left corner of the map) 
// pixelx1,pixely1 : Pixel coordinates top-left corner // the rest: all over again for the bottom-right corner



// *******************************************************************************************
// *** DIALOGUES                                       ***
// *******************************************************************************************

FUNC VOID	AI_Output					(VAR C_NPC self, VAR C_NPC target, VAR STRING outputName) {};
// Cutscene with corresponding ID is played out
FUNC VOID	AI_OutputSVM				(VAR C_NPC self, VAR C_NPC target, VAR STRING svmname) {};
// Output command to play SVMs
FUNC VOID	AI_OutputSVM_Overlay		(VAR C_NPC self, VAR C_NPC target, VAR STRING svmname) {};
// like AI_OutputSVM, but does NOT wait with the execution of the next AI_... command until
// the SVM finishes playing. (For comments shortly before and during combat!)
FUNC VOID	AI_WaitTillEnd				(VAR C_NPC self, VAR C_NPC other) {};
// 'self' waits until 'other' has finished playing its current AI command (does not work with AI overlays though!)
// -------------------------------------------------------------------------------------------
FUNC VOID 	AI_Ask 						(VAR C_NPC self, VAR FUNC anserYes, VAR FUNC answerNo ) { };
// the specified instance (self) outputs a question and points to functions to be defined by yourself, 
// which must be present for the cases player says yes (thumbs up) and player says no (thumbs down)
FUNC VOID 	AI_AskText              	(VAR C_NPC self, VAR FUNC funcYes, VAR FUNC funcNo, VAR STRING strYes, VAR STRING strNo);
// like AI_Ask, only that in addition to the functions, strings for the answers Yes/No can also be specified
FUNC VOID 	AI_WaitForQuestion			(var C_NPC self, VAR FUNC scriptFunc) { };
// NPC waits 20 seconds, if he is spoken to by the player during this time, the specified script function is executed.
// -------------------------------------------------------------------------------------------
FUNC VOID 	Npc_SetRefuseTalk			(VAR C_NPC self, VAR INT timeSec) { };
// Set dialog refuse counter to "x" seconds
FUNC INT  	Npc_RefuseTalk				(VAR C_NPC self) { return 0; };
// Query whether dialog refuse counter is still active True/False



// *******************************************************************************************
// *** NEWS                                         ***
// *******************************************************************************************

FUNC VOID	Npc_MemoryEntry				(VAR C_NPC self, VAR INT source, VAR C_NPC offender, VAR INT newsid, VAR C_NPC victim) { };
// with this function an NPC-related news is written newsid: News ID source > 0: "gossip", otherwise "witness",
// self: NPC where news should be fed in, other: offender victim: victim
FUNC VOID	Npc_MemoryEntryGuild		(VAR C_NPC self, VAR INT source, VAR C_NPC offender, VAR INT newsid, VAR C_NPC victimguild) { };
// like MemoryEntry only that the memory is created for the entire guild
FUNC INT    Npc_HasNews					(VAR C_NPC self, VAR INT newsID, VAR C_NPC offender, VAR C_NPC victim)	{};
// Returns news number > 0 (for further references) if corresponding news exists.
// Unused parameters can be left blank with "NULL"
FUNC INT    Npc_IsNewsGossip			(VAR C_NPC self, VAR INT newsNumber) {};
// Returns >0 if news is "Gossip"
FUNC C_NPC  Npc_GetNewsWitness			(VAR C_NPC self, VAR INT newsNumber) {};
// Determine witness of the news and returns an instance of the class C_Npc
FUNC C_NPC  Npc_GetNewsVictim			(VAR C_NPC self, VAR INT newsNumber) {};
// Determine victim of the news and returns an instance of the class C_Npc
FUNC C_NPC 	Npc_GetNewsOffender 		(VAR C_NPC self, VAR INT newsNumber ) { return 0; };
// Determines offender of the news and returns an instance of the class C_Npc

// *******************************************************************************************
// *** MISSIONS                                        ***
// *******************************************************************************************

FUNC INT 	Npc_IsDead 					(VAR C_NPC n0 ) { return 0; };
// Function returns a value if dead is true
FUNC INT	Npc_KnowsInfo 				(VAR C_NPC self, VAR INT infoInstance) { return 0; };
// Returns TRUE if the specified player has already received the info once.
// CAUTION: even if permanent info has already been told to the player once, this function still returns FALSE!
FUNC INT  	Npc_CheckInfo				(VAR C_NPC npc, var int important) { return 0; };
// Checks if the NPC has valid infos for the player and starts them if necessary (return value "1").
FUNC INT  	NPC_GiveInfo				(VAR C_NPC npc, VAR INT important) { return 0; };
// Checks if the NPC has one (!) valid info for the player and starts it if necessary (return value "1").
FUNC INT  	Npc_CheckAvailableMission	(VAR C_NPC npc, VAR INT missionState, VAR INT important) { return 0; };
// Check if a current mission (AVAILABLE, RUNNING) exists with the NPC and compare the status with the specified ones. 
// If it is identical, "1" is returned.
FUNC INT  	Npc_CheckRunningMission		(VAR C_NPC npc, VAR INT important) { return 0; };
// Checks if a running mission exists between the NPC and the player and starts the corresponding script block. 
// (Return value 1: mission active)
FUNC INT  	Npc_CheckOfferMission		(VAR C_NPC npc, VAR INT important) { return 0; };
// Checks if the NPC can offer a quest to the player, if so, the offer block is started and "1" is returned.
FUNC VOID 	Mis_SetStatus				(VAR INT missionName, VAR INT newStatus ) {};
// Sets the status of a mission (related to the player) -> RUNNING, SUCCESS, FAILED etc.)
FUNC INT  	Mis_GetStatus				(VAR INT missionName ) { return 0; };
// Returns current status of a mission (related to the player) -> RUNNING, SUCCESS, FAILED etc.
FUNC INT  	Mis_OnTime					(VAR INT missionName ) { return 0; };
// Returns TRUE if the player is still within the time limit for this mission
func void	AI_StopProcessInfos			(var C_NPC npc)
// The dialogue mode is ended (multiple choice dialogue)


// *******************************************************************************************
// *** PLAYER                                          ***
// *******************************************************************************************

FUNC INT	Npc_IsPlayer				(VAR C_NPC player)			{ return 0; };
// returns one if the checked character is the player himself
FUNC INT	Wld_DetectPlayer			(VAR C_NPC self) { return 0; };
// returns one if the player is nearby
FUNC INT	Npc_HasDetectedNpc			(VAR C_NPC self, VAR C_NPC other) { return 0; };
// returns one if the player is in sensory range and detected                                     // PLAYER ???



// *******************************************************************************************
// *** DISTANCES                                       ***
// *******************************************************************************************

FUNC INT	Npc_IsNear					(VAR C_NPC self, VAR C_NPC  other)	{ return 0; };
// returns one if the checked instance is within a range of three meters to the checking instance
FUNC INT  	Npc_GetDistToNpc			(VAR C_NPC npc1, VAR C_NPC npc2) { return 0; };
// Returns distance (in cm!) between the two NPCs
FUNC INT	Npc_GetDistToWP				(VAR C_NPC self, VAR STRING wpName)
// returns the distance from the NPC 'self' to the specified waypoint in cm
FUNC INT  	Npc_GetDistToItem			(VAR C_NPC npc, VAR C_ITEM item) { return 0; };
// Returns distance (in cm!) between NPC and item
FUNC INT  	Npc_GetDistToPlayer			(VAR C_NPC npc1) { return 0; };
// Returns distance (in cm!) between the two NPCs
FUNC INT  	Snd_GetDistToSource			(VAR C_NPC self) { return 0; };
// Returns distance (in cm!) to the last logical sound



// *******************************************************************************************
// *** GUILDS / ATTITUDES / KNOWS PC                         ***
// *******************************************************************************************

FUNC INT    Npc_GetTrueGuild			(VAR C_NPC npc)  { return 0; };
// always returns!!! the true guild, thus ignoring the disguise even without rules
FUNC VOID	Npc_SetAttitude				(VAR C_NPC self, VAR INT att) { };
// sets the permanent attitude to a fixed value
FUNC VOID	Npc_SetTempAttitude			(VAR C_NPC self, VAR INT att) { };
// sets the temporary attitude to a value (att)
FUNC INT	Npc_GetAttitude				(VAR C_NPC self, VAR C_NPC other) { return 0; };
// Returns the attitude from self to other (temp. / perm. / guild)
FUNC INT  	Npc_SetTrueGuild			(var C_NPC npc, VAR INT guildID)  { };
// Sets the true guild of the NPC
FUNC VOID 	Wld_SetGuildAttitude		(var INT guild1, VAR INT attitude, VAR INT guild2) { };
// Set guild attitude anew
FUNC INT  	Wld_GetGuildAttitude		(var INT guild1, var INT guild2) { return 0; };
// Determine guild attitude
FUNC INT  	Npc_GetPermAttitude			(var C_NPC self, VAR C_NPC other) {};
// Determine the permanent attitude from "self" to "other"
FUNC VOID 	Wld_ExchangeGuildAttitudes	(VAR STRING name) 					{ };
// Exchange guild attitude table.
FUNC INT 	Npc_GetGuildAttitude 		(VAR C_NPC npc, VAR C_NPC npc ) { return 0; };
// Determines the guild attitude of two NPCs directly in contrast to Wld_GetGuildAttitude
// -------------------------------------------------------------------------------------------
FUNC VOID 	Npc_SetKnowsPlayer			(var C_NPC self, VAR C_NPC player) { };
// NPC knows PC
FUNC INT  	Npc_KnowsPlayer				(VAR C_NPC self, VAR C_NPC player) { return 0; };
// Does the NPC know the player? True/False



// *******************************************************************************************
// *** TA / ZS                                     ***
// *******************************************************************************************

// ---------------------------------------------- ZS -----------------------------------------
FUNC VOID	AI_StartState				(VAR C_NPC self, VAR FUNC what, VAR INT stateBehaviour, VAR STRING wpName) {};
// Places the NPC from within the scripts into the corresponding ZS (what), 
// stateBehaviour says: "0" - abort current state, "1" - end current state properly first (call End function).
FUNC VOID 	Npc_ClearAIQueue 			(var C_NPC self) { };
// with this, all commands are removed from the AI_Queue with immediate effect
FUNC VOID   AI_SetNpcsToState			(var C_NPC self, VAR FUNC aiStateFunc, VAR INT radius) 	{};
// Set all NPCs within a radius of x cm into the corresponding AI state
// CAUTION: This function is buggy, but is currently NOT used anyway!
// -> HANDS OFF!!! (SN)
// -------------------------------------------------------------------------------------------
FUNC INT	Npc_IsInState				(VAR C_NPC self, VAR FUNC state) { return 0; };
// Query for the current state of a character True/False
FUNC INT	Npc_WasInState				(VAR C_NPC self, VAR FUNC state) { return 0; };
// Query for the previous state of a character True/False

// ---------------------------------------------- TA -----------------------------------------
FUNC VOID	TA							(var c_npc self, var int start_h, var int stop_h, VAR func state, VAR string waypoint) { };
// A new daily routine is generated with _(state_name), see TA.d
FUNC VOID 	TA_Min						(var c_npc self, var int start_h, var int start_m, var int stop_h, var int stop_m, VAR func state, VAR string waypoint) { };
// Specify daily routine point to the minute
FUNC VOID 	AI_ContinueRoutine			(var C_NPC self) 					{ };
// Continue daily routine
// Contains Standup
// -------------------------------------------------------------------------------------------
FUNC INT	Npc_IsInRoutine				(VAR C_NPC self, VAR FUNC state) { return 0; };
// Check if the specified state is the current daily routine (TA) of the NPC. True/False
FUNC VOID 	Npc_ExchangeRoutine			(VAR C_NPC self, VAR STRING routineName ) {};
// Exchange multiple daily routines

// ------------------------------------- OBJECT TAs ------------------------------------------
FUNC VOID 	Wld_SetObjectRoutine		(var INT hour1, VAR INT min1, VAR STRING objName, VAR INT state) { };
// _One_ object with this _vob name_ is triggered
FUNC VOID 	Wld_SetMobRoutine			(var INT hour1, VAR INT min1, VAR STRING objName, VAR INT state) { };
// _All_ MOBs with this _scheme name_ are triggered.

// ------------------------------------- Overlay TAs -----------------------------------------
FUNC VOID 	Rtn_Exchange				(VAR STRING oldRoutine, VAR STRING newRoutine ) {};
// Exchange current daily routine of the NPC "self" for the specified one 
// (Name is automatically supplemented with "RTN_" at the beginning and NPC script ID at the end)
FUNC VOID 	TA_BeginOverlay				(VAR C_NPC self ) {};
// Register an overlay daily routine
FUNC VOID 	TA_EndOverlay				(VAR C_NPC self ) {};
// End an overlay daily routine 
FUNC VOID 	TA_RemoveOverlay			(VAR C_NPC self ) {};
// Remove active TA overlay



// *******************************************************************************************
// *** SCALING                                       ***
// *******************************************************************************************

FUNC VOID	Mdl_SetModelScale			(VAR C_NPC self, VAR FLOAT x, VAR FLOAT y, VAR FLOAT z) {}; 
// to scale the mesh (width, height, depth) 1 = 100%, so normal size!
func VOID 	Mdl_SetModelFatness			(var C_NPC self, VAR FLOAT fatness) 	{};
// Sets model Z scaling



// *******************************************************************************************
// *** ATTRIBUTES                                      ***
// *******************************************************************************************

FUNC VOID	Npc_ChangeAttribute			(var C_NPC self, VAR INT atr, VAR INT value) {};
// changes the value of the attribute (atr) by (value) units.



// *******************************************************************************************
// *** TALENTS                                       ***
// *******************************************************************************************

FUNC INT 	Npc_HasTalent				(VAR C_NPC self, VAR INT tal) 		{ return 0; };
// returns one if the checked character has the talent tal
FUNC INT 	Npc_HasFightTalent			(VAR C_NPC self, VAR INT tal) 		{ return 0; };
// Special query for combat talents (e.g. 1hSword) otherwise like Npc_HasTalent 



// *******************************************************************************************
// *** MAGIC                                        ***
// *******************************************************************************************

FUNC VOID	Npc_CreateSpell				(VAR C_NPC self, VAR INT spellnr) {};
// NPC gets spell assigned but cannot use it yet 
// (appears grayed out in the selection wheel)
FUNC VOID	Npc_LearnSpell				(VAR C_NPC self, VAR INT spellnr) {};
// What could that mean? I think you can assign the (spellnr) spell with this
FUNC VOID	Npc_SetTeleportPos			(VAR C_NPC self) {};
// Magic/Teleport Rune spell: remember the NPC's last position for later teleporting back.
FUNC INT	Npc_GetActiveSpell			(var C_NPC self) { return 0; };
// returns the spell that is ready in hand (self or other)
// returns -1 if no spell is ready in hand
FUNC INT	Npc_GetActiveSpellCat		(VAR C_NPC self) { return 0; };
// Distinguishes between the three categories (Spell_Bad, Spell_neutral, Spell_Good) spell category is the return value
FUNC INT 	Npc_SetActiveSpellInfo 		(VAR C_NPC npc, VAR INT i1 ) { return 0; };
// A value for the spell can be set here. What this value does depends entirely on the usage in the
// script. The program does not use it.
FUNC INT	Npc_GetActiveSpellLevel		(VAR C_NPC self)
// returns the spell level of the spell that is ready in hand 

func VOID 	AI_ReadySpell  				(VAR C_NPC self, VAR INT spellID, VAR INT investMana);
// Let spell appear in hand.
func VOID 	AI_UnreadySpell				(VAR C_NPC self);
// let spell disappear from hand
func INT  	Npc_HasSpell   				(VAR C_NPC self, VAR INT spellID);
// Can the NPC use the specified spell?


// *******************************************************************************************
// *** PERCEPTIONS                                     ***
// *******************************************************************************************

FUNC VOID	Npc_PercEnable				(VAR C_NPC self, VAR INT percID, VAR FUNC function) { }; 
// Enable perception
FUNC VOID 	Npc_PercDisable				(VAR C_NPC self, VAR INT percID) { }; 
// Disable perception
FUNC VOID 	Npc_SetPercTime				(VAR C_NPC self, VAR FLOAT seconds)			{ };
// Set time delta for active perceptions, every time delta seconds a perception is sent 
// -------------------------------------------------------------------------------------------
FUNC VOID 	Perc_SetRange				(VAR INT percID, VAR INT range)				{ };
// Set range for a passive perception in cm
FUNC VOID 	Npc_SendPassivePerc 		( VAR C_NPC npc1, VAR INT Perc_type, VAR C_NPC npc2, VAR C_NPC npc3 ) { };
// Send out a passive perception. Npc1 = who sends, Npc2 = victim, Npc3 = offender
FUNC VOID   Npc_SendSinglePerc			(VAR C_NPC self, VAR C_NPC target, VAR INT percID) 	{};
// send perception to a single NPC
// --------------------------------------------------------------------------------------------
FUNC VOID 	Npc_PerceiveAll				(VAR C_NPC self) 		  {};
// Perceive all objects within perception range, which can then be evaluated with Wld_DetectNpc and Wld_DetectItem
FUNC INT   	Wld_DetectNpc   			(VAR C_NPC self, VAR INT instance, VAR func aiState, VAR INT guild) { return 0; };
// This method initializes the global script variable "other" with an NPC that "self" perceived during the last perception check.
// instance      = Name of the instance to search for                      ( specify "-1" if instance name is unimportant )
// guild         = The NPC to search for must be a member of this guild    ( specify "-1" if guild is unimportant )
// aiState       = The AI state name in which the NPC should be located    ( specify NOFUNC if AI state is unimportant )
// If the method has found a corresponding NPC, it returns "1" and 'other' is initialized
// otherwise "0" is returned and "other" is not changed.
VAR INT 	Wld_DetectNpcEx ( VAR C_NPC self, VAR INT npcInstance, VAR FUNC aiState, VAR INT guild, VAR INT detectPlayer)
// Like Wld_DetectNpc(). Additionally, the player can be ignored via detectPlayer=0.
FUNC INT 	Wld_DetectItem				(VAR C_NPC self, VAR INT flags) { return 0; };
// returns one if an item with the corresponding flag (e.g. ITEM_KAT_FOOD) was found
// Global variable 'item' is initialized with the found object
FUNC STRING Npc_GetDetectedMob 			(var C_NPC self) { return 0; };
// returns the scheme name of the MOBSI that the NPC discovered. Scheme name is the string abbreviation of the MOB that stands in the visual name before the first "_" character, e.g. "DOOR" if the visual name is "DOOR_OCR__135".
// CAUTION: This function is only allowed in connection with PERC_MOVEMOB !!!
// WORKAROUND: currently only door MOBSIs are returned here, but this is to be reverted again
// --------------------------------------------------------------------------------------------
FUNC INT  	Npc_CanSeeNpc				(VAR C_NPC npc1, VAR C_NPC npc2) { return 0; };
// Checks if Npc1 can see Npc2 (a ray is cast -> please use sparingly) True/False field of view dependent (+,-100°) + LOS from the hip
FUNC INT  	Npc_CanSeeNpcFreeLOS		(VAR C_NPC self, VAR C_NPC other) 	{};
// Checks if an NPC can see another NPC without taking the angle into account (LineOfSight check only)
FUNC INT  	Npc_CanSeeItem				(VAR C_NPC npc1, VAR C_ITEM item) { return 0; };
// Checks if Npc1 can see the item (a ray is cast -> please use sparingly) True/False
FUNC INT  	Npc_CanSeeSource			(VAR C_NPC self) { return 0; };
// Checks if NPC can see the sound source True/False



// *******************************************************************************************
// *** CUTSCENES                                        ***
// *******************************************************************************************

FUNC VOID   TA_CS 						(VAR C_NPC self, VAR STRING csName, VAR STRING roleName) {};
// Attach cutscene to the last specified daily routine point
// csName	: Name of the cutscene (the name of the "CS" file)
// roleName : The role that the NPC should take on.
FUNC VOID   AI_PlayCutscene				(VAR C_NPC self, VAR STRING csName) {};
// Start a cutscene from within the scripts
FUNC INT    Hlp_CutscenePlayed			(VAR STRING csName) { return 0; };
// Query whether cutscene has already been played (0 = No / 1 = Yes)
FUNC INT 	Npc_IsInCutscene 			(var C_NPC self) { return 0; };
// returns one if the corresponding NPC is in a cutscene


// *******************************************************************************************
// *** SOUND                                          ***
// *******************************************************************************************

FUNC VOID 	Snd_Play 					(VAR STRING s0 ) { };
// plays a sound
FUNC VOID 	Snd_Play3D 					(VAR C_NPC n0, VAR STRING s1 ) { };
// plays a 3D sound.
// -------------------------------------------------------------------------------------------
FUNC INT  	Snd_IsSourceNpc				(VAR C_NPC self) { return 0; };
// Check if source of the last sound was an NPC (Return >0) and sets "other" to this NPC
FUNC INT  	Snd_IsSourceItem			(var C_NPC self) { return 0; };
// Check if source of the last sound was an item (Return >0) and sets "item" to this object


// *******************************************************************************************
// *** PORTAL ROOMS                                  ***
// *******************************************************************************************
FUNC VOID 	Wld_AssignRoomToGuild 		( VAR STRING s0, VAR INT guild ) { };
// Assigns the room: 's0' to the guild 'guild'
func VOID 	Wld_AssignRoomToNpc 		( VAR STRING s0, VAR C_NPC roomowner ) { };
// Assigns the room: 's0' to the specific NPC 'roomowner'
FUNC C_NPC 	Wld_GetPlayerPortalOwner 	()
// returns the NPC of the active room where the PC currently is located
// - if the PC is 'outside', then the returned NPC is 'notValid'
// - if the active room has no owner, then the returned NPC is 'notValid'
FUNC INT 	Wld_GetPlayerPortalGuild 	() 
// returns the guild of the active room where the PC currently is located
// - if the PC is 'outside', then GIL_NONE is returned
// - if the active room has no guild, then GIL_NONE is returned
FUNC C_NPC 	Wld_GetFormerPlayerPortalOwner ()
// returns the NPC of the room where the PC was before the last "room change"
// Room change is: Outside->Room1, Room1->Room2, Room1->Outside
// - if the PC is 'outside', then the returned NPC is 'notValid'
// - if the active room has no owner, then the returned NPC is 'notValid'
FUNC INT 	Wld_GetFormerPlayerPortalGuild ()
// returns the NPC of the room where the PC was before the last "room change"
// Room change is: Outside->Room1, Room1->Room2, Room1->Outside
// - if the PC is 'outside', then GIL_NONE is returned
// - if the active room has no guild, then GIL_NONE is returned
FUNC int 	Npc_IsPlayerInMyRoom ( VAR C_NPC npc )
// returns TRUE if PC is in the room of 'npc' or his guild, otherwise FALSE
FUNC int 	Npc_WasPlayerInMyRoom ( VAR C_NPC npc )
// returns TRUE if PC was in the room of 'npc' or his guild before the last room change, otherwise FALSE
// Room change is: Outside->Room1, Room1->Room2, Room1->Outside



// *******************************************************************************************
// *** other helper functions                                ***
// *******************************************************************************************
func string	IntToString			( var int x) 	{ };
// converts an integer variable to a string variable (return value: string)

func int	FloatToInt			( var float x)	{ };
// converts a float to an int (truncates or rounds)

func float	IntToFloat			( var int x)	{ };
// converts an integer to a float
func string ConcatStrings		(var string str1, var string str2)
// Creates a copy of the first specified string, appends the second to it, and returns the new string
 

// The following methods only output the text under certain additional conditions. For methods with the suffix Inst, this applies if the instance from which the debug method is called has been activated for debugging. Methods with the suffix Ch only output the text if the specified channel has been activated for debugging.

func void PrintDebugInst		(String text) 	{ };
// outputs only the debug text of the enabled instance
func void PrintDebugInstCh		(int ch, String text)	{ };
// outputs only the debug info of an instance lying in a specific channel
func void PrintDebugCh			(int ch, String text)	{ };
// outputs only the text of a specific channel, regardless of the instance

// *******************************************************************************************
// *** Log Entries (from v1.01)                              ***
// *******************************************************************************************
func void Log_CreateTopic( VAR STRING name, VAR INT section )
//	The command inserts a new topic named 'name' under the section 'section'.
//	If a topic with this name already exists in any section, the topic is not added.
//
//	Parameters:
//	- name      A unique string used for both identification and display of the topic. 
//	- section	A constant defined in Constants.d that specifies in which section the topic should be displayed.
//				The constant can take the following values: 
//					- LOG_MISSION
//					- LOG_NOTE 
 
func void Log_SetTopicStatus( VAR STRING name, VAR INT status )
//	The command changes the status of the topic 'name' to 'status'.
//	It should only be used for topics created for the LOG_MISSION section.
//
//	Parameters:
//	- name      The string specified when creating the topic via Log_CreateTopic(). 
//	- status	A constant defined in Constants.d that specifies under which status the mission should be displayed.
//				The following values are possible: 
//					- LOG_RUNNING 
//					- LOG_SUCCESS 
//					- LOG_FAILED 
//					- LOG_OBSOLETE 
 
func void Log_AddEntry( VAR STRING topic, VAR STRING entry )
//	The command adds a new entry named entry to the topic. Just like with the creation of topics, here the
//	name serves both for identification and display and must therefore be unique. Duplicate entries are ignored here as well.
//
//	Parameters
//	topic       The string specified when creating the topic via Log_CreateTopic(). 
//	entry		A unique string used for both identification and display of the entry. 



// *******************************************************************************************
// *** Docs (from v1.01)		                               ***
// *******************************************************************************************
func int	Doc_Create		()
// creates a document and returns a handle required for all subsequent Doc_... commands
func void	Doc_SetPages 	(var int handle, var int pages)
// sets the number of pages of this document. For more than two pages, an attempt is made to get ALL
// pages onto the screen	
func void	Doc_SetPage 	(var int handle, var int page, var string pageimage , 0?)	
// sets the graphic file 'pageimage' for the page 'page'. This must be in TGA format and
// be named e.g. "openedBook_left.tga"
// if -1 is passed for 'page', the command refers to ALL pages of the document
func void	Doc_SetFont		(var int handle, var int page, var string fontname) 	
// sets the font for the specified page 'page' or for the entire document ('page':-1)
// Font name e.g. "Scrolls.tga"
func void	Doc_SetMargins	(var int handle, var int page, var int leftMargin, var int topMargin, var int rightMargin, var int bottomMargin, 1?); 
// sets the margins (calculated from the edge of the TGA file set in Doc_SetPage()). The margins are specified in pixels.
func void	Doc_PrintLine	(var int handle, var int page, var string text)
// Specifies text for page 'page'. The text WILL NOT wrap 
func void	Doc_PrintLines	(var int handle, var int page, var string text)
// Specifies text for page 'page'. The text WILL wrap if it does not fit the graphic specified in Doc_SetPage().
func void	Doc_Show	   	(var int handle)
// after the document has been filled and formatted with the above commands, it is now written to the screen with this!            