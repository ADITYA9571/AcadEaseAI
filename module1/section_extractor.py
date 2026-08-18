import re


def extract_sections(text):

    sections = {}

    # Common research paper section headings
    section_pattern = re.compile(
        r'(?m)^(I{1,3}|IV|V|VI|VII|VIII|IX|X)\.\s+([A-Z][A-Z\s&-]+)\s*$'
    )

    matches = list(section_pattern.finditer(text))

    for i, match in enumerate(matches):

        section_name = match.group(2).strip()

        start = match.end()

        if i + 1 < len(matches):
            end = matches[i + 1].start()
        else:
            end = len(text)

        section_content = text[start:end].strip()

        sections[section_name] = section_content

    return sections


if __name__ == "__main__":

    # Read extracted PDF text
    with open("module1/extracted_text.txt", "r", encoding="utf-8") as file:
        text = file.read()

    sections = extract_sections(text)

    print("\n===== PAPER SECTIONS =====")

    for section_name, content in sections.items():
        print(f"\n--- {section_name} ---")
        print(content[:500])
        print("...")

    # Save sections
    with open("module1/sections.txt", "w", encoding="utf-8") as file:

        for section_name, content in sections.items():

            file.write(f"\n===== {section_name} =====\n")
            file.write(content)
            file.write("\n\n")

    print("\nSections saved to module1/sections.txt")