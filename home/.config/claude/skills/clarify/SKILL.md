---
name: clarify
description: Settle what to build before building it. Use before work larger than a small, well-defined change when the request leaves real decisions open, or when the user says "clarify".
---

Find the facts yourself first: read the code, config and docs the request touches. Ask the user only for decisions, never for anything you could look up.

Ask in rounds. A round holds every open decision that does not depend on another one still open; a question whose answer hinges on one in this round waits for the next. Give each question its options and your recommendation, worded so "yes" accepts it. Use the question tool when the options are discrete.

Skip anything with a conventional default: pick it and name it. Stop when nothing that would change the result is left unsettled.

Then state the agreed plan in a few lines and build it without further check-ins, except for decisions that surface during the work and are the user's to make.
