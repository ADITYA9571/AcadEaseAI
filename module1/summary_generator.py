from pathlib import Path
from app_paths import get_module_dir

BASE_DIR = get_module_dir("module1")
def read_file(path):
    try:
        with open(path, "r", encoding="utf-8") as file:
            return file.read().strip()
    except FileNotFoundError:
        return "Not available"

def create_summary():
    title = read_file("module1/title.txt")
    title = read_file(BASE_DIR / "title.txt")
    authors = read_file(BASE_DIR / "authors.txt")
    year = read_file(BASE_DIR / "year.txt")
    abstract = read_file(BASE_DIR / "abstract.txt")
    keywords = read_file(BASE_DIR / "keywords.txt")
    gaps = read_file(BASE_DIR / "research_gaps.txt")
    summary = f"""
===== RESEARCH PAPER SUMMARY =====

TITLE:
{title}

AUTHORS:
{authors}

PUBLICATION YEAR:
{year}

KEYWORDS:
{keywords}

ABSTRACT SUMMARY:
{abstract}

IDENTIFIED RESEARCH GAPS:
{gaps}
"""
    return summary

if __name__ == "__main__":
    summary = create_summary()
    print(summary)
    with open(
        BASE_DIR / "summary.txt",
        "w",
        encoding="utf-8"
    ) as file:
        file.write(summary)
    print("\nSummary saved to module1/summary.txt")