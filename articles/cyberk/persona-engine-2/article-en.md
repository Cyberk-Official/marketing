# How your Agent becomes someone, not something — Part 2: Personality, Emotion, and Honesty

In Part 1, we tackled the **memory** problem — how the system uses Fact DB and Vector DB to remember your dog Milo's name, combined with a Freshness Gate to optimize query latency.

But memory is only half the story. An Agent that knows Milo's name but responds cold and lifeless is just a talking database. This part covers the other half: **how the Agent uses those memories to respond with the right personality, the right tone, and the right emotion.**

The entire architecture revolves around 3 deciding factors:
1.  **Frozen DNA** — a set of 5 personality stats that define the Agent's consistent identity.
2.  **Mood & Affinity** — a living emotional layer that shifts with every conversation.
3.  **Honesty Floor** — a trust threshold that protects user trust when memory becomes unreliable.

---

## 1. Frozen DNA (Static Personality)

With data from Fact DB and Vector DB in hand, the next challenge is: how does the Agent use all of this to respond consistently according to its established personality?

The Cyberk team applies a philosophy called **Prompt-Only Steering**. The Agent's personality is static data, completely independent of the underlying model (*model-agnostic*). Regardless of which model powers it, the Agent retains its identity intact.

This identity is quantified through 5 stats ranging from 0 to 100: *Intelligence, Social, Curiosity, Patience, and Courage*. However, sending raw numbers (e.g. `Patience = 73`) in a prompt is meaningless — LLMs can't interpret a number as a precise behavioral instruction.

Instead, each stat is bucketed into 3 bands: **Low (0-33), Mid (34-66), and High (67-100)**. Each band maps to a pre-written, thoroughly tested natural language directive. The system automatically assembles 5 of these directives (one per stat) into the prompt before sending it to the LLM. In other words, instead of telling the LLM *"Patience = 73"*, the system says: *"You have high patience. You'll re-explain, sit with silence, wait without prodding."*

The 5 personality axes and what they control:
1.  **Intelligence:** High — the Agent automatically picks deeper reasoning approaches, uses analytical tools. Low — uses simple, visual language.
2.  **Social:** Controls openness and reply length. A high-Social Agent talks more, uses emoji, creates warmth.
3.  **Curiosity:** Determines whether the Agent proactively asks questions or digs deeper into the user's story. Low — the Agent takes things at face value, doesn't pry.
4.  **Patience:** The ability to listen to repetitive statements or accept silence. Low — the Agent gets to the point, no beating around the bush.
5.  **Courage:** This is the **anti-sycophancy** mechanism — a painful problem across most chatbots today. When Courage is mid or high, the Agent pushes back if it detects flawed reasoning from the user, rather than blindly nodding along. However, the high band is always capped: the Agent can be blunt but never rude.

---

## 2. Mood & Affinity: The Living Emotional Layer

Static personality keeps the Agent consistent, but an Agent with personality but no changing emotion still feels robotic. To make the Agent truly "alive", the system adds two dynamic mechanisms:

### Mood
Mood is not a sixth stat. It's a transient state that shifts with every chat turn.

Instead of sending dry variables to the LLM (e.g. `mood=0.3` or `energy=high`), the system translates the psychological state into a natural language sentence and injects it into the prompt: *"Right now you feel a bit reflective because the user just had a stressful day at work."*

Why prose instead of numbers? Because LLMs are trained on language — they understand *"a bit reflective"* far better than `valence=30`. The mood description is computed from recent signals: the user's work streak, time of day, and the outcome of their most recent focus session.

### Affinity
Affinity is a trust score that accumulates slowly over time. How it works:
*   **Increases with quality interactions:** Completing a chat turn (+0.3, capped at 5 turns/day to prevent spam farming) or completing a shared work session (+1.0).
*   **Decays gently during absence:** About -1 point per week of no interaction, but never punitive.

As Affinity grows, the Agent automatically unlocks levels of familiarity:
*   **Level 1-2:** Polite, no nicknames.
*   **Level 3-4:** Starts using nicknames, light callbacks to past conversations.
*   **Level 5-6:** Inside jokes, opens conversations with familiarity.
*   **Level 7+:** Unprompted check-ins without being asked.

The most important principle: **emotion is never paywalled**. Whether the user is on a free or paid plan, the same Affinity level gets the same warmth. This is an ethical boundary the Cyberk team commits to never crossing.

---

## 3. Honesty Floor

This is the last factor — but arguably the most important one.

Let's return to the Milo example. Suppose two months later, the user asks: *"Does Milo still chew on slippers?"* — but in the entire conversation history, the user has never mentioned anything about Milo chewing slippers. The memory store has no matching data.

Most conventional chatbots would choose to hallucinate: *"Oh, Milo's still being naughty, I bet he still loves chewing slippers!"* — creating the illusion that the Agent remembers, when it's actually making things up. When the user discovers the Agent is guessing, trust breaks catastrophically — worse than just admitting ignorance in the first place.

**Honesty Floor** is a non-negotiable principle: when the memory store has a connection failure, when retrieved information has confidence too low to trust, or when there's simply no matching data, the Agent must acknowledge uncertainty.

Instead of fabricating, the Agent responds: *"Hmm, I don't think you've told me about that — does Milo chew on slippers? Tell me more!"*

This principle is designed to sit **below every personality stat**. Whether the Agent has low Intelligence or low Courage, it is never allowed to fabricate shared memories. Honesty is not a "feature" that can be toggled — it's the foundation of every personality.

---

## Conclusion

Three factors — **Frozen DNA**, **Mood & Affinity**, and **Honesty Floor** — together with the Fact DB & Vector DB memory system from Part 1, form a complete architecture to turn an AI Agent into "someone".

Personality keeps the Agent consistent. Dynamic emotion makes it feel alive. And the honesty floor protects the relationship between human and machine from being eroded by small lies.

When these three pieces click into place, the Agent won't just remember your dog Milo's name — it'll know when to worry, when to celebrate, and when to honestly say: *"I don't remember that one."*
