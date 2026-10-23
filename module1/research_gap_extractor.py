import os
import re

BASE_DIR = "module1"

# Generic patterns for identifying possible research gaps
GAP_PATTERNS = {
    "Data limitations": [
        r"\blimited data\b",
        r"\bsmall(?:-scale)? dataset\b",
        r"\binsufficient data\b",
        r"\blimited sample size\b",
        r"\bclass imbalance\b",
        r"\black of (?:sufficient|diverse|representative|labelled|labeled) data\b",
        r"\blimited data diversity\b",
    ],

    "Generalization limitations": [
        r"\blimited generalizability\b",
        r"\bpoor generalization\b",
        r"\bfails? to generalize\b",
        r"\bdomain shift\b",
        r"\blimited transferability\b",
        r"\breal[- ]world (?:performance|applicability|validation)\b",
    ],

    "Evaluation limitations": [
        r"\blimited evaluation\b",
        r"\black of (?:external|independent|real[- ]world) validation\b",
        r"\binsufficient validation\b",
        r"\blimited benchmark(?:s)?\b",
        r"\bnot evaluated on\b",
        r"\babsence of (?:a )?(?:baseline|comparison|ablation study)\b",
    ],

    "Methodology limitations": [
        r"\bmethodological limitations?\b",
        r"\bstrong assumptions?\b",
        r"\brestricted applicability\b",
        r"\bnot addressed in this study\b",
        r"\bbeyond the scope of this study\b",
        r"\bnot considered\b",
    ],

    "Computational limitations": [
        r"\bhigh computational cost\b",
        r"\bcomputationally expensive\b",
        r"\bhigh memory requirements\b",
        r"\blimited computational resources\b",
        r"\bscalability (?:issues|limitations|challenges)\b",
    ],

    "Robustness limitations": [
        r"\black of robustness\b",
        r"\bnot robust\b",
        r"\bsensitive to\b",
        r"\bperformance degradation\b",
        r"\bpoor noise resistance\b",
    ],

    "Future research directions": [
        r"\bfuture work\b",
        r"\bfuture research\b",
        r"\bfurther investigation\b",
        r"\bfurther research is needed\b",
        r"\bremains an open challenge\b",
        r"\bneeds further validation\b",
        r"\bwe leave .* for future work\b",
    ],
}


def read_file(path):
    """Read a UTF-8 text file safely."""
    if not os.path.exists(path):
        return ""
    with open(path, "r", encoding="utf-8") as file:
        return file.read().strip()

def split_sentences(text):
    """Split text into approximate sentences."""
    return [
        sentence.strip()
        for sentence in re.split(r"(?<=[.!?])\s+", text)
        if sentence.strip()
    ]

def extract_research_gaps():
    limitations = read_file(
        os.path.join(BASE_DIR, "limitations.txt")
    )
    sections = read_file(
        os.path.join(BASE_DIR, "sections.txt")
    )
    if not limitations and not sections:
        print("No research text found in the input files.")
        return []
    # Search both sources for evidence.
    # Keep the source associated with each sentence.
    sources = [
        ("Limitations", limitations),
        ("Related research", sections),
    ]
    results = []
    seen = set()
    for source_name, text in sources:
        for sentence in split_sentences(text):
            matched_categories = [
                category
                for category, patterns in GAP_PATTERNS.items()
                if any(
                    re.search(pattern, sentence, re.IGNORECASE)
                    for pattern in patterns
                )
            ]
            if not matched_categories:
                continue
            # Avoid duplicate evidence across files.
            key = re.sub(r"\W+", " ", sentence.lower()).strip()
            if key in seen:
                continue
            seen.add(key)
            results.append({
                "category": matched_categories[0],
                "source": source_name,
                "evidence": sentence,
                "gap": (
                    "Potential research gap: Further research could "
                    "investigate the issue identified in this evidence "
                    "and evaluate its impact on the study's findings."
                ),
            })
    return results

if __name__ == "__main__":
    research_gaps = extract_research_gaps()
    print("\n===== POTENTIAL RESEARCH GAPS =====")
    if not research_gaps:
        print("No potential gaps were identified by the current patterns.")
    for i, item in enumerate(research_gaps, start=1):
        print(f"\n{i}. Category: {item['category']}")
        print(f"   Source: {item['source']}")
        print(f"   Evidence: {item['evidence']}")
        print(f"   Gap: {item['gap']}")
    output_path = os.path.join(
        BASE_DIR, "research_gaps.txt"
    )
    with open(output_path, "w", encoding="utf-8") as file:
        for i, item in enumerate(research_gaps, start=1):
            file.write(f"{i}. {item['category']}\n")
            file.write(f"Source: {item['source']}\n")
            file.write(f"Evidence: {item['evidence']}\n")
            file.write(f"Potential gap: {item['gap']}\n\n")
    print(f"\nResearch gaps saved to {output_path}")