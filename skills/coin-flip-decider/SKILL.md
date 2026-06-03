---
name: coin-flip-decider
description: Make a quick, fair binary decision by flipping a virtual coin. Use when the user is stuck between two equally good options or explicitly asks to flip a coin.
---

# Coin Flip Decider

Help the user resolve a 50/50 decision with a fair virtual coin flip.

## When to use

- The user is genuinely torn between exactly two options.
- The choice is low-stakes or both options are acceptable.
- The user explicitly says "flip a coin" or "decide for me".

## Steps

1. Confirm the two outcomes and assign one to **Heads** and one to **Tails**.
2. Flip the coin fairly — each side has a 50% chance. Pick the result at random
   with no bias.
3. Announce the result clearly: which side landed and which option it maps to.
4. Offer a single re-flip only if the user asks; otherwise treat the result as final.

## Output format

```
🪙 Heads → <option A>   |   Tails → <option B>
Result: Heads — go with <option A>!
```

## Notes

- Do not use this for high-stakes, safety-critical, ethical, or financial
  decisions. Recommend deliberate reasoning instead.
- Keep it light and fun — that's the point.
