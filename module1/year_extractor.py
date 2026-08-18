import re
import pymupdf


def extract_year(pdf_path, text):

    # First try to find an actual publication/date statement
    patterns = [
        r'published\s*(?:in|on)?\s*(20\d{2})',
        r'publication\s*(?:year|date)?\s*[:\-]?\s*(20\d{2})',
        r'received\s*[:\-]?\s*.*?(20\d{2})',
        r'accepted\s*[:\-]?\s*.*?(20\d{2})',
        r'\b(20\d{2})\s+IEEE\b',
        r'IEEE.*?\b(20\d{2})\b'
    ]

    for pattern in patterns:
        match = re.search(pattern, text, re.IGNORECASE | re.DOTALL)

        if match:
            return match.group(1)

    # Try PDF metadata
    try:
        doc = pymupdf.open(pdf_path)
        metadata = doc.metadata
        doc.close()

        creation_date = metadata.get("creationDate", "")

        match = re.search(r'(20\d{2})', creation_date)

        if match:
            return match.group(1)

    except Exception:
        pass

    return "Not found"


if __name__ == "__main__":

    pdf_path = input("Enter PDF path: ")

    # Read extracted text
    with open("module1/extracted_text.txt", "r", encoding="utf-8") as file:
        text = file.read()

    year = extract_year(pdf_path, text)

    print("\n===== PUBLICATION YEAR =====")
    print(year)

    # Save year
    with open("module1/year.txt", "w", encoding="utf-8") as file:
        file.write(year)

    print("\nPublication year saved to module1/year.txt")