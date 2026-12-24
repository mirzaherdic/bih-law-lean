import BihLaw.Defeasible

/-!
# BIH-0702, cross-check (MH-1115)

Second formalization, written without reading `BihLaw.Findings.Bih0702` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (12/22 with the amendments up to 19/26 applied).

**State law.** čl. 15 st. 2: "Senat univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri
godine, u javnoj i transparentnoj proceduri javnog konkursa." The members are those st. 1 leaves to the senate ("a
ostale imenuje senat"); the board is that of a public institution (čl. 14 st. 1: "licencirane javne visokoškolske
ustanove"). St. 2 speaks of a university only. čl. 63 st. 1 binds the cantonal laws to the framework law; čl. 22 lets
institutions set the term of their bodies only "u skladu s odredbama ovog zakona".

**Cantonal law.** čl. 52 st. 3: the senate of a public institution appoints two staff members and one student. čl. 52
st. 5: "Mandat članova upravnog odbora koje imenuje osnivač je četiri godine, a mandat članova upravnog odbora koje
imenuje senat je vezan za mandat članova upravnog odbora koje imenuje osnivač." čl. 53 st. 4: "Mandat člana upravnog
odbora koji je imenovan na mjesto razriješenog člana upravnog odbora iz stavova (2) i (3) ovog člana, traje do isteka
mandata aktuelnog upravnog odbora." St. (3) is the member the senate appoints.

**The collision.** A member the senate appoints when the founder's members have already served part of their four
years: four years by the state law, the rest of the founder's members' term by the cantonal law.

**Readings.**

* The conduct is the length of the term for which the member is appointed, in months.
* A replacement is a member the senate appoints; čl. 15 st. 2 has no separate rule for it.
* "vezan za mandat" is read as ending with it, which čl. 53 st. 4 says outright for a replacement. The witness is a
  replacement, so it does not rest on the reading of čl. 52 st. 5.
* Where both groups are appointed on the same day, the two laws give the same term (`same_term_from_start`).

**Priority.** Two legal orders, no clause giving way in either article.

**Added after the comparison.** The framework law's own exclusion of theological institutions (čl. 65 st. 1: "Odredbe
ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."), which the first module has and the
blind version of this one had missed. The witness is not theological; nothing else changed.
-/

namespace BihLaw.Findings.Bih0702CrossCheck

open BihLaw

/-- The appointment of a member of a governing board by the senate. Times are months from one fixed day. -/
structure Appointment where
  /-- the institution is in the canton (čl. 1 of the cantonal law) -/
  inCanton : Bool
  /-- a university, not a college (visoka škola) -/
  university : Bool
  /-- a public institution -/
  isPublic : Bool
  /-- a theological faculty, college or academy (čl. 154 of the cantonal, čl. 65 of the state law) -/
  theological : Bool
  /-- the senate, not the founder, appoints this member -/
  bySenate : Bool
  /-- the member takes the place of a dismissed one -/
  replacement : Bool
  /-- when the founder's members took office -/
  founderStart : Nat
  /-- when this member is appointed -/
  start : Nat
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article }

/-- The founder's members' four years (čl. 52 st. 5 of the cantonal law) end here. -/
def boardEnd (s : Appointment) : Nat := s.founderStart + 48

/-- The appointment falls in the term of the founder's members. -/
def duringBoard (s : Appointment) : Prop := s.founderStart ≤ s.start ∧ s.start < boardEnd s

/-- čl. 15 st. 2: the senate of a (public, čl. 14 st. 1) university appoints its members for four years.
Exception: čl. 65 st. 1, theological institutions. -/
def stateTerm : Norm Appointment Nat :=
  { source := stateSrc "čl. 15 st. 2",
    scope := fun s => s.university = true ∧ s.isPublic = true ∧ s.bySenate = true,
    exceptions := [{ source := stateSrc "čl. 65 st. 1", holds := fun s => s.theological = true }],
    deontic := .duty fun _ months => months = 48 }

/-- čl. 53 st. 4: a member appointed in the place of a dismissed one serves until the current board's term ends.
Conditions: a public institution of the canton (a private one follows its statute, čl. 50), a replacement for a member
the senate appoints (čl. 53 st. 3), during the board's term. Exception: čl. 154 st. 1, theological institutions. -/
def cantonReplacement : Norm Appointment Nat :=
  { source := cantonSrc "čl. 53 st. 4",
    scope := fun s => s.inCanton = true ∧ s.isPublic = true ∧ s.bySenate = true ∧ s.replacement = true ∧
      duringBoard s,
    exceptions := [{ source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true }],
    deontic := .duty fun s months => s.start + months = boardEnd s }

/-- čl. 52 st. 5: the term of any member the senate appoints is tied to that of the founder's members. -/
def cantonTied : Norm Appointment Nat :=
  { source := cantonSrc "čl. 52 st. 5",
    scope := fun s => s.inCanton = true ∧ s.isPublic = true ∧ s.bySenate = true ∧ duringBoard s,
    exceptions := [{ source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true }],
    deontic := .duty fun s months => s.start + months = boardEnd s }

/-- A staff member appointed by the senate of a public university in the canton in the place of a dismissed one, two
years into the founder's members' term. -/
def witness : Appointment :=
  { inCanton := true, university := true, isPublic := true, theological := false, bySenate := true,
    replacement := true, founderStart := 0, start := 24 }

/-- In `witness` the state law gives a term of 48 months, the cantonal law one of 24. -/
theorem conflict : GenuineConflict stateTerm cantonReplacement := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, by
      intro e he
      cases List.mem_singleton.1 he
      exact fun h => by cases h⟩, ⟨?_, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨rfl, rfl, rfl, rfl, by decide, by decide⟩
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h => by cases h
  · intro months h
    have h1 : months = 48 := h.1
    have h2 : 24 + months = 0 + 48 := h.2
    omega

/-- The same collision with čl. 52 st. 5, on the reading that a tied term ends with the founder's members' one. -/
theorem conflict_tied : GenuineConflict stateTerm cantonTied := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, by
      intro e he
      cases List.mem_singleton.1 he
      exact fun h => by cases h⟩, ⟨?_, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨rfl, rfl, rfl, by decide, by decide⟩
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h => by cases h
  · intro months h
    have h1 : months = 48 := h.1
    have h2 : 24 + months = 0 + 48 := h.2
    omega

/-- Control: appointed together with the founder's members, a member serves four years under both laws. -/
theorem same_term_from_start (s : Appointment) (h : s.start = s.founderStart) (months : Nat) :
    s.start + months = boardEnd s ↔ months = 48 := by
  simp only [boardEnd]
  omega

end BihLaw.Findings.Bih0702CrossCheck
