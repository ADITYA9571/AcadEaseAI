import pymupdf
import time


def extract_text_from_pdf(pdf_path):
    start_time = time.perf_counter()

    doc = pymupdf.open(pdf_path)

    text = ""

    for page in doc:
        text += page.get_text()

    doc.close()

    end_time = time.perf_counter()
    parsing_time = end_time - start_time

    return text, parsing_time


if __name__ == "__main__":
    pdf_path = input("Enter PDF path: ")

    text, parsing_time = extract_text_from_pdf(pdf_path)

    with open("module1/extracted_text.txt", "w", encoding="utf-8") as file:
        file.write(text)

    print("\n===== PDF EXTRACTION SUCCESS =====")
    print("Extracted text saved to module1/extracted_text.txt")

    print("\n===== BENCHMARK =====")
    print(f"PDF parsing time: {parsing_time:.4f} seconds")