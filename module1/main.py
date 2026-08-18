import time

from pdf_reader import extract_text_from_pdf
from title_extractor import extract_title
from abstract_extractor import extract_abstract
from author_extractor import extract_authors
from year_extractor import extract_year
from keyword_extractor import extract_keywords
from section_extractor import extract_sections
from limitation_extractor import extract_limitations
from research_gap_extractor import extract_research_gaps
from summary_generator import create_summary


def save_text(path, content):
    with open(path, "w", encoding="utf-8") as file:
        file.write(content)


def save_list(path, items):
    with open(path, "w", encoding="utf-8") as file:
        for item in items:
            file.write(item + "\n")


def main():

    total_start = time.perf_counter()

    print("\n========================================")
    print("       RESEARCHGAP AI - MODULE 1")
    print("========================================")

    # -----------------------------------
    # STEP 1: PDF PATH
    # -----------------------------------

    pdf_path = input("\nEnter PDF path: ").strip()

    # -----------------------------------
    # STEP 2: PDF TEXT EXTRACTION
    # -----------------------------------

    print("\n[1/10] Extracting PDF text...")

    text, parsing_time = extract_text_from_pdf(pdf_path)

    save_text("module1/extracted_text.txt", text)

    print("✓ PDF text extracted")
    print(f"✓ Parsing time: {parsing_time:.4f} seconds")

    # -----------------------------------
    # STEP 3: TITLE
    # -----------------------------------

    print("\n[2/10] Extracting title...")

    title = extract_title(text)

    save_text("module1/title.txt", title)

    print(f"✓ Title: {title}")

    # -----------------------------------
    # STEP 4: AUTHORS
    # -----------------------------------

    print("\n[3/10] Extracting authors...")

    authors = extract_authors(text)

    save_list("module1/authors.txt", authors)

    if authors:
        for author in authors:
            print(f"✓ {author}")
    else:
        print("⚠ No authors found")

    # -----------------------------------
    # STEP 5: PUBLICATION YEAR
    # -----------------------------------

    print("\n[4/10] Extracting publication year...")

    year = extract_year(pdf_path, text)

    save_text("module1/year.txt", year)

    print(f"✓ Publication year: {year}")

    # -----------------------------------
    # STEP 6: ABSTRACT
    # -----------------------------------

    print("\n[5/10] Extracting abstract...")

    abstract = extract_abstract(text)

    save_text("module1/abstract.txt", abstract)

    if abstract != "Abstract not found":
        print("✓ Abstract extracted")
    else:
        print("⚠ Abstract not found")

    # -----------------------------------
    # STEP 7: KEYWORDS
    # -----------------------------------

    print("\n[6/10] Extracting keywords...")

    keywords = extract_keywords(text)

    save_list("module1/keywords.txt", keywords)

    if keywords:
        for keyword in keywords:
            print(f"✓ {keyword}")
    else:
        print("⚠ No keywords found")

    # -----------------------------------
    # STEP 8: SECTIONS
    # -----------------------------------

    print("\n[7/10] Extracting paper sections...")

    sections = extract_sections(text)

    with open("module1/sections.txt", "w", encoding="utf-8") as file:

        for section_name, content in sections.items():
            file.write(f"\n===== {section_name} =====\n")
            file.write(content)
            file.write("\n\n")

    print(f"✓ {len(sections)} sections extracted")

    # -----------------------------------
    # STEP 9: LIMITATIONS
    # -----------------------------------

    print("\n[8/10] Extracting research limitations...")

    limitations = extract_limitations(text)

    with open("module1/limitations.txt", "w", encoding="utf-8") as file:

        for i, limitation in enumerate(limitations, start=1):
            file.write(f"{i}. {limitation}\n\n")

    print(f"✓ {len(limitations)} limitations identified")

    # -----------------------------------
    # STEP 10: RESEARCH GAPS
    # -----------------------------------

    print("\n[9/10] Identifying research gaps...")

    research_gaps = extract_research_gaps()

    with open("module1/research_gaps.txt", "w", encoding="utf-8") as file:

        for i, gap in enumerate(research_gaps, start=1):
            file.write(f"{i}. {gap}\n\n")

    print(f"✓ {len(research_gaps)} research gaps identified")

    # -----------------------------------
    # STEP 11: SUMMARY
    # -----------------------------------

    print("\n[10/10] Generating final summary...")

    summary = create_summary()

    save_text("module1/summary.txt", summary)

    print("✓ Summary generated")

    # -----------------------------------
    # CALCULATE EXECUTION TIME
    # -----------------------------------

    total_end = time.perf_counter()
    total_time = total_end - total_start

    # -----------------------------------
    # SAVE COMPLETE MODULE 1 OUTPUT
    # -----------------------------------

    output_report = f"""
========================================
       RESEARCHGAP AI - MODULE 1
          FINAL OUTPUT REPORT
========================================

PDF FILE:
{pdf_path}

========================================
TITLE
========================================

{title}

========================================
AUTHORS
========================================

{chr(10).join(authors)}

========================================
PUBLICATION YEAR
========================================

{year}

========================================
KEYWORDS
========================================

{chr(10).join(keywords)}

========================================
ABSTRACT
========================================

{abstract}

========================================
RESEARCH LIMITATIONS
========================================

{chr(10).join(
    f"{i}. {limitation}"
    for i, limitation in enumerate(limitations, start=1)
)}

========================================
RESEARCH GAPS
========================================

{chr(10).join(
    f"{i}. {gap}"
    for i, gap in enumerate(research_gaps, start=1)
)}

========================================
PAPER SECTIONS
========================================
"""

    for section_name, content in sections.items():
        output_report += f"\n--- {section_name} ---\n"
        output_report += content
        output_report += "\n"

    output_report += f"""
========================================
EXECUTION INFORMATION
========================================

PDF parsing time:
{parsing_time:.4f} seconds

Total execution time:
{total_time:.4f} seconds

========================================
        MODULE 1 COMPLETED
========================================
"""

    save_text(
        "module1/module1_output.txt",
        output_report
    )

    # -----------------------------------
    # FINAL TERMINAL OUTPUT
    # -----------------------------------

    print("\n========================================")
    print("       MODULE 1 COMPLETED")
    print("========================================")

    print("\nGenerated files:")

    print("✓ extracted_text.txt")
    print("✓ title.txt")
    print("✓ authors.txt")
    print("✓ year.txt")
    print("✓ abstract.txt")
    print("✓ keywords.txt")
    print("✓ sections.txt")
    print("✓ limitations.txt")
    print("✓ research_gaps.txt")
    print("✓ summary.txt")
    print("✓ module1_output.txt")

    print(f"\nTotal execution time: {total_time:.4f} seconds")

    print("\n✓ Complete output saved to:")
    print("  module1/module1_output.txt")

    print("\n========================================")
    print("        RESEARCHGAP AI READY")
    print("========================================")


if __name__ == "__main__":
    main()