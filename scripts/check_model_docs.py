"""CI: every dbt model has <model>.yml and <model>.md next to its .sql, and its description is the doc block.

Usage: python scripts/check_model_docs.py dbt/<project>   (exit 1 with a list of problems)
"""

import re
import sys
from pathlib import Path

SECTIONS = (
    "**Grain**",
    "**Built from**",
    "**Who can read it**",
    "**How it is built**",
    "**Good to know**",
    "**Changing it:**",
)

project = Path(sys.argv[1])
problems = []
for sql in sorted((project / "models").glob("*/*.sql")):
    name, yml, md = sql.stem, sql.with_suffix(".yml"), sql.with_suffix(".md")
    if not yml.exists():
        problems.append(f"{sql}: missing {yml.name}")
    elif f"description: '{{{{ doc(\"{name}\") }}}}'" not in yml.read_text():
        problems.append(f"{yml}: model description must be '{{{{ doc(\"{name}\") }}}}'")
    if not md.exists():
        problems.append(f"{sql}: missing {md.name} (copy a neighbour's .md and adapt it)")
        continue
    text = md.read_text()
    if not re.search(r"\{%\s*docs\s+" + re.escape(name) + r"\s*%\}", text):
        problems.append(f"{md}: needs a {{% docs {name} %}} ... {{% enddocs %}} block")
    problems += [f"{md}: missing section {s}" for s in SECTIONS if s not in text]
print("\n".join(problems) or f"{project}: every model has its .yml and .md doc block")
sys.exit(1 if problems else 0)
