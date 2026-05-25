/******************************************************************************************** * B_AssessTalk                                                                            *
* ============                                                                            *
* Executed before ZS_AssessTalk when an NPC is actively addressed                         *
* and clears the INVINCIBLE flags                                                         * ********************************************************************************************/ 
func void B_AssessTalk ()
{
    PrintDebugNpc   (PD_ZS_FRAME,   "B_AssessTalk");
    
    if (Npc_IsInState(self, ZS_Smoke)) //MH: Hookah MOBSI caused problems! 
    {
        Npc_ClearAIQueue(self);
        AI_StandUpQuick(self);
        AI_StartState   (self, ZS_Talk, 0, "");
    }
    else if (C_BodystateContains(self,BS_MOBINTERACT)) 
    {
        return;
    };
        
    //-------- Prevent being addressed by controlled NPCs --------
    var C_NPC her;  her = Hlp_GetNpc(PC_Hero); 
    var C_NPC rock; rock = Hlp_GetNpc(PC_Rockefeller);
    
    if ( (Hlp_GetInstanceID(her)!=Hlp_GetInstanceID(Hero))&&(Hlp_GetInstanceID(rock)!=Hlp_GetInstanceID(Hero)) ) 
    {   
        B_Say (self,other,"$NOTNOW");
    }
    else
    {
        Npc_SetPercTime ( self, 3);
		PrintDebugNpc   (PD_ZS_FRAME,   "Reset AIV_INVINCIBLE, AIV_IMPORTANT");
        self.aivar[AIV_INVINCIBLE] = FALSE;
        hero.aivar[AIV_INVINCIBLE] = FALSE;
        hero.aivar[AIV_IMPORTANT]  = FALSE;     // Dialogue DOES NOT occur due to an important info
        
        Npc_ClearAIQueue(self);
                                
        Npc_SetPercTime (self, 1);
        if ( (!C_BodystateContains(self, BS_SIT)) || (!Npc_CanSeeNpc(self, hero)) )
        {
            AI_StartState   (self, ZS_Talk, 1, ""); //not sitting AND/OR cannot see: properly stand up / end state
        }
        else
        {
            AI_StartState   (self, ZS_Talk, 0, ""); //sitting AND can see --> stay seated
        };
    };
};