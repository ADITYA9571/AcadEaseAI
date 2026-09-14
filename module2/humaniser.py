from ollama import chat
import time
import json
import os
from datetime import datetime

import textstat
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity


# ============================================================
# 1. USER INPUT
# ============================================================

text = input("Enter your text: ").strip()

if not text:
    print("\nError: No text was entered.")
    exit()


# ============================================================
# 2. ORIGINAL TEXT
# ============================================================

print("\n===== ORIGINAL TEXT =====")
print(text)


# ============================================================
# 3. ORIGINAL WORD COUNT
# ============================================================

original_words = len(text.split())
print("\nOriginal Words:", original_words)


# ============================================================
# 4. OUTPUT LENGTH TARGET
# ============================================================

target_min_words = int(original_words * 0.90)
target_max_words = int(original_words * 1.10)


# ============================================================
# 5. OUTPUT TOKEN LIMIT
# ============================================================

# NOTE: num_predict is just an UPPER CAP on how many tokens the
# model is ALLOWED to generate. It does NOT force the model to
# actually generate that many. A small model like gemma3:1b will
# happily stop early and summarize unless the prompt explicitly
# forbids it (see prompt below). We still give generous headroom
# (words * 1.6) so a properly-instructed full rewrite has room to
# finish without getting cut off.
num_predict = max(256, int(original_words * 1.6))


# ============================================================
# 5b. SPLIT ORIGINAL INTO PARAGRAPHS (used to force full coverage)
# ============================================================

# Small models skip/summarize sections unless they are explicitly
# told how many paragraphs exist and that each one is mandatory.
# We split on blank lines OR on sentence boundaries if the text has
# no blank lines (as in your case, since it's one big block).
raw_paragraphs = [p.strip() for p in text.split("\n") if p.strip()]

if len(raw_paragraphs) <= 1:
    # Text has no line breaks -> split on ".<capital letter>" boundaries
    # that look like new topic sentences, as a rough paragraph proxy.
    import re
    raw_paragraphs = re.split(r'(?<=[a-z])\.(?=[A-Z])', text)
    raw_paragraphs = [p.strip().rstrip(".") + "." for p in raw_paragraphs if p.strip()]

paragraph_count = len(raw_paragraphs)


# ============================================================
# 6. HUMANISATION PROMPT (SHORT BUT ANTI-SUMMARIZATION)
# ============================================================

# This is a middle ground: much shorter than the original ~250 line
# prompt (so prefill is still fast), but it keeps the ONE instruction
# that small models actually need to not silently drop sections -
# an explicit paragraph count + "do not stop early" reminder.

prompt = f"""Rewrite the text below in simple, natural, fluent English.

This is FULL PARAPHRASING, NOT summarization. The text below has
{paragraph_count} paragraphs/sections. You MUST rewrite ALL {paragraph_count}
of them, in the same order, keeping every fact, number, example and detail.
Do NOT skip any paragraph. Do NOT stop early. Do NOT compress multiple
paragraphs into a short summary. The last paragraph you rewrite must
correspond to the LAST paragraph below (the conclusion).

Do not add your own intro/conclusion or mention rewriting.
Target length: {target_min_words}-{target_max_words} words (original: {original_words} words).
Return ONLY the rewritten text, starting directly with the first paragraph.

TEXT ({paragraph_count} paragraphs, separated by blank lines):

{chr(10).join(chr(10) + p for p in raw_paragraphs)}
"""


# ============================================================
# 7. HUMANISE USING GEMMA 3 1B (tuned options for speed)
# ============================================================

print("\n===== PROCESSING =====")
print("Using Gemma 3 1B (optimized)...")
print("Maximum output tokens:", num_predict)
print("Target output words:", target_min_words, "-", target_max_words)

start_time = time.perf_counter()

try:
    response = chat(
        model="gemma3:1b",
        messages=[
            {"role": "user", "content": prompt}
        ],
        options={
            "temperature": 0,
            "num_predict": num_predict,
            # num_ctx tight to actual need -> avoids allocating a huge
            # context window that slows down prefill on small models.
            "num_ctx": min(8192, int((num_predict + len(prompt.split())) * 1.5) + 256),
            # Slightly restrict sampling search space -> faster + more
            # deterministic since temperature is already 0.
            "top_k": 20,
            "top_p": 0.9,
            "repeat_penalty": 1.1,
        },
        keep_alive=-1,   # keep model loaded in memory between runs
    )
except Exception as e:
    print("\nError while running Gemma 3 1B:")
    print(e)
    exit()

end_time = time.perf_counter()
processing_time = end_time - start_time


# ============================================================
# 8. GET HUMANISED TEXT
# ============================================================

humanised_text = response["message"]["content"].strip()


# ============================================================
# 9. REMOVE UNNECESSARY INTRODUCTION (compact cleanup)
# ============================================================

unwanted_prefixes = [
    "here's a rewritten version of the text in simple, natural, and clear english:",
    "here is a rewritten version of the text in simple, natural, and clear english:",
    "here's a rewritten version of the text:",
    "here is a rewritten version of the text:",
    "here's the rewritten text:",
    "here is the rewritten text:",
    "here's the paraphrased text:",
    "here is the paraphrased text:",
    "the rewritten text is:",
    "the rewritten version is:",
]

lower_text = humanised_text.lower()
for prefix in unwanted_prefixes:
    if lower_text.startswith(prefix):
        humanised_text = humanised_text[len(prefix):].strip()
        break

# Fallback: if it still starts with a "here is/here's ... :" style
# meta intro, strip up to the first colon.
lower_text = humanised_text.lower()
if lower_text.startswith("here") and ":" in humanised_text[:120]:
    colon_position = humanised_text.find(":")
    humanised_text = humanised_text[colon_position + 1:].strip()

