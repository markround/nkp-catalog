// Progressive enhancements for the catalog site. Every page works without
// this script: it adds search and category filtering to the index, and copy
// buttons to code blocks.
(() => {
  "use strict";

  // ---------- Search and category filters (index page) ----------

  const grid = document.getElementById("app-grid");
  if (grid) {
    const items = Array.from(grid.querySelectorAll(".app-card-item"));
    const search = document.getElementById("search");
    const chips = Array.from(document.querySelectorAll(".chip--filter"));
    const count = document.getElementById("result-count");
    const empty = document.getElementById("empty-state");
    const clear = document.getElementById("clear-filters");

    const params = new URLSearchParams(location.search);
    let category = params.get("category") || "";
    if (!chips.some((chip) => chip.dataset.filter === category)) category = "";
    search.value = params.get("q") || "";

    const apply = () => {
      const terms = search.value.trim().toLowerCase().split(/\s+/).filter(Boolean);
      let shown = 0;

      for (const item of items) {
        const inCategory = !category || item.dataset.category.split(" ").includes(category);
        const matches = terms.every((term) => item.dataset.search.includes(term));
        item.hidden = !(inCategory && matches);
        if (!item.hidden) shown++;
      }

      for (const chip of chips) {
        chip.setAttribute("aria-pressed", String(chip.dataset.filter === category));
      }

      empty.hidden = shown > 0;
      count.textContent = shown === items.length
        ? `${items.length} applications`
        : `Showing ${shown} of ${items.length}`;

      // Keep the filters in the URL, so a filtered view can be linked to
      const url = new URL(location.href);
      url.searchParams.delete("category");
      url.searchParams.delete("q");
      if (category) url.searchParams.set("category", category);
      if (search.value.trim()) url.searchParams.set("q", search.value.trim());
      history.replaceState(null, "", url);
    };

    search.addEventListener("input", apply);
    for (const chip of chips) {
      chip.addEventListener("click", () => {
        category = chip.dataset.filter;
        apply();
      });
    }
    clear.addEventListener("click", () => {
      category = "";
      search.value = "";
      apply();
      search.focus();
    });

    // "/" focuses the search box, as on many documentation sites
    document.addEventListener("keydown", (event) => {
      if (event.key === "/" && document.activeElement !== search &&
          !(event.target instanceof HTMLInputElement)) {
        event.preventDefault();
        search.focus();
      }
    });

    apply();
  }

  // ---------- Copy buttons on code blocks ----------

  const copyIcon = document.getElementById("icon-copy");
  const doneIcon = document.getElementById("icon-done");
  if (!copyIcon || !navigator.clipboard) return;

  // Rendered Markdown has bare <pre> blocks: wrap them so they get a button
  for (const pre of document.querySelectorAll(".prose > pre")) {
    const wrapper = document.createElement("div");
    wrapper.className = "code-block";
    pre.replaceWith(wrapper);
    wrapper.append(pre);
  }

  for (const block of document.querySelectorAll(".code-block")) {
    const code = block.querySelector("pre");
    const button = document.createElement("button");
    button.type = "button";
    button.className = "copy-button";
    button.title = "Copy to clipboard";
    button.setAttribute("aria-label", "Copy to clipboard");
    button.append(copyIcon.content.cloneNode(true));

    button.addEventListener("click", async () => {
      try {
        await navigator.clipboard.writeText(code.innerText.replace(/\n$/, ""));
      } catch {
        return;
      }
      button.replaceChildren(doneIcon.content.cloneNode(true));
      button.classList.add("is-copied");
      button.title = "Copied";
      setTimeout(() => {
        button.replaceChildren(copyIcon.content.cloneNode(true));
        button.classList.remove("is-copied");
        button.title = "Copy to clipboard";
      }, 1500);
    });

    block.append(button);
  }
})();
