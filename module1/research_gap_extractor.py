import re


def extract_research_gaps():

    gaps = []

    # Read limitations
    with open("module1/limitations.txt", "r", encoding="utf-8") as file:
        limitations = file.read()

    # Read related work / sections
    with open("module1/sections.txt", "r", encoding="utf-8") as file:
        sections = file.read()

    # -------- GAP 1: SMALL DATASET --------

    if re.search(r"1530|small dataset|compact dataset", limitations, re.IGNORECASE):

        gaps.append(
            "The existing study uses a relatively small dataset of only "
            "1530 images, which may limit the generalization of the model "
            "to diverse real-world agricultural conditions."
        )

    # -------- GAP 2: LIMITED CLASSES --------

    if re.search(
        r"Healthy.*Powdery.*Rust|3 classes|three classes",
        limitations,
        re.IGNORECASE
    ):

        gaps.append(
            "The study focuses on only three classes: Healthy, Powdery, "
            "and Rust, leaving scope for detection of a wider range of "
            "crop diseases and crops."
        )

    # -------- GAP 3: RGB LIMITATION --------

    if re.search(
        r"RGB|multi-spectral",
        limitations,
        re.IGNORECASE
    ):

        gaps.append(
            "The current approach primarily relies on RGB images. "
            "The use of multispectral or other richer imaging techniques "
            "could provide additional disease-related information."
        )

    # -------- GAP 4: VISUAL CONFUSION --------

    if re.search(
        r"visual similarities|visual similarity|Healthy class",
        limitations,
        re.IGNORECASE
    ):

        gaps.append(
            "The model may face difficulty distinguishing healthy leaves "
            "from leaves showing early-stage disease symptoms because "
            "of their visual similarity."
        )

    # -------- GAP 5: REAL-WORLD GENERALIZATION --------

    if re.search(
        r"field|real-world|resource-constrained",
        sections,
        re.IGNORECASE
    ):

        gaps.append(
            "Further validation is required on diverse real-world field "
            "images containing variations in lighting, background, crop "
            "conditions, and image quality."
        )

    return gaps


if __name__ == "__main__":

    research_gaps = extract_research_gaps()

    print("\n===== RESEARCH GAPS =====")

    for i, gap in enumerate(research_gaps, start=1):
        print(f"\n{i}. {gap}")

    # Save research gaps
    with open(
        "module1/research_gaps.txt",
        "w",
        encoding="utf-8"
    ) as file:

        for i, gap in enumerate(research_gaps, start=1):
            file.write(f"{i}. {gap}\n\n")

    print("\nResearch gaps saved to module1/research_gaps.txt")