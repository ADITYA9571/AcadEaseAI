import ollama
import time
from pathlib import Path


input_path = Path("module1/output/extracted_text.txt")
output_path = Path("module1/output/paper_analysis.json")


if not input_path.exists():
    print(f"Error: file not found: {input_path}")
    exit()


paper_text = input_path.read_text(encoding="utf-8")

print("========== PAPER INFORMATION ==========")
print(f"Characters sent to LLM: {len(paper_text)}")


prompt = f"""
Extract factual information from this research paper.

Return information for EXACTLY these fields:

- title
- authors
- research_problem
- methodology
- algorithms_or_techniques
- datasets
- results_or_accuracy
- limitations
- future_work

IMPORTANT RULES:

1. Extract information ONLY from the paper text provided below.
2. Do NOT use your own knowledge to fill missing information.
3. Do NOT guess or infer authors, datasets, results, methodology, or future work.
4. If a field is not explicitly mentioned in the paper, return null.
5. For "authors", return an empty list if authors are not explicitly mentioned.
6. The title and authors must match the paper exactly when they are present.
7. Do not confuse references cited by the paper with the paper's own authors or information.
8. Return ONLY valid JSON matching the provided schema.
9. Do not return the paper's section headings.
10. Do not invent information.

PAPER:

{paper_text}
"""


# JSON schema for structured output
schema = {
    "type": "object",
    "properties": {
        "title": {
            "type": "string"
        },
        "authors": {
            "type": "array",
            "items": {
                "type": "string"
            }
        },
        "research_problem": {
            "type": ["string", "null"]
        },
        "methodology": {
            "type": ["string", "null"]
        },
        "algorithms_or_techniques": {
            "type": "array",
            "items": {
                "type": "string"
            }
        },
        "datasets": {
            "type": "array",
            "items": {
                "type": "string"
            }
        },
        "results_or_accuracy": {
            "type": ["string", "null"]
        },
        "limitations": {
            "type": ["string", "null"]
        },
        "future_work": {
            "type": ["string", "null"]
        }
    },
    "required": [
        "title",
        "authors",
        "research_problem",
        "methodology",
        "algorithms_or_techniques",
        "datasets",
        "results_or_accuracy",
        "limitations",
        "future_work"
    ]
}


print("\nSending paper to Mistral...\n")

start_time = time.perf_counter()


response = ollama.chat(
    model="mistral",
    messages=[
        {
            "role": "user",
            "content": prompt
        }
    ],
    format=schema
)


end_time = time.perf_counter()

llm_time = end_time - start_time


analysis = response["message"]["content"]


output_path.write_text(
    analysis,
    encoding="utf-8"
)


print("\n========== MISTRAL ANALYSIS ==========\n")
print(analysis)

print("\n========== BENCHMARK ==========")
print(f"LLM response time: {llm_time:.4f} seconds")

print(f"\nAnalysis saved to: {output_path}")