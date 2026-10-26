import re
import os

def extract_authors(text):
    # Find the abstract section, case-insensitively.
    # Only inspect the paper's front matter.
    abstract_match = re.search(
        r"^\s*abstract\b",
        text,
        re.IGNORECASE | re.MULTILINE
    )
    before_abstract = (
        text[:abstract_match.start()]
        if abstract_match
        else text[:3000]
    )
    lines = before_abstract.splitlines()
    authors = []
    # Common affiliation/contact indicators
    affiliation_pattern = re.compile(
        r"\b(university|college|institute|department|"
        r"school of|faculty of|laboratory|lab|"
        r"email|e-mail|corresponding author|"
        r"received|accepted|published|doi)\b|@|https?://",
        re.IGNORECASE
    )
    name_pattern = re.compile(
        r"^(?:Dr\.?\s+|Prof\.?\s+)?"
        r"[A-ZÀ-ÖØ-Þ][A-Za-zÀ-ÖØ-öø-ÿ'’.-]*"
        r"(?:\s+(?:[A-Z]\.?|[A-ZÀ-ÖØ-Þ]"
        r"[A-Za-zÀ-ÖØ-öø-ÿ'’.-]*))*$"
    )
    for line in lines:
        line = line.strip()
        line = re.sub(r"[*†‡]+$", "", line).strip()
        line = re.sub(r"\s*\d+(?:,\s*\d+)*$", "", line).strip()
        if not line:
            continue
        if affiliation_pattern.search(line):
            continue
        if len(line) > 100:
            continue
        if re.search(
            r"\b(abstract|keywords|introduction|"
            r"proceedings|conference|journal|review article)\b",
            line,
            re.IGNORECASE
        ):
            continue
        if name_pattern.fullmatch(line):
            # Avoid duplicates
            if line not in authors:
                authors.append(line)
    return authors

if __name__ == "__main__":
    input_path = "module1/extracted_text.txt"
    output_path = "module1/authors.txt"
    with open(input_path, "r", encoding="utf-8") as file:
        text = file.read()
    authors = extract_authors(text)
    print("\n===== AUTHORS =====")
    if authors:
        for author in authors:
            print(author)
    else:
        print("No authors confidently identified.")
    os.makedirs("module1", exist_ok=True)
    with open(output_path, "w", encoding="utf-8") as file:
        for author in authors:
            file.write(author + "\n")
    print(f"\nAuthors saved to {output_path}")
