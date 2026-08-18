import re


def extract_keywords(text):

    # "Index Terms" ke baad ka part find karo
    match = re.search(
        r"Index Terms[—\-:]\s*(.*?)(?=\nI\.|\n1\.|\nINTRODUCTION)",
        text,
        re.IGNORECASE | re.DOTALL
    )

    if not match:
        return []

    keywords_text = match.group(1)

    # Line breaks ko spaces mein convert karo
    keywords_text = keywords_text.replace("\n", " ")

    # Hyphenation clean karo
    keywords_text = keywords_text.replace("-\n", "")

    # Comma se separate keywords
    keywords = [
        keyword.strip()
        for keyword in keywords_text.split(",")
        if keyword.strip()
    ]

    return keywords


if __name__ == "__main__":

    # Extracted PDF text read karo
    with open("module1/extracted_text.txt", "r", encoding="utf-8") as file:
        text = file.read()

    keywords = extract_keywords(text)

    print("\n===== KEYWORDS =====")

    for keyword in keywords:
        print(keyword)

    # Save keywords
    with open("module1/keywords.txt", "w", encoding="utf-8") as file:
        for keyword in keywords:
            file.write(keyword + "\n")

    print("\nKeywords saved to module1/keywords.txt")