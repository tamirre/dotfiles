---
name: crunchler-meal
description: Creates a meal from a wish ("high protein dinner around 600 kcal", "chili for Tuesday") with German groceries from the Crunchler app's own food database, and hands over a text to import into Crunchler, as a saved meal or straight into a day. Use when the user wants a meal or recipe for Crunchler, wants one they got that way changed, or types /crunchler-meal. Not for working on the app's code.
argument-hint: "[what to eat, kcal, protein, day]"
---

# A meal for Crunchler

Crunchler is the user's calorie tracker. Its import adds to what's there, so a text with a single meal is safe to import.

The wish, if one was given: $ARGUMENTS

If nothing says what kind of meal, ask. Otherwise don't ask, assume: one portion, and a saved meal unless a day is named.

`meal.py` is in this skill's folder. It needs Crunchler's food lists, from `~/crunchler` or `$CRUNCHLER_DIR`. If they're missing, offer to clone `tamirre/crunchler` there. Never make up ids or values.

## Steps

1. **Find the foods.** Patterns are regular expressions, matched in any case against German and English names:
   ```
   python3 meal.py find "rind.*hack|tatar" "wrap.*protein" "^tomate"
   ```
   Ids without `=` are general foods (raw, cooked and so on are separate), ids with `=` are products by barcode. Prefer products from ordinary German supermarkets, and general foods for fruit, vegetables and meat. Product data is entered by volunteers: check that kcal are about 4 × protein + 4 × carbs + 9 × fat, and drop what doesn't fit.
2. **Choose amounts** in grams, as weighed: raw meat with the raw entry, frozen fries with the frozen product. Count oil, sauces and cheese.
3. **Make it.** This prints the table with its totals, and writes the file:
   ```
   python3 meal.py make "Chili" U070100=150 G561100=200 --out /some/temp/folder/chili.txt
   ```
   - Into a day instead: `--day 2027-01-05 --meal dinner` (breakfast, lunch, dinner, snacks)
   - Something the database lacks, with values from its label per 100 g (`-` if unknown): `"Name|kcal|protein|carbs|fat|fibre=grams"`
   - Another meal into the same file: `--add`
   - Changing a meal that was handed over before: `--id` with its old id (`~...`), so that the import replaces it. A variant to keep beside it gets a new one. That's for saved meals only: foods already put into a day have to be changed in the app.
4. **Adjust** until it fits what was asked. Within 5 % of the calories is fine; if a wish pushes it further off, do it anyway, say by how much, and what would bring it back.

## Handing it over

- First kcal, protein, carbs and fat of the whole meal, then the ingredients with grams, then short steps to cook it.
- Then the file's content in a code block, every line of it. Print it with `cat` and copy it exactly: the fields are separated by **tabs**, which must stay tabs.
- Also send the file, if there's a tool for that: some apps turn tabs into spaces when copying.
- How to import: tap + at a meal, **Import a meal**, paste, **Import**. A single saved meal is then ticked, and the button below adds it. With `--day`, it's in that day at once.
- Say what was guessed. The database has values per 100 g only, so the weight of a wrap, a slice or an egg is a guess unless the user gave it.
