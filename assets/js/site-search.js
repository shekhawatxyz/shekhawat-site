const input = document.querySelector("main .site-search input");
const status = document.querySelector("#search-status");
const results = document.querySelector("#search-results");
const query = new URLSearchParams(location.search).get("q")?.trim() ?? "";

function words(text) {
    return text.normalize("NFKC").toLowerCase().match(/[\p{L}\p{M}\p{N}]+/gu) ?? [];
}

function matches(words, term) {
    return words.some(word => word === term || (term.length >= 3 && word.startsWith(term)));
}

function relevance(entry, terms) {
    const title = words(entry.title);
    const body = words(entry.text + " " + entry.description);
    let score = title.join(" ") === terms.join(" ") ? 10 : 0;

    for (const term of terms) {
        if (matches(title, term)) {
            score += 5;
        } else if (matches(body, term)) {
            score += 1;
        } else {
            return 0;
        }
    }

    return score;
}

async function search() {
    input.value = query;
    const terms = words(query);
    if (!terms.length) {
        status.textContent = query ? "Enter a word to search." : "";
        return;
    }

    status.textContent = "Searching…";
    try {
        const response = await fetch(results.dataset.index);
        if (!response.ok) throw new Error("Search index unavailable");

        const entries = await response.json();
        const found = entries
            .map(entry => ({ entry, score: relevance(entry, terms) }))
            .filter(item => item.score > 0)
            .sort((a, b) => b.score - a.score);
        const visible = found.slice(0, 20);

        status.textContent = found.length === 0 ? "No matches." :
            found.length === 1 ? "1 match." :
            found.length === visible.length ? `${found.length} matches.` :
            `Showing ${visible.length} of ${found.length} matches.`;

        for (const { entry } of visible) {
            const item = document.createElement("li");
            const link = document.createElement("a");
            link.href = entry.url;
            link.textContent = entry.title;
            item.append(link);

            if (entry.description) {
                const excerpt = document.createElement("p");
                excerpt.textContent = entry.description;
                item.append(excerpt);
            }

            results.append(item);
        }
    } catch {
        status.textContent = "Search is unavailable. Try again in a moment.";
    }
}

search();
