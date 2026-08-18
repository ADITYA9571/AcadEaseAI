document.addEventListener("DOMContentLoaded", () => {

    /* =========================
       NAVIGATION
    ========================= */

    const navItems = document.querySelectorAll(".nav-item");
    const sections = document.querySelectorAll(".page-section");
    const pageTitles = {
    dashboard: "Research Dashboard",
    papers: "Smart Paper Reader",
    comparison: "Paper Comparison",
    gaps: "Research Gap Detection",
    novelty: "Novelty Analyzer",
    future: "Future Work Generator",
    report: "Research Report"
};

    function showSection(sectionId) {

    sections.forEach(section => {
        section.classList.remove("active-section");
    });

    const target = document.getElementById(sectionId);

    if (target) {
        target.classList.add("active-section");
    }

    navItems.forEach(item => {
        item.classList.remove("active");

        if (item.dataset.section === sectionId) {
            item.classList.add("active");
        }
    });

    // Update top breadcrumb title
    const pageTitle = document.getElementById("pageTitle");

    if (pageTitle && pageTitles[sectionId]) {
        pageTitle.textContent = pageTitles[sectionId];
    }

    window.scrollTo({
        top: 0,
        behavior: "smooth"
    });
}


    navItems.forEach(item => {

        item.addEventListener("click", event => {

            event.preventDefault();

            showSection(item.dataset.section);

        });

    });

    /* =========================
   SEARCH
========================= */

const searchBtn = document.getElementById("searchBtn");

if (searchBtn) {

    searchBtn.addEventListener("click", () => {

        const searchTerm = prompt("What would you like to search?");

        if (!searchTerm || !searchTerm.trim()) {
            return;
        }

        const term = searchTerm.trim().toLowerCase();

        const text = document.body.innerText.toLowerCase();

        if (text.includes(term)) {
            alert(`"${searchTerm}" was found on this page.`);
        } else {
            alert(`"${searchTerm}" was not found.`);
        }

    });

}


    /* =========================
       MODULE CARDS
    ========================= */

    const moduleCards = document.querySelectorAll(".module-card");

    moduleCards.forEach(card => {

        card.addEventListener("click", () => {

            const target = card.dataset.target;

            if (target) {
                showSection(target);
            }

        });

    });


    /* =========================
       START ANALYSIS
    ========================= */

    const startAnalysis =
        document.getElementById("startAnalysis");

    if (startAnalysis) {

        startAnalysis.addEventListener("click", () => {

            showSection("papers");

        });

    }


    const newAnalysis =
        document.getElementById("newAnalysis");

    if (newAnalysis) {

        newAnalysis.addEventListener("click", () => {

            showSection("papers");

        });

    }


    /* =========================
       PAPER UPLOAD
    ========================= */

    const browseBtn =
        document.getElementById("browseBtn");

    const fileInput =
        document.getElementById("fileInput");

    const dropZone =
        document.getElementById("dropZone");

    const fileList =
        document.getElementById("fileList");


    browseBtn.addEventListener("click", () => {

        fileInput.click();

    });


    fileInput.addEventListener("change", event => {

        handleFiles(event.target.files);

    });


    dropZone.addEventListener("dragover", event => {

        event.preventDefault();

        dropZone.style.borderColor = "#8b5cf6";

    });


    dropZone.addEventListener("dragleave", () => {

        dropZone.style.borderColor = "";

    });


    dropZone.addEventListener("drop", event => {

        event.preventDefault();

        dropZone.style.borderColor = "";

        handleFiles(event.dataTransfer.files);

    });


    function handleFiles(files) {

        if (!files.length) return;

        fileList.innerHTML = "";

        [...files].forEach(file => {

            if (file.type !== "application/pdf") {
                alert(`${file.name} is not a PDF file.`);
                return;
            }

            const item = document.createElement("div");

            item.className = "file-item";

            item.innerHTML = `
                <span>📄 ${file.name}</span>
                <span>${formatSize(file.size)} · Ready</span>
            `;

            fileList.appendChild(item);

        });

        updateCounter("paperCount", files.length);

    }


    function formatSize(bytes) {

        if (bytes < 1024) {
            return bytes + " B";
        }

        if (bytes < 1024 * 1024) {
            return (bytes / 1024).toFixed(1) + " KB";
        }

        return (bytes / (1024 * 1024)).toFixed(1) + " MB";

    }


    /* =========================
       NOVELTY ANALYZER
    ========================= */

    const analyzeIdea =
        document.getElementById("analyzeIdea");

    const ideaInput =
        document.getElementById("ideaInput");

    analyzeIdea.addEventListener("click", () => {

        const idea = ideaInput.value.trim();

        if (!idea) {

            alert("Please enter your research idea first.");

            ideaInput.focus();

            return;

        }

        const score =
            Math.floor(Math.random() * 16) + 80;

        document.querySelector(".big-score").textContent =
            `${score}%`;

        document.querySelector(".novelty-result")
            .scrollIntoView({
                behavior: "smooth"
            });

        updateCounter("ideaCount", 1);

    });


    /* =========================
       COUNTERS
    ========================= */

    function updateCounter(id, amount) {

        const element =
            document.getElementById(id);

        if (!element) return;

        const current =
            parseInt(element.textContent) || 0;

        element.textContent =
            current + amount;

    }


    /* =========================
       REPORT DOWNLOAD
    ========================= */

    const downloadReport =
        document.getElementById("downloadReport");

    downloadReport.addEventListener("click", () => {

        const reportText = `
RESEARCHGAP AI
Research Landscape Analysis

Papers: 12
Research Gaps: 5
Novelty Score: 86%

EXECUTIVE SUMMARY

The analysis identified several underexplored research
opportunities based on the reviewed literature.

KEY RESEARCH GAP

Limited research exists on Vision Transformers applied
to real-field crop images captured under challenging
environmental conditions.

FUTURE DIRECTIONS

1. Use real-world datasets.
2. Integrate weather information.
3. Develop lightweight models.
4. Use Explainable AI.
        `;

        const blob =
            new Blob([reportText], {
                type: "text/plain"
            });

        const url =
            URL.createObjectURL(blob);

        const link =
            document.createElement("a");

        link.href = url;

        link.download =
            "ResearchGap_AI_Report.txt";

        link.click();

        URL.revokeObjectURL(url);

        updateCounter("reportCount", 1);

    });


    /* =========================
       DEMO DASHBOARD ANIMATION
    ========================= */

    animateCounter(
        "paperCount",
        12,
        800
    );

    animateCounter(
        "gapCount",
        5,
        800
    );

    animateCounter(
        "ideaCount",
        4,
        800
    );

    animateCounter(
        "reportCount",
        2,
        800
    );


    function animateCounter(id, target, duration) {

        const element =
            document.getElementById(id);

        if (!element) return;

        let start = 0;

        const increment =
            target / (duration / 30);

        const timer =
            setInterval(() => {

                start += increment;

                if (start >= target) {

                    element.textContent =
                        target;

                    clearInterval(timer);

                } else {

                    element.textContent =
                        Math.floor(start);

                }

            }, 30);

    }

});