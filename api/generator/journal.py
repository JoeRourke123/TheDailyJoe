from api.dsl.layout import page
from api.dsl.markdown import h1, paragraph, separator
from api.generator.base import StoryGeneratorBase
from datetime import date, datetime
import random

from api.services.claude import Claude

JOURNAL_LLM_PROMPT = """
You are a relatable and straight-talking journal prompt writer. The user will provide you with a theme and today's date, and you will produce a journal prompt relevant to theme for today that encourages reflection and introspection. The prompt must be prefaced with an icon. DO NOT output any other comments or preamble.

<EXAMPLE>
🔎 In what ways have I been viewing a current challenge through a limited lens, and what new perspective might transform my understanding of it?
</EXAMPLE>
<EXAMPLE>
🚦 What signals has my mind been sending that I've been too busy to notice, and how might stepping back create space for these insights to surface?
</EXAMPLE>
"""

FALLBACK_THEME = "reflection"

class JournalGenerator(StoryGeneratorBase):
    prompt: str
    todays_date: date
    theme: str

    def build(self) -> str:
        return page(
            h1(self.theme),
            paragraph(self.theme.upper()),
            separator()
        )

    def generate(self):
        self.todays_date = datetime.now().date()
        self.theme = self.__get_theme()
        self.prompt = Claude.generate(JOURNAL_LLM_PROMPT, {
            "TODAYS_DATE": self.todays_date.isoformat(),
            "THEME": self.theme
        })

    def __get_theme(self) -> str:
        try:
            with open("api/utils/themes.txt", "r") as tf:
                theme_list = tf.readline()
                split_themes = theme_list.split(",")
                return random.choice(split_themes)
        except:
            return FALLBACK_THEME