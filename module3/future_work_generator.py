import ollama
import time
from pathlib import Path

# Resolve paths relative to the project structure
from app_paths import get_module_dir

MODULE_DIR = get_module_dir("module3")
input_path = get_module_dir("module1") / "limitations.txt"
output_path = MODULE_DIR / "future_work_output.txt"

def generate_future_work():
    # Check whether Module 1 has generated its limitations file
    if not input_path.is_file():
        raise FileNotFoundError(
            f"Input file not found: {input_path}. "
            "Please run Module 1 first."
        )

    # Read only the limitations extracted by Module 1
    limitations = input_path.read_text(encoding="utf-8").strip()
    if not limitations:
        raise ValueError(
            "The limitations file is empty. "
            "Please check Module 1's output."
        )

    # Prepare the prompt using only the limitations
    prompt = f"""
Based only on the following research paper limitations,
generate exactly 3 future research suggestions.
For each suggestion, provide:
1. Title
2. Proposed research (2 sentences)
3. Expected benefit (1 sentence)

Be specific and avoid repetition.
Write the suggestions in clear, simple language.
Research paper limitations:
{limitations}
"""
    print("\nGenerating future research directions...\n")

    start_time = time.perf_counter()
    response = ollama.chat(
        model="Gemma3:4b",
        messages=[{"role": "user", "content": prompt}],
        options={
            "num_predict": 500,
            "temperature": 0.3,
        },
    )

    generation_time = time.perf_counter() - start_time
    result = response["message"]["content"].strip()

    # Save the generated suggestions
    output_path.write_text(
        "FUTURE WORK SUGGESTIONS\n"
        + "=" * 50
        + "\n\n"
        + "INPUT: Module 1 limitations\n\n"
        + result
        + f"\n\nGeneration time: {generation_time:.2f} seconds\n",
        encoding="utf-8",
    )

    # Preserve standalone terminal output
    print("=" * 50)
    print("FUTURE WORK SUGGESTIONS")
    print("=" * 50)
    print(result)
    print(f"\nGeneration time: {generation_time:.2f} seconds")
    print(f"\nResults saved to: {output_path}")

    # Return data for future use by FastAPI
    return {
        "future_work": result,
        "generation_time": generation_time,
    }

if __name__ == "__main__":
    generate_future_work()