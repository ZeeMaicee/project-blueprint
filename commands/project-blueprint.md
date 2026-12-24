---
description: Start Project Blueprint — discovery, staged docs, scaffold, and execution-ready phase plan
---

# Project Blueprint

Load the `project-blueprint` skill with your skill tool now, then follow its workflow and hard rules end to end. Do not skip Phase 0 discovery, staged sign-off, or execution readiness.

Start by routing the request:

- If the request is empty, ask in the user's language what they want to start, extend, document, phase, or verify.
- If the current directory contains `docs/00-index.md`, read it and `docs/agents/14-project-memory.md` first, then resume at the next pending checkpoint.
- Otherwise start at Phase 0 (Discovery) and ask Round 0 (project mode + output language) first.
- Reply in the language of the user's first message until Q0.2 is answered; after Q0.2, use the recorded output language for prose, questions, reports, and summaries while keeping canonical headings, labels, IDs, and filenames in English.

User request (if empty, ask what project to start, extend, document, phase, or verify):

$ARGUMENTS
