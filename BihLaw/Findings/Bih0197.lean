import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0197: the invalidity pension belongs from the day invalidity arose (RS ZPIO čl. 132 st. 1–2), but the right to a pension is secured only after insurance ends (čl. 87 st. 1), and an employee is still insured on that day

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka
Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS);
not an official consolidated text, the corpus's consolidation). Čl. 87 as worded by 103/15 čl. 9; čl. 132 the 134/11
text, unchanged. Formalized in MH-134.

The norms. 'Pravo na penziju obezbjeđuje se nakon prestanka osiguranja' (čl. 87, first, unnumbered paragraph); its
st. 2 (103/15) exempts only the insured persons of čl. 12, 13 and 14 and only 'u postupku ostvarivanja prava na
starosnu penziju'. 'Pravo na invalidsku penziju osiguranik ima od dana nastanka invalidnosti' (čl. 132 st. 1); 'Kao
dan nastanka invalidnosti, kao osnov za invalidsku penziju, organ vještačenja Fonda može utvrditi najranije dan
podnošenja zahtjeva' (st. 2).

Why an employee is insured on that day. Insurance follows employment (čl. 10 st. 1 tač. a, čl. 11 tač. a), and under
the Zakon o radu RS (1/16 …) čl. 176 tač. 1 employment ends, on a loss of working capacity, 'danom dostavljanja
formalnog obavještenja o gubitku radne sposobnosti poslodavcu od strane nadležnog organa', which follows the finding,
which follows the request. So an employee who files from employment is insured on the earliest invalidity day st. 2
allows, and for some time after.

Modelling choices.
* Situation: a day in the life of an insured person whose loss of working capacity the expert organ established with
  the conditions of an invalidity pension met (čl. 49 st. 3, čl. 60); whether the day is on or after the day of
  invalidity the organ fixed (no earlier than the request, st. 2); whether he is still insured that day. Čl. 87 st. 2
  lifts st. 1 only for the old-age pension of the insured of čl. 12–14, so it is no exception here. The type holds
  only invalidity pension cases, for both norms alike.
* Conduct: whether the invalidity pension belongs to him for that day.
* The reading of čl. 87 st. 1 the finding rests on: 'obezbjeđuje se nakon prestanka osiguranja' says from when the
  right is secured, so no pension belongs for a day of insurance. The act reads its parallel provisions so: the
  old-age pension belongs 'od prvog narednog dana nakon prestanka osiguranja' (čl. 131 st. 1), and a family pension
  is suspended 'za period trajanja osiguranja' (čl. 141); once a right is secured, later insurance does not take it
  away (čl. 142), which fits a rule on when the right begins. The other reading, that a right existing from the day
  of invalidity is merely paid out after insurance ends (arrears included), removes the collision; it would give
  the worker a wage or sick-leave pay and a pension for the same days, and it leaves čl. 87 st. 1 saying nothing
  about the period.
