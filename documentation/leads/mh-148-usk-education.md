# Leads for "Unsko-sanski kanton: find candidates in education" (MH-149), noticed in MH-148

Noticed while extracting the norms of the three education laws of Unsko-sanski kanton. **Not checked as conflicts**:
each needs the reading of scope, definitions and transitional articles that the candidate stage does
(`docs/method.md`). Leads marked ✓ were read against `articles.jsonl` in MH-148. Several are `mechanical` defects
(references that name the wrong paragraph), not conflicts; the cross-reference linter does not catch those whose
target exists.

## Zakon o osnovnom odgoju i obrazovanju (19/23, 20/24, 5/26)
- ✓ Who adopts the rulebook on selecting the director: čl. 138 st. 2 "pravilnikom kojeg donosi ministar"; čl. 164 st. 1
  tač. b: the Government adopts the "Pravilnik o kriterijima i načinu izbora direktora" on the Ministry's proposal.
- ✓ Duplicate certificates: čl. 93 st. 3 (the school issues a duplicate on request, from the register) against čl. 132
  (a duplicate of a public document only after it is declared invalid in Službene novine FBiH).
- Grade appeals go to the minister, whose decision is final (čl. 89 st. 10–11), appeals on the behaviour grade
  "loše" to the school board (čl. 91 st. 2), make-up exam grades to the teachers' council (čl. 90 st. 7–9), while
  čl. 134 st. 2 tač. m gives the school board all appeals of pupils and parents.
- čl. 76 st. 5 enrols children who turn 5 years and 6 months by March; čl. 21 st. 4 starts compulsory education at six.
- čl. 113 tač. c allows engaging teachers without the prescribed qualification; čl. 110 st. 1 tač. c makes the diploma
  a general condition.
- Dismissal of school board members: čl. 135 st. 5 (the founder of a private school) against čl. 137 st. 4 (the
  Government, not limited to public schools); čl. 137 st. 4 tač. c makes the cases of čl. 135 st. 9 a ground for
  dismissal, but čl. 135 st. 9 provides suspension until the criminal proceedings end.
- čl. 139 st. 3 (the board proposes one candidate) against st. 4 and 8 (a list of candidates, refusal of "any of" them).
- čl. 159 st. 6 (property only for the registered activity) against čl. 159 st. 2 and čl. 158 st. 1 tač. g (renting).
- Founding: čl. 39 st. 2 (the private founder's study goes from the Ministry to the Assembly) against čl. 44 st. 1
  (through the Government); čl. 47 st. 1–2 (the founder forms the start-up commission, but the minister for public
  schools, whose founder is the Assembly); čl. 42 st. 5–7 (a deadline "up to 30 days" against withdrawal after a
  fixed 30 days).
- References to the wrong paragraph: čl. 18 st. 7 ("iz prethodnog stava": the request is in st. 5), čl. 57 st. 11
  ("stava (6) ovog Zakona"), čl. 118 st. 5 ("stava (3)": the reasons are in st. 4), čl. 138 st. 8 ("stava (5)": st. 6),
  čl. 159 st. 6 ("stava (2) i (3)"), čl. 160 st. 1 tač. aa ("članu 125., stav l)"). čl. 36 st. 3 is printed as an
  incomplete sentence ("… u budžetu za finansiranje, na prijedlog ministra, donosi Vlada …").
- 5/26 corrected many cross-references by one (čl. 137, 139, 141, 146, 150, 160, 161) and quotes two base texts
  differently from 19/23 (čl. 107 st. 1, čl. 160 st. 1 tač. gg; `meta.json` notes); other references it left as they
  were may still be off by one.

## Zakon o srednjem obrazovanju (29/25)
- ✓ School rules: čl. 2 tač. z (adopted by the school board with the Ministry's consent) against čl. 18 st. 2 (the
  decision is sent to the Ministry "na znanje" within 8 days).
- Filling vacancies: čl. 126 st. 2–3 and 6 (from the "jedinstvena rang-lista", then a public competition) against
  čl. 127 st. 3–5 and 9 (the "spisak zaposlenika", an internal notice first); čl. 128 (unqualified staff for six months)
  against čl. 132 st. 4–5 (180 days, extendable to the end of the school year).
- Make-up exam grades: čl. 109 st. 5–11 (pupil, teachers' council, 3 days) against čl. 111 st. 1, 2, 11 (parent, class
  council, 48 hours, then the minister).
- čl. 89 st. 2 (regular status lost in all schools after failing a grade) against čl. 90 (the right to repeat twice);
  čl. 92 st. 1 tač. a and čl. 93 st. 1 (expulsion and "napuštanje" for the same absences, different results).
- čl. 31 st. 5 (a "primjeren rok" set by the minister) against st. 6 (withdrawn after a fixed 30 days); čl. 34 st. 5
  (immediate ban and deletion from the register) against st. 10–11 (closing at the end of the school year); čl. 29
  st. 5 (the Assembly adopts the founding act) against st. 6 (the Government or the founder).
- čl. 194 st. 3 (old rules for pending procedures where not contrary to this law) against čl. 197 st. 3 (all started
  procedures under the old regulation, no proviso); čl. 153 st. 1–3 and čl. 160 st. 2 (three different substitutes
  for the director).
- References: čl. 31 st. 8, čl. 62 st. 6 ("stav (7)": the limit is in st. 5), čl. 117 st. 7–8 ("stava (5)": st. 6),
  čl. 189 st. 2 tač. a–b (cite čl. 152), čl. 194 st. 1 tač. rr ("čl. 172 st. 2": st. 3); čl. 28 st. 1 (a request "iz
  čl. 24 st. (5)", which is the Ministry's notice). čl. 132 st. 9 tač. c ends "osim za lica iz stava (1) tačke." (no item).

## Zakon o visokom obrazovanju na području Unsko-sanskog kantona (26/24)
- ✓ Dean's appointment procedure: čl. 88 st. 4 (statute of the university) against čl. 88 st. 9 (statute of the higher
  education institution).
- čl. 2 tač. rr (a budget-financed student repeating a year twice becomes self-financing) against čl. 121 st. 2
  (regular status ends after two repeats).
- čl. 2 tač. bb (the micro-credential is a public document) against čl. 130 st. 2 (closed list of public documents).
- čl. 50 st. 4 and čl. 61 st. 1 (exams at the seat named in the licence) against čl. 61 st. 2 and 9 (outside the seat,
  online).
- čl. 77 st. 3 (the founding act sets the governing board) against st. 6–7 (fixed numbers for public institutions);
  čl. 19 st. 5 against čl. 22 st. 5 (members' fee); čl. 36 st. 2 against st. 5 (bank guarantee); čl. 35 st. 2, 4, 5
  (founders of private institutions).
- čl. 104 st. 1 (the senate forms the trial-lecture committee at a college) against čl. 105 st. 1 (the unit's council);
  čl. 107 st. 1 against čl. 108 st. 1 (review of election to "nastavna" titles missing).
- References: čl. 22 st. 3 tač. c–d (name a "Savjet za nauku"), čl. 27 st. 5 ("stava (1)": st. 4), čl. 40 st. 2
  ("člana 39. stav (2)": the refusal is in st. 3), čl. 42 st. 3 (čl. 41 st. 2) against čl. 45 st. 3 (čl. 37 st. 2), čl. 99
  st. 5 ("stava (2)": st. 1); the same council is "naučno-nastavno" (čl. 79 st. 2 tač. d) and "nastavno-naučno" (čl. 56,
  87).
