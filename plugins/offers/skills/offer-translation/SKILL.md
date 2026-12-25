---
name: offer-translation
description: Translates supplier or construction offers for windows, doors and shutters (usually German PDFs, "Angebot") into Serbian, each as one PDF with a summary, an explanation and the full translation, starting with a check of which files arrived. Use when the user sends one or more offer PDFs or scans and asks to translate, explain, summarise or compare them ("prevedi ponudu", "prevod", "rezime", "objasni ponudu", "šta piše").
---

# Offer translation

## 1. Files first
Before translating, list what arrived and show it, so a missing file is noticed now and not at the end:

| # | File | Pages | Kind | Note |
|---|---|---|---|---|

- Compare checksums (`sha256sum *.pdf`). Identical files are translated once and marked "same as #2".
- Say the count plainly: "5 files, 4 different". If names suggest a gap (basement, ground floor and attic, but no first floor), ask, and start on the rest.
- Mark scans (no text layer: `pdftotext` gives nothing). Read those from page images.

## 2. Translate
- One file: do it here. Several: one subagent per different file, **model `sonnet`**, all with this skill's rules. Translation doesn't need the most expensive model.
- One line when each file is done: "2 of 4 done: basement".
- Output per file: `<original name>_prevod_SR.pdf`, language Serbian (latin) unless asked otherwise:
  1. **Rezime** (half a page): supplier, offer number, date, validity, what is offered (count and type), delivery time, payment terms.
  2. **Objašnjenje**: what to check before signing (section 3) and a small glossary of the German terms used.
  3. **Prevod**: complete, page by page, marked "Strana 1…n", tables kept as tables, drawings cut from the original.
- Copy numbers, sizes, type names and RAL codes exactly; never round or convert. Unreadable text is `[nečitko]`, never a guess.

## 3. What to look for
- not included or not mentioned: installation, sills, insect screens, electrical work, removal of old windows, waste
- "keine Garantie", exclusions, work left to the customer (`bauseits`), deadlines, advance payment, changes after signing
- contradictions: motor, colour, size or floor named differently in two places; positions whose sizes or totals don't add up
- floor-level glass and doors without a safety glass mark (ESG/VSG)
- handwritten notes that ask for something the offer doesn't contain

Say where each point is (page, position). State what the document says; mark your own reading as an assumption.

## 4. Blacked-out text
Covered prices or names stay covered: write `[zacrnjeno]`. If the text can still be selected under the black box, don't
copy it out. Tell the user the cover isn't real, so they can warn the sender, and add the values only if they ask.

## 5. Check before sending
- pages in the translation = pages in the original, for every file; positions counted in both
- open the PDF as images: š č ć ž đ are correct, tables aren't cut off
- final message: the file table again with a ✔ and the PDF for each, then the 3–5 points that matter most

Comparing offers: one table with the same rows for each (profile, glass, Uw, fittings, shutters, installation, delivery,
payment, price if visible). An empty cell means "not in the offer", and is a question for the supplier.

Customer names, addresses and prices stay in the user's files. Never put them in this repo or in examples.
