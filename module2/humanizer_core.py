import time
import re
from typing import Tuple, List, Dict
from ollama import chat
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

# Configuration
MODEL = "Gemma3:4b"
MAX_WORDS = 5000
MAX_ADVERSARIAL_LOOPS = 3
TARGET_VARIANCE = 25.0

# Words and phrases checked by the discriminator
AI_SLOP_WORDS = [
    r"\bdelve\b",
    r"\btapestry\b",
    r"\btestament\b",
    r"\bbeacon\b",
    r"\bfurthermore\b",
    r"\bmoreover\b",
    r"\bit is worth noting\b",
    r"\bvital role\b",
    r"\bin conclusion\b",
    r"\bpivotal\b",
    r"\bfostering\b",
    r"\bseamlessly\b",
    r"\bunderscore\b",
    r"\bintricate\b",
    r"\badditionally\b",
]

# Helper 1: Count words
def count_words(text: str) -> int:
    return len(text.split())

# Helper 2: Calculate similarity between two texts
def calculate_text_similarity(text1: str, text2: str) -> float:
    try:
        vectorizer = TfidfVectorizer()
        vectors = vectorizer.fit_transform([text1, text2])
        return float(cosine_similarity(vectors[0], vectors[1])[0][0] * 100)
    except Exception:
        return 0.0

# Helper 3: Calculate vocabulary diversity
def calculate_vocabulary_diversity(text: str) -> float:
    words = re.findall(r"\b[a-zA-Z]+\b", text.lower())
    if not words:
        return 0.0
    return (len(set(words)) / len(words)) * 100

# Helper 4: Calculate repetition percentage
def calculate_repetition(text: str) -> float:
    words = re.findall(r"\b[a-zA-Z]+\b", text.lower())
    if not words:
        return 0.0
    return ((len(words) - len(set(words))) / len(words)) * 100

# Helper 5: Calculate Flesch Reading Ease
def calculate_readability(text: str) -> float:
    words = re.findall(r"\b[a-zA-Z]+\b", text)
    if not words:
        return 0.0
    sentences = [sentence for sentence in re.split(r"[.!?]+", text) if sentence.strip()]
    if not sentences:
        return 0.0
    word_count = len(words)
    sentence_count = len(sentences)
    syllable_count = 0

    for word in words:
        word = word.lower()
        vowels = "aeiouy"
        syllables = 0
        prev_vowel = False
        for char in word:
            is_vowel = char in vowels
            if is_vowel and not prev_vowel:
                syllables += 1
            prev_vowel = is_vowel

        if word.endswith("e") and syllables > 1:
            syllables -= 1
        syllable_count += max(1, syllables)
    words_per_sentence = word_count / sentence_count
    syllables_per_word = syllable_count / word_count
    return 206.835 - (1.015 * words_per_sentence) - (84.6 * syllables_per_word)

# Discriminator: Evaluate generated text
class Discriminator:
    @staticmethod
    def evaluate(text: str) -> Tuple[bool, Dict, List[str]]:
        feedback_points = []
        # 1. Check for overused phrases
        found_slop = []
        for pattern in AI_SLOP_WORDS:
            if re.search(pattern, text, re.IGNORECASE):
                found_slop.append(pattern.replace(r"\b", ""))

        if found_slop:
            feedback_points.append(
                "Remove or replace these overused phrases: "
                + ", ".join(found_slop)
                + "."
            )

        # 2. Calculate sentence-length variance
        sentences = [
            sentence.strip()
            for sentence in re.split(r"[.!?]+", text)
            if sentence.strip()
        ]

        sentence_lengths = [len(sentence.split()) for sentence in sentences]
        variance = 0.0
        if sentence_lengths:
            avg_len = sum(sentence_lengths) / len(sentence_lengths)
            variance = sum(
                (length - avg_len) ** 2 for length in sentence_lengths
            ) / len(sentence_lengths)

        if variance < TARGET_VARIANCE:
            feedback_points.append(
                "Sentence lengths are too uniform (robotic). "
                "Mix very short sentences (3-6 words) with long descriptive ones."
            )
        metrics = {
                    "slop_count": len(found_slop),
                    "variance": round(variance, 2),
                    "sentence_count": len(sentences),
                }
        passed = (len(found_slop) == 0) and (variance >= TARGET_VARIANCE)
        return passed, metrics, feedback_points

