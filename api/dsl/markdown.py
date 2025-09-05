# Headings

from api.dsl.layout import collection


def h1(content: str) -> str:
    return "#" + content


# Text

def paragraph(*content: str) -> str:
    return "".join(content)

def link(href: str, label: str) -> str:
    return f"[{label}]({href})"


# Formatting

def bold(content: str) -> str:
    return "*" + content + "*"

def code(content: str) -> str:
    return "`" + content + "`"


# Special

def separator() -> str:
    return "----"

def table(headings: list[str], rows: list[list[str]]) -> str:
    return ""

def codeblock(content: str, lang: str = "") -> str:
    return collection("```" + lang, content, "```")


# Lists

def checkbox(content: str) -> str:
    return "- [ ] " + content

def checkboxes(*contents: str) -> str:
    return collection(*map(checkbox, contents))

def bullet(content: str) -> str:
    return "* " + content

def bullets(*contents: str) -> str:
    return collection(*map(bullet, contents))

