"""AI Humanizer using Ollama (Gemma3:4b) + Adversarial Loop + Streamlit"""

import time
import re
from typing import Tuple, List, Dict
import streamlit as st
from ollama import chat
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

# 1. PAGE CONFIGURATION
st.set_page_config(page_title="AI Humanizer", layout="centered")
st.title("AI Humanizer (Adversarial Loop)")
st.write(
    "Paste a paragraph. The app uses an adversarial loop with Gemma 3 4B "
    "to iteratively rewrite text until it satisfies humanization rules."
)
st.markdown("""
    > **Note:** Commercial detectors (like QuillBot) evaluate token perplexity and n-gram patterns. 
    > The adversarial loop enforces structural changes, high burstiness, and informal styling to bypass these classifiers.
    """)

# 2. CONFIGURATION
MODEL = "Gemma3:4b"
MAX_WORDS = 5000
MAX_ADVERSARIAL_LOOPS = 3
TARGET_VARIANCE = 25.0  # Burstiness threshold

# Anti-slop / AI word list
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

# 3. HELPER STATISTICAL & ANALYSIS FUNCTIONS
def count_words(text: str) -> int:
    return len(text.split())

def calculate_text_similarity(text1: str, text2: str) -> float:
    try:
        vectorizer = TfidfVectorizer()
        vectors = vectorizer.fit_transform([text1, text2])
        return float(cosine_similarity(vectors[0], vectors[1])[0][0] * 100)
    except Exception:
        return 0.0

def calculate_vocabulary_diversity(text: str) -> float:
    words = re.findall(r"\b[a-zA-Z]+\b", text.lower())
    if not words:
        return 0.0
    return (len(set(words)) / len(words)) * 100

def calculate_repetition(text: str) -> float:
    words = re.findall(r"\b[a-zA-Z]+\b", text.lower())
    if not words:
        return 0.0
    return ((len(words) - len(set(words))) / len(words)) * 100

def calculate_readability(text: str) -> float:
    """Flesch Reading Ease score."""
    words = re.findall(r"\b[a-zA-Z]+\b", text)
    if not words:
        return 0.0
    sentences = [s for s in re.split(r"[.!?]+", text) if s.strip()]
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
            is_v = char in vowels
            if is_v and not prev_vowel:
                syllables += 1
            prev_vowel = is_v
        if word.endswith("e") and syllables > 1:
            syllables -= 1
        syllable_count += max(1, syllables)
    words_per_sentence = word_count / sentence_count
    syllables_per_word = syllable_count / word_count
    return 206.835 - (1.015 * words_per_sentence) - (84.6 * syllables_per_word)

# 4. DISCRIMINATOR CLASS (EVALUATION ENGINE)
class Discriminator:
    @staticmethod
    def evaluate(text: str) -> Tuple[bool, Dict, List[str]]:
        feedback_points = []

        # 1. Slop check
        found_slop = []
        for pattern in AI_SLOP_WORDS:
            if re.search(pattern, text, re.IGNORECASE):
                found_slop.append(pattern.replace(r"\b", ""))
        if found_slop:
            feedback_points.append(
                f"Remove or replace these overused AI words: {', '.join(found_slop)}."
            )

        # 2. Burstiness check (Sentence Variance)
        sentences = [s.strip() for s in re.split(r"[.!?]+", text) if s.strip()]
        sentence_lengths = [len(s.split()) for s in sentences]
        variance = 0.0
        if sentence_lengths:
            avg_len = sum(sentence_lengths) / len(sentence_lengths)
            variance = sum((x - avg_len) ** 2 for x in sentence_lengths) / len(sentence_lengths)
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

# 5. GENERATOR FUNCTION WITH ADVERSARIAL LOOP
def generate_humanized_text(
    user_text: str, temperature: float, top_k: int, top_p: float, num_predict: int
    ) -> Tuple[str, float, int]:
    start_time = time.time()

    # Aggressive Anti-AI System Instructions
    system_prompt = (
        "You are a human editor. Rewrite the provided text to make it sound completely authentic, casual, and fluid.\n"
        "STRICT RULES TO BYPASS DETECTORS:\n"
        "1. DO NOT preserve original sentence structure. Rearrange thoughts and order of ideas.\n"
        "2. EXTREME BURSTINESS: Alternate abruptly between short (3-6 words) and long, descriptive sentences.\n"
        "3. ELIMINATE CORPORATE SLOP: Never use words like 'delve', 'tapestry', 'testament', 'furthermore', 'pivotal', 'moreover'.\n"
        "4. NATURAL STYLE: Use active voice, natural contractions (don't, it's, can't), and direct language.\n"
        "5. Output ONLY the rewritten text without introductions or meta commentary."
    )

    current_draft = user_text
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
                "temperature": max(temperature, 0.85),  # High temp forces less predictable token choices
                "top_k": top_k,
                "top_p": top_p,
                "num_predict": num_predict,
                "repeat_penalty": 1.20,
            },
        )
        candidate_text = response["message"]["content"].strip()

        # Evaluate candidate draft in Discriminator
        passed, metrics, feedback = Discriminator.evaluate(candidate_text)
        if passed:
            st.toast(f"Passed Adversarial Loop on Pass #{loop}!")
            current_draft = candidate_text
            break
        else:
            st.toast(f"Loop Pass #{loop} rejected. Applying feedback...")
            current_draft = candidate_text  # Carry forward improved draft to next pass

    elapsed_time = time.time() - start_time
    return current_draft, elapsed_time, iterations_run

