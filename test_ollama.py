import ollama
import time

start_time = time.perf_counter()

response = ollama.chat(
    model="mistral",
    messages=[
        {
            "role": "user",
            "content": (
                "You are an AI assistant working with Large Language Models. "
                "Here, LLM means Large Language Model, NOT Master of Laws. "
                "Explain what a Large Language Model is in simple terms "
                "for a computer science student."
            )
        }
    ]
)

end_time = time.perf_counter()

llm_time = end_time - start_time

print("\n========== MISTRAL RESPONSE ==========\n")
print(response["message"]["content"])

print("\n========== BENCHMARK ==========")
print(f"LLM response time: {llm_time:.2f} seconds")