from typing import Any
from anthropic import Anthropic, types
import json

claude = Anthropic()

DEFAULT_MAX_TOKENS = 1024

class Claude(object):
    @staticmethod
    def generate(prompt: str, inputs: dict[str, Any], temperature: float = 0.5) -> str:
        json_inputs = json.dumps(inputs)
        full_prompt = f"""
        <PROMPT>
            {prompt}
        </PROMPT>
        <INPUT>
            {json_inputs}
        </INPUT>
        """.strip()

        claude_response = claude.messages.create(
            max_tokens=DEFAULT_MAX_TOKENS,
            temperature=temperature,
            messages=[
                {
                    "role": "user",
                    "content": full_prompt
                }
            ],
            model="claude-4-sonnet-20250514"
        )

        return Claude.__messageToText(claude_response)

    @staticmethod
    def __messageToText(msg: types.Message) -> str:
        return "".join([
            x.text if x.type == 'text' else "" for x in msg.content
        ])