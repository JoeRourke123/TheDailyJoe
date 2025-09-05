# Layout

def page_break() -> str:
    return "<div class=\"page-break\"></div>"

def collection(*contents: str) -> str:
    return "\n".join(contents)

def page(*contents: str) -> str:
    return collection(*contents) + "\n" + page_break()

