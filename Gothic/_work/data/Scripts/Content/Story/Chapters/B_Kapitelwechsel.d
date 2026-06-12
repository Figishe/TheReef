// **************
// Kapitelwechsel
// **************

FUNC VOID B_Kapitelwechsel (VAR INT neues_Kapitel)
{
	Kapitel = neues_Kapitel;

	if (neues_Kapitel == 2)
	{
		IntroduceChapter(KapWechsel_2, KapWechsel_2_Text, "CHAPTER2.TGA", "CHAPTER.WAV", 6000);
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
