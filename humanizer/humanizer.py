'''
import ollama


def humanize_text(text):
    prompt = f"""
Rewrite the following text in natural, simple human language.

Rules:
- Keep the EXACT original meaning.
- Do NOT add new information.
- Do NOT explain or expand the content.
- Keep approximately the SAME length.
- Only rewrite the given text naturally.
- Return ONLY the rewritten text.

Text:
{text}
"""

    response = ollama.chat(
    model="mistral",
    messages=[
        {
            "role": "user",
            "content": prompt
        }
    ],
    options={
        "num_predict": 150,
        "temperature": 0.7
    }
)

    return response["message"]["content"]


if __name__ == "__main__":

    text = input("Enter text to humanize:\n")

    result = humanize_text(text)

    print("\n========== HUMANIZED TEXT ==========\n")
    print(result)


import ollama
from difflib import SequenceMatcher


def calculate_similarity(text1, text2):
    """
    Calculates similarity percentage between two texts.
    """
    similarity = SequenceMatcher(
        None,
        text1.lower(),
        text2.lower()
    ).ratio()

    return round(similarity * 100, 2)


def humanize_text(text):
    prompt = f"""
Rewrite the following text in natural, simple human language.

Rules:
- Keep the EXACT original meaning.
- Do NOT add new information.
- Do NOT explain or expand the content.
- Keep approximately the SAME length.
- Only rewrite the given text naturally.
- Return ONLY the rewritten text.

Text:
{text}
"""

    response = ollama.chat(
        model="mistral",
        messages=[
            {
                "role": "user",
                "content": prompt
            }
        ],
        options={
            "num_predict": 1500,
            "temperature": 0.8
        }
    )

    return response["message"]["content"]


if __name__ == "__main__":

    print("Enter text to humanize.")
print("Paste your complete text. Type END on a new line when finished:\n")

lines = []

while True:
    line = input()
    if line.strip() == "END":
        break
    lines.append(line)

text = "\n".join(lines)

    print("\nProcessing... Please wait.\n")

    # BEFORE HUMANIZING
    before_score = calculate_similarity(text, text)

    # HUMANIZE TEXT
    result = humanize_text(text)

    # AFTER HUMANIZING
    after_score = calculate_similarity(text, result)

    print("\n========== BEFORE HUMANIZING ==========")
    print("Original Text:")
    print(text)
    print(f"\nSimilarity Score: {before_score}%")

    print("\n========== HUMANIZED TEXT ==========\n")
    print(result)

    print("\n========== AFTER HUMANIZING ==========")

    print(f"Similarity with Original Text: {after_score}%")
'''

import ollama
import time
from difflib import SequenceMatcher


def calculate_similarity(text1, text2):
    """
    Calculates similarity percentage between two texts.
    """
    similarity = SequenceMatcher(
        None,
        text1.lower(),
        text2.lower()
    ).ratio() * 100

    return round(similarity, 2)

def count_words(text):
    return len(text.split())


def humanize_text(text):
    """
    Sends the text to Mistral through Ollama
    and returns a humanized version.
    """

    prompt = f"""
Rewrite the following text in natural, simple, human-like language.

Rules:
- Keep the EXACT original meaning.
- Do NOT add new information.
- Do NOT explain or expand the content.
- Keep approximately the SAME length.
- Improve readability and natural flow.
- Return ONLY the rewritten text.
- Do not include headings or explanations.

Text:
{text}
"""

    response = ollama.chat(
        model="mistral",
        messages=[
            {
                "role": "user",
                "content": prompt
            }
        ],
        options={
            "num_predict": 1500,
            "temperature": 0.7
        }
    )

    return response["message"]["content"]


if __name__ == "__main__":

    # TAKE MULTILINE INPUT
    print("\nPaste your complete text.")
    print("Type END on a new line when you are finished.\n")

    lines = []
    while True:
        line = input()
        
        if line.strip() == "END":
                break

        lines.append(line)

text = "\n".join(lines)

print("\nProcessing... Please wait.\n")

    # HUMANIZE TEXT
    # HUMANIZE TEXT
start_time = time.time()

input_word_count = count_words(text)

result = humanize_text(text)

end_time = time.time()
processing_time = end_time - start_time

    # CALCULATE SIMILARITY
output_word_count = count_words(result)

length_ratio = output_word_count / input_word_count

similarity_score = calculate_similarity(text, result)

    # DISPLAY RESULTS
print("\n" + "=" * 50)
print("ORIGINAL TEXT")
print("=" * 50)
print(text)

print("\n" + "=" * 50)
print("HUMANIZED TEXT")
print("=" * 50)
print(result)

print("\n" + "=" * 50)
print("SIMILARITY ANALYSIS")
print("=" * 50)

print(f"Input Word Count: {input_word_count}")
print(f"Output Word Count: {output_word_count}")
print(f"Output/Input Length Ratio: {length_ratio:.2f}")
print(f"Similarity with Original Text: {similarity_score}%")
print(f"Time taken to humanize: {processing_time:.2f} seconds")

with open("humanizer_result.txt", "a", encoding="utf-8") as file:
    file.write("ORIGINAL TEXT\n")
    file.write("=" * 50 + "\n")
    file.write(text + "\n\n")

    file.write("HUMANIZED TEXT\n")
    file.write("=" * 50 + "\n")
    file.write(result + "\n\n")

    file.write("SIMILARITY ANALYSIS\n")
    file.write("=" * 50 + "\n")
    file.write(f"Input Word Count: {input_word_count}\n")
    file.write(f"Output Word Count: {output_word_count}\n")
    file.write(f"Output/Input Length Ratio: {length_ratio:.2f}\n")
    file.write(f"Similarity with Original Text: {similarity_score}%\n")
    file.write(f"Time taken to humanize: {processing_time:.2f} seconds\n")

print("\nResult saved to humanizer_result.txt")  