import re

def extract_limitations(text):
    limitations = []
    patterns = [
        # Explicit limitations
        r"limitations?\s+(?:of\s+(?:the\s+)?(?:proposed\s+)?(?:study|research|work|approach|method|model|system))?",
        r"major limitations?",
        r"key limitations?",
        r"primary limitations?",
        r"the main limitation",
        # Dataset limitations
        r"limited dataset",
        r"small(?:-scale)? dataset",
        r"limited (?:amount|number|size|availability) of data",
        r"insufficient (?:data|samples|training data|annotations)",
        r"limited training data",
        r"lack of (?:sufficient|diverse|representative|labeled) data",
        r"data imbalance",
        r"class imbalance",
        r"limited diversity",
        r"dataset (?:size|limitations|constraints|bias)",
        # Model and methodology limitations
        r"limited generalizability",
        r"poor generalization",
        r"does not generalize",
        r"overfitting",
        r"high computational cost",
        r"computationally expensive",
        r"high resource requirements",
        r"model complexity",
        r"methodological limitations",
        r"assumptions and limitations",
        r"restricted applicability",
        # Evaluation limitations
        r"limited evaluation",
        r"limited experimental validation",
        r"lack of (?:external|independent|real-world) validation",
        r"not evaluated on (?:real-world|external|independent)",
        r"limited benchmark coverage",
        r"evaluation (?:is )?limited",
        r"absence of (?:a )?(?:baseline|comparison|ablation study)",
        r"small sample size",
        # General research constraints
        r"future work should",
        r"further research is needed",
        r"requires further investigation",
        r"remains an open challenge",
        r"needs further validation",
        r"could be improved",
        r"needs improvement",
        r"remains a challenge",
        r"not addressed in this study",
        r"beyond the scope of this study",
        r"was not considered",
        r"we leave .* for future work",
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
