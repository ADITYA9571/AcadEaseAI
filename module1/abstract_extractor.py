import re


def extract_abstract(text):
    match = re.search(
        r"Abstract[—:\s]*(.*?)(?=Index Terms|Keywords|I\.\s*INTRODUCTION)",
        text,
        re.IGNORECASE | re.DOTALL
    )

    if match:
        return match.group(1).strip()

    return "Abstract not found"


if __name__ == "__main__":

    with open("module1/extracted_text.txt", "r", encoding="utf-8") as file:
        text = file.read()

    abstract = extract_abstract(text)

    print("\n===== ABSTRACT =====")
    print(abstract)

    with open("module1/abstract.txt", "w", encoding="utf-8") as file:
        file.write(abstract)

    print("Abstract saved to module1/abstract.txt")