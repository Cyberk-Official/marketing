---
title: "How your Agent becomes someone, not something"
description: "The architecture behind building AI Agents that remember shared memories — using Fact DB, Vector DB, and a Freshness Gate to turn a mindless chatbot into a genuine companion."
author: Anderson
date: June 25, 2026
readTime: 5 min read
---

# How your Agent becomes someone, not something.

How do you turn an AI Agent into a real personal assistant — or even a genuine companion for its user?

That's the big question any Agent development team has to face. The line between a mindless tool ("something") and an entity with personality ("someone") is surprisingly thin. It comes down to whether the Agent can create and recall shared memories.

Consider a real scenario:
*   **First chat:** The user mentions: *"Milo, my Golden Retriever, was so naughty today."* The Agent responds cheerfully, noting the information.
*   **Two weeks later:** The user asks briefly: *"Is Milo doing better?"* (after a short illness).

If the Agent responds with a clueless *"Who is Milo?"* or delivers generic health advice — the illusion of a companion shatters instantly. The Agent is just a machine with no memory.
But if it responds: *"Oh good — last time you said he wasn't eating, I was worried. Is he eating again?"* — a bond between human and machine is immediately established.

To solve this while optimizing latency, operational cost, and personality consistency, the engineering team at Cyberk designed a specialized prompt architecture. Here's how the system makes it happen.

---

## 1. Core Design: The Fact DB and Vector DB Duo

To create the "remembering Milo" experience, the system can't simply stuff the entire conversation history into the prompt. LLM token limits and API costs would blow up the operational budget before the product has real users. Instead, the data architecture is built around two pillars: **Fact DB** and **Vector DB**.

```
                        [ User Message ]
                               │
                               ▼
        ┌──────────────────────┴──────────────────────┐
        ▼                                             ▼
  [ Fact DB (SQL) ]                            [ Vector DB ]
 - Stores condensed facts                      - Stores episodic memories
 - e.g. "has_dog: Golden, name: Milo"         - Vector search past context
 - Fact-checks new information                 - Retrieves k = 6 most relevant
        │                                             │
        └──────────────────────┬──────────────────────┘
                               ▼
                      [ Freshness Gate ]
                   - Cheap version check
                   - Only fetch when version changes
                               │
                               ▼
                    [ Inject into Turn Context ]
```

### Fact DB (The Facts Database)
This stores high-confidence factual information about the user as condensed key-value pairs (e.g. `has_dog: Golden, name: Milo`). The system caps at 32 facts maximum to prevent prompt bloat.

When the user shares new information, the system doesn't memorize blindly. A background **Fact-check** process cross-references new information against existing facts in the Fact DB:
*   *If it's supplementary* (e.g. *"Milo turned 2 today"*), the system updates or adds the attribute `age: 2`.
*   *If there's a contradiction* (e.g. previously said Milo is a Golden Retriever, now claims Milo is a Persian cat), the Agent triggers a clarification mechanism or exception handler rather than storing garbage data.

### Vector DB (Fast Memory Retrieval)
Episodic memories are stored as vector embeddings in the Vector DB. When the user messages *"Is Milo doing better?"*, the system performs a vector search to scan and retrieve `k = 6` past conversation fragments with the highest contextual similarity. This happens in milliseconds, letting the Agent instantly reconstruct the context of Milo being sick to respond appropriately.

### Freshness Gate
To minimize network latency from querying data on every chat turn, the Agent uses a **Freshness Gate**. Before assembling the prompt, the system runs a lightweight memory version poll via RPC. If the version hasn't changed (the most common case), the Agent reuses its locally cached memory snapshot. Only when a new version is detected does it fetch the changed deltas.

---

At this point, the system can intelligently store and retrieve shared memories. But **remembering** is only half the story — the other half is **how the Agent uses those memories to respond with the right personality, the right tone, and the right emotion**.

In **Part 2**, we'll dive into Frozen DNA (static personality), Mood & Affinity (the living emotional layer), and the Honesty Floor — the mechanisms that turn an Agent that remembers into an Agent that *cares*.
