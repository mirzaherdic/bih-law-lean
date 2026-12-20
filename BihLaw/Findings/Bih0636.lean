import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0636: daily charge for raw milk at the place of production on a day of exactly 10 tonnes: 12,00 KM 'od 10 do 25 t' vs 10,00 KM 'od 5 do 10 t' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede, čl. 10 tač. 5 a–b)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i
kontrolu na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21;
in force on the day after publication, čl. 34). The amending rulebooks do not touch čl. 5–19, so čl. 10 is read as
51/11 printed it. Formalized in MH-719.

Čl. 10: 'Za veterinarsko-zdravstveni pregled i kontrolu namirnica životinjskog porijekla na mjestu proizvodnje
plaća se dnevno naknada za: … 5. Sirovo mlijeko a) od 10 do 25 t 12,00 KM b) od 5 do 10 t 10,00 KM c) od 2,5 do 5
t 7,00 KM d) do 2,5 t 5,00 KM'

Modelling choices.
* Situation: one day on which raw milk is examined and controlled at the place of production, with the day's
  quantity of raw milk in kilograms (10 t is exactly 10.000 kg; 2,5 t is 2.500 kg, so kilograms make every end of
  the list exact). No article carves cases out of čl. 10; čl. 4 applies to every point alike and is left out.
* Conduct: the day's charge for raw milk, in fening ('plaća se dnevno naknada za: … Sirovo mlijeko'). Each
  sub-point fixes one amount for its band (flat, not per tonne); the day is charged once, so two different amounts
  for one day clash.
* Reading of the ends (the reading the finding rests on): 'od 5 do 10 t' includes 10 t and 'od 10 do 25 t'
  includes 10 t, so where a band ends 'do N' and the next begins 'od N', N is in both. The same article supports
  it: in tač. 1 (eggs) the drafter started each next band one kilogram up ('do 1.000 kg', 'od 1.001 kg do 1.500
  kg', 'od 1.501 kg'), which shows 'do' and 'od' each take their own number. Against it: čl. 5 writes 'do
  uključujući' where it stresses inclusion, and a reader may take a band ending 'do 10 t' next to one beginning
  'od 10 t' to stop just below 10 t (a continuous ladder, the likely intent); read so, the overlap disappears. The
  text does not say which.
* The list runs from the largest band down and has no band above 25 t (`noBandAbove25t`); that hole is a matter
  for a gap candidate, not for this finding.
* Priority: two sub-points of one point of one article of one act; no clause of the rulebook says which prevails;
  neither band contains the other (20.000 kg is in a) only, 7.000 kg in b) only).
-/

namespace BihLaw.Findings.Bih0636

/-- One day of examination of raw milk under čl. 10 tač. 5. -/
structure Day where
  /-- The 'veterinarsko-zdravstveni pregled i kontrola' of the raw milk was carried out 'na mjestu proizvodnje'. -/
  examinedAtProduction : Bool
  /-- The day's quantity of raw milk, in kilograms. -/
  kg : Nat
  deriving Repr

/-- Conduct: the day's charge for raw milk, in fening (1/100 KM). -/
abbrev Fening := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- Čl. 10 tač. 5 a): "Za veterinarsko-zdravstveni pregled i kontrolu namirnica životinjskog porijekla na mjestu
proizvodnje plaća se dnevno naknada za: … 5. Sirovo mlijeko a) od 10 do 25 t 12,00 KM"

Conditions encoded: raw milk examined at the place of production, from 10.000 to 25.000 kg that day, both included
('od … do'). Compliant: 12,00 KM. -/
def pointA : Norm Day Fening :=
  { source := src "čl. 10 tač. 5 a)"
    scope := fun d => d.examinedAtProduction = true ∧ 10000 ≤ d.kg ∧ d.kg ≤ 25000
    deontic := .duty fun _ a => a = 1200 }

/-- Čl. 10 tač. 5 b): "b) od 5 do 10 t 10,00 KM"

Conditions encoded: as a), and from 5.000 to 10.000 kg, both included. Compliant: 10,00 KM. -/
def pointB : Norm Day Fening :=
  { source := src "čl. 10 tač. 5 b)"
    scope := fun d => d.examinedAtProduction = true ∧ 5000 ≤ d.kg ∧ d.kg ≤ 10000
    deontic := .duty fun _ a => a = 1000 }

