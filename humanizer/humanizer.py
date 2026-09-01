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
    