# 6. STREAMLIT USER INTERFACE
prompt = st.text_area(
    "Paste your text here",
    height=250,
    placeholder="Paste your text in paragraph form...",
    help="Enter the text as a proper paragraph. Maximum input length is 5,000 words.",
)

st.subheader("Generation Controls")
temperature = st.slider("Temperature",0.0,1.0,0.85,0.05)
top_k = st.slider("Top-K", 1, 100, 70, 5)
top_p = st.slider("Top-P", 0.0, 1.0, 0.85, 0.05)
num_predict = st.slider("Max Output Tokens", 100, 5000, 5000, 100)

# 7. MAIN EXECUTION TRIGGER
if st.button("Humanize Text", use_container_width=True):
    cleaned_prompt = prompt.strip()
    if not cleaned_prompt:
        st.warning("Please paste some text before generating a response.")
    else:
        original_words = count_words(cleaned_prompt)
        if original_words > MAX_WORDS:
            st.error(
                f"Input contains {original_words} words. Limit is {MAX_WORDS} words."
            )
        else:
            with st.spinner("Running Adversarial Humanizer Loop..."):
                try:
                    humanised_text, processing_time, loops_used = (
                        generate_humanized_text(
                            cleaned_prompt, temperature, top_k, top_p, num_predict
                        )
                    )
                    humanised_words = count_words(humanised_text)
                    length_ratio = (
                        humanised_words / original_words if original_words > 0 else 0
                    )

                    # Metrics Calculation
                    orig_readability = calculate_readability(cleaned_prompt)
                    hum_readability = calculate_readability(humanised_text)
                    orig_vocab = calculate_vocabulary_diversity(cleaned_prompt)
                    hum_vocab = calculate_vocabulary_diversity(humanised_text)
                    orig_rep = calculate_repetition(cleaned_prompt)
                    hum_rep = calculate_repetition(humanised_text)
                    similarity = calculate_text_similarity(cleaned_prompt, humanised_text)
                    processing_speed = (humanised_words / processing_time if processing_time > 0 else 0)

                    # Output Display
                    st.subheader("Humanized Text Output")
                    st.text_area("Output", value=humanised_text, height=250)

                    # Performance Metrics
                    st.subheader("Adversarial Engine & Generation Statistics")
                    col1, col2, col3 = st.columns(3)
                    with col1:
                        st.metric(
                            "Adversarial Passes Used",
                            f"{loops_used} / {MAX_ADVERSARIAL_LOOPS}",
                        )
                    with col2:
                        st.metric("Generation Time", f"{processing_time:.2f}s")
                    with col3:
                        st.metric("Processing Speed", f"{processing_speed:.2f} w/s")

                    st.subheader("Text Analysis")
                    col1, col2 = st.columns(2)
                    with col1:
                        st.metric("Text Similarity", f"{similarity:.2f}%")
                    with col2:
                        st.metric("Output Length Ratio", f"{length_ratio:.2f}")

                    col3, col4 = st.columns(2)
                    with col3:
                        st.metric("Original Readability", f"{orig_readability:.2f}")
                    with col4:
                        st.metric("Humanized Readability", f"{hum_readability:.2f}")

                    col5, col6 = st.columns(2)
                    with col5:
                        st.metric("Original Vocab Diversity", f"{orig_vocab:.2f}%")
                    with col6:
                        st.metric("Humanized Vocab Diversity", f"{hum_vocab:.2f}%")

                    col7, col8 = st.columns(2)
                    with col7:
                        st.metric("Original Repetition", f"{orig_rep:.2f}%")
                    with col8:
                        st.metric("Humanized Repetition", f"{hum_rep:.2f}%")

                except Exception as e:
                    st.error("An error occurred during execution. Check terminal logs.")
                    st.exception(e)
