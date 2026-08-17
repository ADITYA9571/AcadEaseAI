import streamlit as st
from ollama import chat
import pymupdf  # PyMuPDF
import json
import re
import time

# STREAMLIT UI
st.set_page_config(
    page_title="Smart Paper Reader",
    layout="wide"
)

st.title("Smart Paper Reader")
st.write(
    "Upload a research paper and extract structured information "
    "using NLP and a local LLM."
)

# PDF TEXT EXTRACTION
def extract_pdf_text(pdf_bytes):
    """
    Extract text from the uploaded PDF while preserving page numbers.
    """
    document = pymupdf.open(stream=pdf_bytes, filetype="pdf")
    pages = []

    for page_number, page in enumerate(document, start=1):
        text = page.get_text("text")
        if text.strip():
            pages.append({
                "page": page_number,
                "text": text.strip()
            })

    document.close()
    return pages

# TEXT CHUNKING
def create_chunks(pages, max_chars=12000):
    """
    Combine pages into manageable chunks.
    Page numbers are preserved so the LLM can provide evidence for extracted information.
    """

    chunks = []
    current_chunk = ""
    current_pages = []

    for page in pages:
        page_text = (
            f"\n\n--- PAGE {page['page']} ---\n"
            f"{page['text']}"
        )
        if len(current_chunk) + len(page_text) > max_chars:
            if current_chunk:
                chunks.append({
                    "pages": current_pages,
                    "text": current_chunk
                })
            current_chunk = page_text
            current_pages = [page["page"]]
        else:
            current_chunk += page_text
            current_pages.append(page["page"])

    if current_chunk:
        chunks.append({
            "pages": current_pages,
            "text": current_chunk
        })
    return chunks

# PROMPT BUILDER
def build_prompt(paper_text):
    """
    Build the extraction prompt.
    """
    prompt_file = "v2.txt"

    with open(prompt_file, "r", encoding="utf-8") as file:
        prompt_template = file.read()

    return prompt_template.replace("{paper}", paper_text)

# LLM CALL
def get_response(prompt):
    """
    Send the paper text to the local Mistral model.
    """
    response = chat(
        model="mistral:7b",
        messages=[
            {
                "role": "system",
                "content": (
                    "You are a research paper information extraction assistant. Extract only information supported by the provided document."
                )
            },
            {
                "role": "user",
                "content": prompt
            }
        ],
        options={
            "temperature": 0
        }
    )
    return response["message"]["content"].strip()

# JSON EXTRACTION
def clean_json_response(response):
    """
    Remove markdown code fences if the model returns them.
    """
    response = response.strip()
    response = re.sub(
        r"^```json\s*",
        "",
        response,
        flags=re.IGNORECASE
    )
    response = re.sub(
        r"^```\s*",
        "",
        response
    )
    response = re.sub(
        r"\s*```$",
        "",
        response
    )
    return response.strip()

# MAIN APPLICATION
uploaded_file = st.file_uploader(
    "Upload your research paper",
    type=["pdf"]
)

if uploaded_file is not None:
    st.success(f"Uploaded: {uploaded_file.name}")
    # Read PDF
    pdf_bytes = uploaded_file.read()
    # Measure PDF parsing time
    parse_start = time.perf_counter()
    # Extract text
    with st.spinner("Extracting text from PDF..."):
        pages = extract_pdf_text(pdf_bytes)
    parse_time = time.perf_counter() - parse_start
    if not pages:
        st.error(
            "No readable text was found in this PDF. "
            "It may be a scanned/image-only document."
        )
        st.stop()

    st.success(
        f"Extracted text from {len(pages)} pages."
    )
    st.info(
        f"PDF parsing time: {parse_time:.2f} seconds"
    )
 
    # CREATE CHUNKS
    chunks = create_chunks(pages)
    st.info(
        f"Paper divided into {len(chunks)} processing chunk(s)."
    )
 
    # PROCESS PAPER
    if st.button("Analyze Research Paper"):
        total_start = time.perf_counter() 
        all_results = []
        progress_bar = st.progress(0)
        for index, chunk in enumerate(chunks):
            st.write(
                f"Processing pages "
                f"{chunk['pages'][0]}–{chunk['pages'][-1]}..."
            )
            prompt = build_prompt(
                chunk["text"]
            )

            try:
                response = get_response(prompt)
                cleaned_response = clean_json_response(
                    response
                )
                result = json.loads(
                    cleaned_response
                )
                all_results.append(result)

            except json.JSONDecodeError:
                st.warning(
                    f"Could not parse the LLM response "
                    f"for chunk {index + 1}."
                )
                st.code(response)

            except Exception as e:
                st.error(
                    f"Error processing chunk "
                    f"{index + 1}: {e}"
                )

            progress_bar.progress(
                (index + 1) / len(chunks)
            )

         # Calculate total processing time
        total_time = time.perf_counter() - total_start

        st.success(
            f"Total analysis time: {total_time:.2f} seconds"
        )


        # DISPLAY RESULTS
        if all_results:
            st.subheader("Extracted Information")
            # For now display every chunk result.
            # Later we can add a consolidation step.

            for index, result in enumerate(all_results):
                st.markdown(
                    f"### Chunk {index + 1}"
                )
                st.json(result)

        else:
            st.error(
                "No information could be extracted."
            )
