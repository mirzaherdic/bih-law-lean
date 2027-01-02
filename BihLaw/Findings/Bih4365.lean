import BihLaw.Defects

/-!
# BIH-4365: a person hurt after 2002 must file the medical records within three months of the entry into force of the law of 2002, Srednjobosanski kanton

Formalized in MH-3775. The defect is proved on the letter of čl. 131 st. 1. Two other readings remove it and no words decide between them (`Reading`).

**The law**: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom.
* čl. 131 st. 1: 'Lica koja su tjelesno oštećenje dobila pod okolnostima iz člana 103. stavovi 1. i 2. ovoga zakona, dužna su uz zahtjev za priznavanje prava
  priložiti i medicinsku dokumentaciju o liječenju neposredno nakon ranjavanja, ozljeđivanja, dobivanja povrede ili oboljenja, najkasnije u roku tri mjeseca od
  dana stupanja na snagu ovoga zakona ("Službene novine Srednjobosanskog kantona", broj 9/02).'
* čl. 103 st. 1: the circumstances. Items 1 and 2 are of the war; item 3, 'od eksplozije zaostalog ratnog materijala nakon završetka rata', and item 4, 'u vezi s
  diverzantskim terorističkim akcijama', have no last day. St. 2: illness from the same circumstances.
* čl. 133 st. 2, 139: requests are still made after the first months of the law.

**What makes the duty impossible**: records of the treatment 'neposredno nakon ranjavanja' exist only from the injury on. A request completed later (the rules on
incomplete applications) changes nothing: before the injury there is no claim to complete.

**Readings**:
* `.letter`: everyone hurt in those circumstances, and one last day for all. For it: the words, which name st. 1 and 2 of čl. 103 whole, and the gazette number
  that fixes the day to the law of 2002.
* `.hurtBefore`: the last day is meant only for persons hurt before the law entered into force. For it: a transitional sense, as in čl. 187 (requests under the
  older rules, six months). Against it: the article stands among the rules on procedure, not in chapter IX.
* `.fromInjury`: for later injuries the three months run from the injury. The sister law of West Herzegovina says so in its article on the same duty (čl. 149): three
  months from its entry into force, 'a osobe iz članka 128. stavak 1. točka 3. i 4. u roku od 3 (tri) mjeseca od dana nastanka povrede', the same two items as here.
  This text lacks those words: a sign that they were left out, and no less a sign that they are not there.

**Who is still bound.** FBiH Zakon o zaštiti civilnih žrtava rata (60/23) čl. 20 st. 2 lifts its own time limit for victims of leftover war material; it does not
change the cantonal duty. If that law takes these victims out of the cantonal one (cantonal čl. 122 st. 1), item 4 remains: a victim of a terrorist attack after the
war, whom 60/23 does not cover (`defect_attack`).

**The day.** The issue 9/02 is not in the corpus, so the day of entry into force is not known. The proof holds whatever it was (`defect_any_day`).

**Text.** The amending law 2/06 was not found, and no later law replaced these provisions. The result is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4365

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article }

/-- The items of čl. 103 st. 1. -/
inductive Circumstance where
  | abuseOrDetention
  | warEvent
  | leftoverMaterial
  | terroristAttack
  deriving DecidableEq, Repr

/-- A person with bodily damage who asks for recognition. Days are counted from 1 January 2002. -/
structure Person where
  /-- circumstances of čl. 103 st. 1, by injury or illness (st. 2); `none`: other circumstances -/
  circumstance : Option Circumstance
  /-- day of the injury, or of the illness; 0 also stands for every day before 2002 -/
  hurt : Nat
  deriving Repr

/-- The request with the medical records enclosed. -/
structure Filing where
  day : Nat
  deriving Repr

inductive Reading where
  | letter
  | hurtBefore
  | fromInjury
  deriving DecidableEq, Repr

/-- Three months, in days, counted at their longest. -/
def threeMonths : Nat := 92

/-- The last day for the request with the records; `e` is the day the law entered into force. -/
def lastDay (e : Nat) : Reading → Person → Nat
  | .fromInjury, p => max e p.hurt + threeMonths
  | _, _ => e + threeMonths

