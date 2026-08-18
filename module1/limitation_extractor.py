import re


def extract_limitations(text):

    limitations = []

    patterns = [
        r"compact dataset",
        r"1530.*images",
        r"small dataset",
        r"visual similarities",
        r"Healthy class.*lower ROC AUC",
        r"expand the dataset",
        r"wider variety of crops and diseases",
        r"multi-spectral imaging",
    ]

    sentences = re.split(r'(?<=[.!?])\s+', text)

    for sentence in sentences:

        sentence = sentence.strip()

        if not sentence:
            continue

        # Remove unwanted PDF text
        if "Authorized licensed use" in sentence:
            continue

        if "979-8-3315" in sentence:
            continue

        if "IoTAIMA" in sentence:
            continue

        # Remove research-work discussion
        if "reviewed" in sentence.lower():
            continue

        if "these studies" in sentence.lower():
            continue

        if "in conclusion" in sentence.lower():
            continue

        # Check limitation-related patterns
        for pattern in patterns:

            if re.search(pattern, sentence, re.IGNORECASE):

                if sentence not in limitations:
                    limitations.append(sentence)

                break

    return limitations


if __name__ == "__main__":

    with open("module1/extracted_text.txt", "r", encoding="utf-8") as file:
        text = file.read()

    limitations = extract_limitations(text)

    print("\n===== RESEARCH LIMITATIONS =====")

    for i, limitation in enumerate(limitations, start=1):
        print(f"\n{i}. {limitation}")

    with open("module1/limitations.txt", "w", encoding="utf-8") as file:

        for i, limitation in enumerate(limitations, start=1):
            file.write(f"{i}. {limitation}\n\n")

    print("\nLimitations saved to module1/limitations.txt")