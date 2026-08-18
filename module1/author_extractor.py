import re


def extract_authors(text):
    # Abstract se pehle ka text lo
    before_abstract = text.split("Abstract", 1)[0]

    lines = before_abstract.splitlines()

    authors = []

    for line in lines:
        line = line.strip()

        # Empty line skip
        if not line:
            continue

        # Institution/contact information skip
        if any(word in line.lower() for word in [
            "college",
            "university",
            "email",
            "@",
            "department",
            "school",
            "institute"
        ]):
            continue

        # Title ke lines skip
        if any(word in line.lower() for word in [
            "efficientnet",
            "cnn for",
            "real-time",
            "crop leaf disease",
            "precision agriculture"
        ]):
            continue

        # Likely author name
        if re.match(r"^[A-Z][a-z]+(\s+[A-Z][a-z]+)+$", line):
            authors.append(line)

    return authors


if __name__ == "__main__":

    # Read extracted PDF text
    with open("module1/extracted_text.txt", "r", encoding="utf-8") as file:
        text = file.read()

    authors = extract_authors(text)

    print("\n===== AUTHORS =====")

    for author in authors:
        print(author)

    # Save authors
    with open("module1/authors.txt", "w", encoding="utf-8") as file:
        for author in authors:
            file.write(author + "\n")

    print("\nAuthors saved to module1/authors.txt")