if not humanised_text:
    print("\nError: Gemma returned empty text.")
    exit()


# ============================================================
# 10. HUMANISED TEXT
# ============================================================

print("\n===== HUMANISED TEXT =====")
print(humanised_text)
print("\nProcessing Time:", round(processing_time, 2), "seconds")


# ============================================================
# 11. WORD COUNT
# ============================================================

humanised_words = len(humanised_text.split())

print("\n===== WORD COUNT =====")
print("Original Words   :", original_words)
print("Humanised Words  :", humanised_words)


# ============================================================
# 12. OUTPUT LENGTH CHECK
# ============================================================

length_ratio = humanised_words / original_words

print("\n===== LENGTH CHECK =====")
print("Target Minimum Words :", target_min_words)
print("Target Maximum Words :", target_max_words)
print("Output Length Ratio  :", round(length_ratio, 2))

if humanised_words < target_min_words:
    print("Warning: Output is shorter than the target range.")
elif humanised_words > target_max_words:
    print("Warning: Output is longer than the target range.")
else:
    print("Output length is within the target range.")


# ============================================================
# 13. READABILITY
# ============================================================

original_readability = textstat.flesch_reading_ease(text)
humanised_readability = textstat.flesch_reading_ease(humanised_text)

print("\n===== READABILITY =====")
print("Original Readability  :", round(original_readability, 2))
print("Humanised Readability :", round(humanised_readability, 2))


# ============================================================
# 14. VOCABULARY DIVERSITY
# ============================================================

def vocabulary_diversity(t):
    words = t.lower().split()
    words = [w.strip(".,!?;:()[]{}\"'") for w in words if w.strip()]
    if not words:
        return 0
    return len(set(words)) / len(words)


original_vocab = vocabulary_diversity(text)
humanised_vocab = vocabulary_diversity(humanised_text)

print("\n===== VOCABULARY DIVERSITY =====")
print("Original Vocabulary Diversity  :", round(original_vocab, 2))
print("Humanised Vocabulary Diversity :", round(humanised_vocab, 2))


# ============================================================
# 15. REPETITION
# ============================================================

def repetition_score(t):
    words = t.lower().split()
    if len(words) < 2:
        return 0
    repeated_words = len(words) - len(set(words))
    return (repeated_words / len(words)) * 100


original_repetition = repetition_score(text)
humanised_repetition = repetition_score(humanised_text)

print("\n===== REPETITION =====")
print("Original Repetition  :", round(original_repetition, 2), "%")
print("Humanised Repetition :", round(humanised_repetition, 2), "%")


# ============================================================
# 16. TEXT SIMILARITY
# ============================================================

vectorizer = TfidfVectorizer()
vectors = vectorizer.fit_transform([text, humanised_text])
similarity = cosine_similarity(vectors[0], vectors[1])[0][0] * 100

print("\n===== TEXT SIMILARITY =====")
print("Text Similarity :", round(similarity, 2), "%")


# ============================================================
# 17. PROCESSING SPEED
# ============================================================

processing_speed = (humanised_words / processing_time) if processing_time > 0 else 0

print("\n===== PROCESSING SPEED =====")
print("Processing Speed :", round(processing_speed, 2), "words/second")


# ============================================================
# 18. SAVE RESULT DATA
# ============================================================

result = {
    "run_timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
    "model": "gemma3:1b",
    "chunking": False,
    "max_output_tokens": num_predict,
    "target_min_words": target_min_words,
    "target_max_words": target_max_words,
    "original_text": text,
    "humanised_text": humanised_text,
    "original_words": original_words,
    "humanised_words": humanised_words,
    "processing_time_seconds": round(processing_time, 2),
    "processing_speed_words_per_second": round(processing_speed, 2),
    "output_length_ratio": round(length_ratio, 2),
    "readability": {
        "original": round(original_readability, 2),
        "humanised": round(humanised_readability, 2),
    },
    "vocabulary_diversity": {
        "original": round(original_vocab, 2),
        "humanised": round(humanised_vocab, 2),
    },
    "repetition_percentage": {
        "original": round(original_repetition, 2),
        "humanised": round(humanised_repetition, 2),
    },
    "text_similarity_percentage": round(similarity, 2),
}


# ============================================================
# 19. CREATE RESULTS FOLDER + SAVE JSON
# ============================================================

results_folder = os.path.join("module2", "results")
os.makedirs(results_folder, exist_ok=True)

timestamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
output_file = os.path.join(results_folder, f"humaniser_result_{timestamp}.json")

with open(output_file, "w", encoding="utf-8") as file:
    json.dump(result, file, indent=4, ensure_ascii=False)

print("\n===== RESULT SAVED =====")
print("File:", output_file)


# ============================================================
# 20. FINAL SUMMARY
# ============================================================

print("\n========================================")
print("          HUMANISER SUMMARY")
print("========================================")
print("Model                :", "Gemma 3 1B")
print("Chunking             :", "Disabled")
print("Max Output Tokens    :", num_predict)
print("Target Word Range    :", target_min_words, "-", target_max_words)
print("Original Words       :", original_words)
print("Humanised Words      :", humanised_words)
print("Processing Time      :", round(processing_time, 2), "seconds")
print("Processing Speed     :", round(processing_speed, 2), "words/second")
print("Readability          :", round(original_readability, 2), "->", round(humanised_readability, 2))
print("Vocabulary Diversity :", round(original_vocab, 2), "->", round(humanised_vocab, 2))
print("Repetition           :", round(original_repetition, 2), "% ->", round(humanised_repetition, 2), "%")
print("Text Similarity      :", round(similarity, 2), "%")
print("Output Length Ratio  :", round(length_ratio, 2))
print("Result File          :", output_file)
print("========================================")