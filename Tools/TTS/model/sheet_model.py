import pandas as pd
import numpy as np
import os
from collections import Counter

class SheetModel:

    LINE = "line"
    LINE_TTS = "line_tts"
    CHARACTER = "speaker"
    SECTION = "section"
    LINE_ID = "line_id"
    NPC = "npc"
    VO_NAME = "vo_name"
    APPROVED_VO = "approved_vo"
    MOOD = "mood"

    voice_map = {
        'HERMIT': 4,
        'BARON': 10,
        'HERO': 15,
        'RIGGER': 5,
        'GUARD': 6,
        'MOLERAT': 15,
        'SHADOWBEAST': 0,
    }

    def __init__(self, path: str):
        df = pd.read_excel(path)
        df = df[
            (df[SheetModel.LINE].notna()) & 
            (df[SheetModel.CHARACTER].notna()) & 
            (df[SheetModel.SECTION].notna())
            ]

        df[SheetModel.NPC] = df.groupby(SheetModel.SECTION)[SheetModel.CHARACTER].transform(self._get_section_speaker)

        df[SheetModel.LINE_ID] = df.groupby([SheetModel.NPC, SheetModel.SECTION]).cumcount()        
        df['voice_id'] = df[SheetModel.CHARACTER].map(self.voice_map).fillna(0).astype(int)

        df[SheetModel.VO_NAME] = df.apply(
            lambda row: f"DIA_{row[SheetModel.NPC]}_{row[SheetModel.SECTION].upper()}_{row[SheetModel.LINE_ID]:02d}_{row['voice_id']:02d}",
            axis=1
        )

        df[SheetModel.LINE_TTS] = np.where(df[SheetModel.LINE_TTS].notna(), df[SheetModel.LINE_TTS], df[SheetModel.LINE])

        self.df = df

    def _get_section_speaker(self, chars):
        counter = Counter(chars)
        counter.pop('HERO', None)
        
        if counter:
            return counter.most_common(1)[0][0]
        
        return 'HERO'
    