/-- Čl. 10 tač. 5 c): "c) od 2,5 do 5 t 7,00 KM". Used only in the controls. -/
def pointC : Norm Day Fening :=
  { source := src "čl. 10 tač. 5 c)"
    scope := fun d => d.examinedAtProduction = true ∧ 2500 ≤ d.kg ∧ d.kg ≤ 5000
    deontic := .duty fun _ a => a = 700 }

/-- Čl. 10 tač. 5 d): "d) do 2,5 t 5,00 KM". Used only in the controls. -/
def pointD : Norm Day Fening :=
  { source := src "čl. 10 tač. 5 d)"
    scope := fun d => d.examinedAtProduction = true ∧ d.kg ≤ 2500
    deontic := .duty fun _ a => a = 500 }

/-- Witness: raw milk examined at the place of production, exactly 10 tonnes that day. -/
def witness : Day := { examinedAtProduction := true, kg := 10000 }

theorem collide : Collide pointA pointB witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show true = true ∧ 10000 ≤ 10000 ∧ 10000 ≤ 25000 from ⟨rfl, by decide, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show true = true ∧ 5000 ≤ 10000 ∧ 10000 ≤ 10000 from ⟨rfl, by decide, by decide⟩),
    fun a ⟨(h1 : a = 1200), (h2 : a = 1000)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 20.000 kg is in a) only, 7.000 kg in b) only: neither band is narrower. -/
theorem incomparable : ¬ MoreSpecific pointA pointB ∧ ¬ MoreSpecific pointB pointA :=
  ⟨not_moreSpecific_of (t := { examinedAtProduction := true, kg := 20000 })
      (show true = true ∧ 10000 ≤ 20000 ∧ 20000 ≤ 25000 from ⟨rfl, by decide, by decide⟩)
      (show ¬ (true = true ∧ 5000 ≤ 20000 ∧ 20000 ≤ 10000) from fun h => absurd h.2.2 (by decide)),
    not_moreSpecific_of (t := { examinedAtProduction := true, kg := 7000 })
      (show true = true ∧ 5000 ≤ 7000 ∧ 7000 ≤ 10000 from ⟨rfl, by decide, by decide⟩)
      (show ¬ (true = true ∧ 10000 ≤ 7000 ∧ 7000 ≤ 25000) from fun h => absurd h.2.1 (by decide))⟩

/-- The witness in words: on a day on which 10 tonnes of raw milk are examined at the place of production, the
quantity is 'od 10 do 25 t', so tač. 5 a) fixes the day's charge at 12,00 KM, and 'od 5 do 10 t', so tač. 5 b)
fixes it at 10,00 KM. The day is charged once, and no amount is both. One point of one act, neither band narrower
than the other, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict pointA pointB :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap of a) and b) is that one quantity. -/
theorem overlap_only_at_10000 (d : Day) (ha : pointA.scope d) (hb : pointB.scope d) : d.kg = 10000 := by
  simp only [pointA, pointB] at ha hb
  omega

/-- The same shape at 5 t (b) 10,00 KM against c) 7,00 KM); the finding does not record it apart. -/
theorem also_at_5000 : Collide pointB pointC { examinedAtProduction := true, kg := 5000 } :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show true = true ∧ 5000 ≤ 5000 ∧ 5000 ≤ 10000 from ⟨rfl, by decide, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show true = true ∧ 2500 ≤ 5000 ∧ 5000 ≤ 5000 from ⟨rfl, by decide, by decide⟩),
    fun a ⟨(h1 : a = 1000), (h2 : a = 700)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- The same shape at 2,5 t (c) 7,00 KM against d) 5,00 KM); the finding does not record it apart. -/
theorem also_at_2500 : Collide pointC pointD { examinedAtProduction := true, kg := 2500 } :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show true = true ∧ 2500 ≤ 2500 ∧ 2500 ≤ 5000 from ⟨rfl, by decide, by decide⟩),
    Norm.applies_of_no_exceptions rfl (show true = true ∧ 2500 ≤ 2500 from ⟨rfl, by decide⟩),
    fun a ⟨(h1 : a = 700), (h2 : a = 500)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- Control: above 25 t no sub-point of tač. 5 applies (a hole, not part of this finding). -/
theorem noBandAbove25t (d : Day) (h : 25000 < d.kg) :
    ¬ pointA.scope d ∧ ¬ pointB.scope d ∧ ¬ pointC.scope d ∧ ¬ pointD.scope d := by
  simp only [pointA, pointB, pointC, pointD]
  omega

end BihLaw.Findings.Bih0636
