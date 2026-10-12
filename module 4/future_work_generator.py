import json
import ollama
import time
from pathlib import Path

# Input and output files
input_path = Path("module1/output/paper_analysis.json")
output_path = Path("module 4/future_work_output.txt")

def generate_future_work():
    if not input_path.exists():
        print(f"Error: Input file not found: {input_path}")
        return

    # Read research paper analysis from Module 1
    with open(input_path, "r", encoding="utf-8") as file:
        paper_data = json.load(file)

    # Prepare prompt
    prompt = f"""

Based on this research paper analysis, generate exactly 3
future research suggestions.

For each suggestion, provide:
1. Title
2. Proposed research (2 sentences)
3. Expected benefit (1 sentence)

Be specific. Avoid repetition.

Research analysis:


{json.dumps(paper_data, indent=2)}


Write the suggestions in clear, simple language.
"""

    print("\nGenerating future research directions...\n")

    start_time = time.perf_counter()

    response = ollama.chat(
    model="qwen2.5:1.5b",
    messages=[
        {"role": "user", "content": prompt}
    ],
    options={
        "num_predict": 500,
        "temperature": 0.3
    }
)

    generation_time = time.perf_counter() - start_time
    result = response["message"]["content"]

    # Display results
    print("=" * 50)
    print("FUTURE WORK SUGGESTIONS")
    print("=" * 50)
    print(result)
    print(f"\nGeneration time: {generation_time:.2f} seconds")

    # Save results
    with open(output_path, "w", encoding="utf-8") as file:
        file.write("FUTURE WORK GENERATOR\n")
        file.write("=" * 50 + "\n\n")
        file.write("INPUT: Module 1 paper analysis\n\n")
        file.write(result)
        file.write(f"\n\nGeneration time: {generation_time:.2f} seconds\n")

    print(f"\nResults saved to: {output_path}")


if __name__ == "__main__":
    generate_future_work()