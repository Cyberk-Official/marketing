# **AI Driven Development — About the Limits of AI and Quality Assurance**

One of the most common misunderstandings around AI-Driven Development (ADD) is: “If AI can write code, QA will automatically become cheaper and easier.” It sounds reasonable, but in practice today it often goes the other way. When you use AI to speed up delivery, you also speed up the rate at which mistakes are produced. And the most dangerous mistake is not the code doesn’t run, it is “the code runs, and it’s wrong”.

At the current level, AI can produce something that looks convincing, passes a few basic tests, and still hides subtle holes in logic or security. 

In this article, I will discuss a direct take on those limits, and on how to think about QA in ADD. For me, QA is not a checkbox, it’s an operating mechanism with clear responsibility and multiple layers of defense.

I’ll use a few terms that are common for developers. “Security” is about protecting systems and data from misuse and abuse. “Technical debt” is what you accumulate when you move fast today in a way that makes you pay more later.

## When “green CI” becomes an illusion

I’ve seen a type of “false victory” many times when teams are under delivery pressure. The workflow sounds perfect: AI drafts a plan, AI writes code, AI writes tests, CI turns green, merge. The demo looks fine, the happy path works, and everyone breathes out.

But the most critical bugs usually hide in the smooth, happy path. They lurk in risky areas like authentication, authorization, payments, sensitive data handling, or rare edge cases that only emerge in live traffic. When AI generates both the code and its tests, the test suite often just mirrors the existing implementation rather than verifying the desired behavior. At that stage, QA stops being true assurance and turns into mere self-validation.

## The current limits of AI: the problem isn’t speed

ADD is not wrong. What’s wrong is using ADD as a code acceleration machine without a quality control mechanism.

Today’s AI faces real-world constraints. It can craft a solid plan, but vulnerabilities often lurk in untested spots like boundary conditions, side effects, or security oversights. Likewise, AI-generated tests might pass but fall short, sticking to basic checks and overlooking messy real-life scenarios.

Put simply, side effects are unexpected outcomes, while “implementation” refers to the actual code structure—which inevitably evolves.

This raises a deceptively simple yet critical question: “Who watches the watcher?” If AI builds both the code and the tests, what ensures the tests aren’t fooled by flawed code?

In ADD, we avoid endless recursion. Ultimate accountability rests with the developer in the Navigator role. AI speeds things up, but when problems arise, the team—not the AI—bears the responsibility.

## QA in ADD: dev defines, AI executes, dev verifies

To avoid QA illusions, I use a very simple model: developers define intent, AI executes based on that intent, and developers verify the outcome to make sure it’s correct and sufficient.

Developers don’t have to write every line of a testing framework. What they must do is express intent in behavioral statements, such as “don’t allow login if the password is wrong” or “don’t allow a user to access resources they don’t own”. Intent must be independent of the implementation, because you’re defining what the system should do—not what the code currently happens to do.

When intent is clear, AI can implement quickly. But the “verification” step cannot be superficial. Developers must look at the test suite and ask whether it is checking the behavior they intended, or merely confirming how the current code works. In high-risk systems, the Navigator role may demand very deep skill, because you’re not only debugging code—you’re also debugging intent and the verification strategy.

## Write tests to validate behavior, not to chase “green CI”

You can communicate intent to AI in many ways, as long as it is clear. One simple format is Given-When-Then. Instead of saying “test authorization”, be explicit: “Given user A is logged in and does not own resource R, when user A requests resource R, then the system must return 403 and must not leak metadata.”

I don’t care about the exact format. I care that you specify the conditions and the expected result clearly. The biggest risk with AI-generated tests is that they look nice but are thin: they pass basic loops but don’t touch the bad scenarios. If you only look at a green CI dashboard and feel safe, you’re comforting yourself with a false signal.

## QA is not one guardrail, it’s multiple layers of defense

In ADD, people often say **“TDD is enough.”** TDD (writing tests first) is a good tool, but only if you’re asking the right questions. If the questions are wrong, TDD just helps you become confidently wrong faster.

That’s why QA in ADD needs a layered mindset. At a minimum you need clear intent tied to system behavior, meaningful automated tests (prioritizing important scenarios over vanity coverage), risk-based reviews in high-risk zones, and automated quality/convention checks to catch repeated deviations. And one rule is always true: the more code you generate, the more supervision you must invest.

## Conclusion: ADD doesn’t remove responsibility—it makes it explicit

AI will keep getting stronger. But in the near term, what separates a team that uses AI from a team that is genuinely “upgraded by AI” is not how fast AI can write. It’s whether the team can look straight at AI’s limits and build a QA mechanism that prevents speed from dragging quality down.

ADD doesn’t remove developer responsibility. It makes it clearer: developers define intent, AI executes quickly, and developers verify that the result is correct and sufficient.

If you’re rolling out ADD, bring one question into your next engineering meeting: are we defining behavior clearly, or are we just moving faster with a green CI dashboard?