/-- Čl. 131 st. 1 (quoted above). Condition: damage from the circumstances of čl. 103 st. 1 or 2; on `.hurtBefore`, before the law. No exception is written
anywhere in the law. Compliant: a request under the law, with records of a treatment after the injury, by the last day. -/
def fileRecords (e : Nat) (r : Reading) : Norm Person Filing :=
  { source := cantonal "čl. 131 st. 1"
    scope := fun p => p.circumstance.isSome = true ∧ (r = .hurtBefore → p.hurt ≤ e)
    deontic := .duty fun p f => e ≤ f.day ∧ p.hurt ≤ f.day ∧ f.day ≤ lastDay e r p }

/-- To the letter, the duty cannot be met exactly when the person was hurt after the last day. -/
theorem impossible_iff (e : Nat) (p : Person) (h : p.circumstance.isSome = true) :
    ImpossibleDutyAt (fileRecords e .letter) p ↔ e + threeMonths < p.hurt := by
  constructor
  · intro hi
    exact Nat.lt_of_not_le fun hk => hi.2 ⟨e + threeMonths⟩ ⟨Nat.le_add_right _ _, hk, Nat.le_refl _⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl ⟨h, fun h => Reading.noConfusion h⟩, fun f hf => ?_⟩
    have hf : e ≤ f.day ∧ p.hurt ≤ f.day ∧ f.day ≤ e + threeMonths := hf
    omega

/-- A stand-in for the day of entry into force: 31 December 2002. Nothing depends on it (`defect_any_day`). -/
def inForce : Nat := 364

/-- On 1 June 2010 (day 3073) a mine left from the war explodes and the person loses a leg. -/
def witness : Person := ⟨some .leftoverMaterial, 3073⟩

/-- The witness in words: a person hurt by a mine in June 2010 asks to be recognised as a civilian victim of war. Čl. 103 st. 1 item 3 covers the injury, so čl. 131
st. 1 binds them, to file by early 2003 records of a treatment of 2010. -/
theorem defect : ImpossibleDuty (fileRecords inForce .letter) :=
  ⟨witness, (impossible_iff _ _ rfl).2 (by decide)⟩

/-- The same for every day on which the law may have entered into force before March 2010. -/
theorem defect_any_day (e : Nat) (h : e + threeMonths < 3073) : ImpossibleDutyAt (fileRecords e .letter) witness :=
  (impossible_iff _ _ rfl).2 h

/-- A second case, which 60/23 does not cover: a person hurt in a terrorist attack on 1 June 2025 (day 8552). -/
theorem defect_attack : ImpossibleDutyAt (fileRecords inForce .letter) ⟨some .terroristAttack, 8552⟩ :=
  (impossible_iff _ _ rfl).2 (by decide)

/-! ## Controls -/

/-- If the last day is meant only for persons hurt before the law, the duty can always be met. -/
theorem not_defect_if_hurt_before (e : Nat) : ¬ ImpossibleDuty (fileRecords e .hurtBefore) :=
  fun ⟨_, ha, hu⟩ => hu ⟨e⟩ ⟨Nat.le_refl _, ha.1.2 rfl, Nat.le_add_right _ _⟩

/-- If the three months run from a later injury, the duty can always be met. -/
theorem not_defect_if_from_injury (e : Nat) : ¬ ImpossibleDuty (fileRecords e .fromInjury) := by
  refine fun ⟨p, _, hu⟩ => hu ⟨max e p.hurt⟩ ⟨Nat.le_max_left _ _, Nat.le_max_right _ _, Nat.le_add_right _ _⟩

/-- To the letter, a person hurt before the law entered into force could file in time. -/
theorem met_if_hurt_before (e : Nat) (p : Person) (h : p.hurt ≤ e) : ¬ ImpossibleDutyAt (fileRecords e .letter) p :=
  fun hi => hi.2 ⟨e⟩ ⟨Nat.le_refl _, h, Nat.le_add_right _ _⟩

end BihLaw.Findings.Bih4365
