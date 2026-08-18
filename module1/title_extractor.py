import re


def extract_title(text):
    lines = text.strip().splitlines()

    title_lines = []

    for line in lines:
        line = line.strip()

        if not line:
            if title_lines:
                break
            continue

        if "College of Engineering" in line or "Xinbo Wang" in line:
            break

        if line.startswith("Abstract"):
            break
        if line.startswith("Abstract"):
            break

        title_lines.append(line)

    return " ".join(title_lines)


if __name__ == "__main__":

    with open("module1/extracted_text.txt", "r", encoding="utf-8") as file:
        text = file.read()

    title = extract_title(text)

    print("\n===== PAPER TITLE =====")
    print(title)

    with open("module1/title.txt", "w", encoding="utf-8") as file:
        file.write(title)

    print("Title saved to module1/title.txt")