import pymupdf
import time
from pathlib import Path


# -----------------------------
# File paths
# -----------------------------

pdf_path = Path("module1/input/paper.pdf")
output_path = Path("module1/output/extracted_text.txt")


# -----------------------------
# Check whether PDF exists
# -----------------------------

if not pdf_path.exists():
    print(f"Error: PDF not found at {pdf_path}")
    exit()


# -----------------------------
# Start PDF parsing timer
# -----------------------------

start_time = time.perf_counter()


# -----------------------------
# Open and extract PDF text
# -----------------------------

document = pymupdf.open(pdf_path)

extracted_text = ""

for page_number, page in enumerate(document, start=1):
    text = page.get_text()
    extracted_text += f"\n\n--- Page {page_number} ---\n\n"
    extracted_text += text


document.close()


# -----------------------------
# Stop PDF parsing timer
# -----------------------------

end_time = time.perf_counter()

parsing_time = end_time - start_time


# -----------------------------
# Save extracted text
# -----------------------------

output_path.parent.mkdir(parents=True, exist_ok=True)

output_path.write_text(
    extracted_text,
    encoding="utf-8"
)


# -----------------------------
# Display results
# -----------------------------

print("\n========== PDF PARSER ==========")
print(f"PDF: {pdf_path}")
print(f"Characters extracted: {len(extracted_text)}")
print(f"PDF parsing time: {parsing_time:.4f} seconds")
print(f"Extracted text saved to: {output_path}")