def generate_humanized_text(
    user_text: str,
    temperature: float = 0.85,
    top_k: int = 70,
    top_p: float = 0.85,
    num_predict: int = 5000,
) -> Tuple[str, float, int]:

    if not isinstance(user_text, str):
        raise TypeError("Input text must be a string.")
    cleaned_text = user_text.strip()
    if not cleaned_text:
        raise ValueError("Please provide text to humanize.")

    word_count = count_words(cleaned_text)
    if word_count > MAX_WORDS:
        raise ValueError(
            f"Input contains {word_count} words. " f"Limit is {MAX_WORDS} words."
        )

    start_time = time.perf_counter()
    system_prompt = (
        "You are a human editor. Rewrite the provided text to make it sound completely authentic, casual, and fluid.\n"
        "STRICT RULES TO BYPASS DETECTORS:\n"
        "1. DO NOT preserve original sentence structure. Rearrange thoughts and order of ideas.\n"
        "2. EXTREME BURSTINESS: Alternate abruptly between short (3-6 words) and long, descriptive sentences.\n"
        "3. ELIMINATE CORPORATE SLOP: Never use words like 'delve', 'tapestry', 'testament', 'furthermore', 'pivotal', 'moreover'.\n"
        "4. NATURAL STYLE: Use active voice, natural contractions (don't, it's, can't), and direct language.\n"
        "5. Output ONLY the rewritten text without introductions or meta commentary."
    )

    current_draft = cleaned_text
    feedback = []
    iterations_run = 0

    for loop in range(1, MAX_ADVERSARIAL_LOOPS + 1):
        iterations_run = loop
        # Formulate prompt with targeted feedback if loop failed previously
        user_message = f"Please rewrite this text while keeping similar factual meaning:\n\n{current_draft}"
        if feedback:
            user_message += "\n\nCRITICAL REWRITE FIXES REQUIRED:\n" + "\n".join(
                f"- {f}" for f in feedback
            )

        response = chat(
            model=MODEL,
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_message},
            ],
            options={
                "temperature": max(temperature, 0.85),
                "top_k": top_k,
                "top_p": top_p,
                "num_predict": num_predict,
                "repeat_penalty": 1.20,
            },
        )

        candidate_text = response["message"]["content"].strip()
        if not candidate_text:
            raise RuntimeError(f"Ollama returned empty text on pass {loop}.")

        passed, metrics, feedback = Discriminator.evaluate(candidate_text)
        current_draft = candidate_text
        if passed:
            break

    elapsed_time = time.perf_counter() - start_time
    return current_draft, elapsed_time, iterations_run

def humanize_text(
    user_text: str,
    temperature: float = 0.85,
    top_k: int = 70,
    top_p: float = 0.85,
    num_predict: int = 5000,
) -> Dict:

    if not isinstance(user_text, str):
        raise TypeError("Input text must be a string.")

    cleaned_text = user_text.strip()
    if not cleaned_text:
        raise ValueError("Please provide text to humanize.")

    original_words = count_words(cleaned_text)
    humanized_text, processing_time, loops_used = generate_humanized_text(
        cleaned_text,
        temperature,
        top_k,
        top_p,
        num_predict,
    )

    humanized_words = count_words(humanized_text)

    # Calculate original and generated text metrics
    metrics = {
        "text_similarity": calculate_text_similarity(cleaned_text, humanized_text),
        "length_ratio": (
            humanized_words / original_words if original_words > 0 else 0.0
        ),
        "original_readability": calculate_readability(cleaned_text),
        "humanized_readability": calculate_readability(humanized_text),
        "original_vocabulary_diversity": (calculate_vocabulary_diversity(cleaned_text)),
        "humanized_vocabulary_diversity": (
            calculate_vocabulary_diversity(humanized_text)
        ),
        "original_repetition": calculate_repetition(cleaned_text),
        "humanized_repetition": calculate_repetition(humanized_text),
        "processing_speed": (
            humanized_words / processing_time if processing_time > 0 else 0.0
        ),
    }

    passed, discriminator_metrics, feedback = Discriminator.evaluate(humanized_text)

    return {
        "humanized_text": humanized_text,
        "processing_time": processing_time,
        "loops_used": loops_used,
        "discriminator_passed": passed,
        "discriminator_metrics": discriminator_metrics,
        "feedback": feedback,
        "metrics": metrics,
    }