* No priority clause: neither article has an 'izuzetno' or 'ako ovim zakonom nije drugačije određeno'. The two
  conditions cross (čl. 87 also covers days of insurance before the day of invalidity; čl. 132 also covers days after
  insurance ended), so neither is the narrower; one act, so posterior does not apply. 134/11 named the invalidity
  pension in čl. 87 expressly ('Pravo na starosnu i invalidsku penziju', the words 103/15 čl. 9 replaced, as the
  corpus's amendment record has them), and 103/15 widened the article to every pension: the legislature meant čl. 87 for invalidity pensions too.
-/

namespace BihLaw.Findings.Bih0197

/-- A day in the life of an insured person whose invalidity the expert organ established. -/
structure Day where
  /-- The expert organ established a loss of working capacity (čl. 49 st. 3) and the conditions of an invalidity
  pension are met (čl. 60). -/
  invalidityPensionConditionsMet : Bool
  /-- The day is on or after the day of invalidity the organ fixed (čl. 132 st. 2: no earlier than the request). -/
  onOrAfterInvalidityDay : Bool
  /-- The person is still insured on the day (čl. 10, 11; Zakon o radu RS čl. 176 tač. 1). -/
  insuredOnDay : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- čl. 132 st. 1: "Pravo na invalidsku penziju osiguranik ima od dana nastanka invalidnosti."; st. 2: "Kao dan
nastanka invalidnosti, kao osnov za invalidsku penziju, organ vještačenja Fonda može utvrditi najranije dan
podnošenja zahtjeva."

Conditions encoded: the conditions of an invalidity pension are met; the day is on or after the day of invalidity
the organ fixed (no earlier than the request). Compliant: the pension belongs for the day. -/
def fromInvalidityDay : Norm Day Bool :=
  { source := src "čl. 132 st. 1, 2"
    enacted := 20120101
    scope := fun d => d.invalidityPensionConditionsMet = true ∧ d.onOrAfterInvalidityDay = true
    deontic := .duty fun _ belongs => belongs = true }

/-- čl. 87 (first paragraph, unnumbered): "Pravo na penziju obezbjeđuje se nakon prestanka osiguranja."; st. 2: "Na
osiguranike iz čl. 12, 13. i 14. ovog zakona u postupku ostvarivanja prava na starosnu penziju ne primjenjuje se stav
1. ovog člana." (an old-age pension only, so no exception for the invalidity pension).

Conditions encoded: the conditions of an invalidity pension are met (a right to a pension); the person is insured on
the day. Compliant: no pension belongs for the day (read as the day from which the right is secured). -/
def afterInsuranceEnds : Norm Day Bool :=
  { source := src "čl. 87 st. 1"
    enacted := 20120101
    scope := fun d => d.invalidityPensionConditionsMet = true ∧ d.insuredOnDay = true
    deontic := .duty fun _ belongs => belongs = false }

/-- Witness: a company employee on long sick leave files for an invalidity pension on 3 March 2025. The expert organ
finds a loss of working capacity caused by illness, with the staž čl. 60 st. 1 requires, and fixes 3 March 2025 as
the day invalidity arose. The employer receives the formal notice of the loss on 20 May 2025, so employment and
insurance end that day. The day is 3 March 2025. -/
def witness : Day :=
  { invalidityPensionConditionsMet := true, onOrAfterInvalidityDay := true, insuredOnDay := true }

/-- A day after insurance ended (21 May 2025): only čl. 132. -/
def afterEnd : Day := { witness with insuredOnDay := false }

/-- A day of insurance before the day of invalidity (1 February 2025): only čl. 87. -/
def beforeInvalidity : Day := { witness with onOrAfterInvalidityDay := false }

theorem collide : Collide fromInvalidityDay afterInsuranceEnds witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h₁, h₂⟩ => Bool.noConfusion (h₁.symm.trans h₂)⟩

/-- The witness in words: on 3 March 2025, the day of invalidity the organ fixed, the employee is still employed and
insured. Under čl. 132 st. 1 the invalidity pension belongs to him from that day; under čl. 87 st. 1 the right to a
pension is secured only after insurance ends, so not for that day (nor for any day until 20 May). No decision of the
Fund honours both. The two provisions are of one act with no clause on priority, and their conditions cross (a day
after 20 May falls only under čl. 132, a day of insurance before 3 March only under čl. 87): no rule settles the
collision. -/
theorem conflict : GenuineConflict fromInvalidityDay afterInsuranceEnds :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (show fromInvalidityDay.scope afterEnd from ⟨rfl, rfl⟩) (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (show afterInsuranceEnds.scope beforeInvalidity from ⟨rfl, rfl⟩)
      (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Once insurance has ended the two agree: only čl. 132 governs, and the pension belongs. -/
theorem no_collision_after_insurance_ends (d : Day) (h : d.insuredOnDay = false) :
    ¬ Collide fromInvalidityDay afterInsuranceEnds d :=
  fun ⟨_, ⟨⟨_, hi⟩, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hi)

end BihLaw.Findings.Bih0197
