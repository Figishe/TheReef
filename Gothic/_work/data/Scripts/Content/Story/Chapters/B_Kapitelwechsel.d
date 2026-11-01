// **************
// Kapitelwechsel
// **************

func void B_Kapitelwechsel (VAR INT neues_Kapitel)
{
	Kapitel = neues_Kapitel;

	if (neues_Kapitel == 1)
	{
		IntroduceChapter(Act1_Name, Act1_Text, "RF_ACT1.TGA", "CHAPTER.WAV", 6000);
	}
	else if (neues_Kapitel == 2)
	{
		IntroduceChapter(Act2_Name, Act2_Text, "RF_ACT2.TGA", "CHAPTER.WAV", 6000);
	}
	else if (neues_Kapitel == 3)
	{
		IntroduceChapter(Act3_Name, Act3_Text, "RF_ACT3.TGA", "CHAPTER.WAV", 6000);
	};
	

	// Chapter-specific world changes
};

func int C_IsChapter(var int chapter)
{
	if (Kapitel == chapter)
	{
		return TRUE;
	};
};
