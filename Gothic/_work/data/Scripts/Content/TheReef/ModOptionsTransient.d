func void MEM_SetModOptTransient(var string section, var string option, var string value)
{
    MEMINT_OPT_Set = _^(MEM_ReadInt(zgameoptions_Pointer_Address));

    if (!MEMINT_OPT_FindSection(section))
    {
        return;
    };

    if (!MEMINT_OPT_FindEntry(option))
    {
        return;
    };

    MEMINT_OPT_Entry.varValue = value;
    MEMINT_OPT_Entry.varValueTemp = value;
};
