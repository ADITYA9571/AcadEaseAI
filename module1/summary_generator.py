def read_file(path):
    try:
        with open(path, "r", encoding="utf-8") as file:
            return file.read().strip()
    except FileNotFoundError:
        return "Not available"


def create_summary():

    title = read_file("module1/title.txt")
    authors = read_file("module1/authors.txt")
    year = read_file("module1/year.txt")
    abstract = read_file("module1/abstract.txt")
    keywords = read_file("module1/keywords.txt")
    gaps = read_file("module1/research_gaps.txt")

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
        "module1/summary.txt",
        "w",
        encoding="utf-8"
    ) as file:
        file.write(summary)

    print("\nSummary saved to module1/summary.txt")