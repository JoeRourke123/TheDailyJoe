def config() -> str:
    return """
---
dest: output.pdf
body_class: markdown-body
pdf_options:
  format: A5
  margin: 10mm
  printBackground: true
---
"""