import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0075: appeal fee at exactly 9 000 000 KM: 11 250 KM (ZJN čl. 108 st. 1 tač. f, 'do 9.000.000,00 KM') vs 15 000 KM (tač. g, 'jednaka ili veća od 9.000.000,00 KM')

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text). Formalized in MH-313.

Čl. 108 st. 1 sets the fee for opening the appeal procedure in seven classes of the procurement's
estimated value. Class f ends 'do 9.000.000,00 KM' and class g begins at a value 'jednaka ili veća od
9.000.000,00 KM': a procurement whose estimated value is exactly 9 000 000,00 KM is in both, and the two
classes set different fees. The amount is not indifferent: the contracting authority must check that the
proof of payment is of the fee 'u iznosu propisanom ovim članom' (st. 4), and an appeal without proof of
the fee 'u iznosu propisanom članom 108.' is rejected as irregular with no call to correct it and no
appeal to the URŽ (čl. 100 st. 3).

Modelling choices.
* Situation: one appeal, with the estimated value from the tender documents on which the fee is paid
  (st. 2; for an appeal against some lots only, their value or the sum of their values, st. 3), in
  hundredths of a KM, so that the classes' bounds '800.001,00' and '9.000.000,00' are exact.
* Conduct: the fee the authority requires as 'propisan' when it checks the proof of payment (st. 4,
  čl. 100 st. 3), in KM. Each class fixes one amount: 'u iznosu od'.
* St. 5 (the value unknown when the appeal is lodged, or not published: 2 000 KM) is written as an
  `Exception` of both classes alike: neither class can be applied without the value.
* The classes' remaining conditions are the value bounds; no clause of the article or of the law
  orders f and g, and neither class is inside the other (10 000 000,00 KM is in g only, 800 001,00 KM
  in f only).
-/

namespace BihLaw.Findings.Bih0075

/-- An appeal, as far as čl. 108 fixes its fee. -/
structure Appeal where
  /-- The estimated value on which the fee is paid (st. 2–3), in hundredths of a KM. -/
  value : Nat
  /-- The estimated value is known when the appeal is lodged and was published (st. 5). -/
  valueKnown : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- ZJN čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe
URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM." -/
def unknownValue : Exception Appeal :=
  { source := lawSource "čl. 108 st. 5", holds := fun a => a.valueKnown = false }

/-- ZJN čl. 108 st. 1 tač. f: "Žalilac je obavezan platiti naknadu za pokretanje žalbenog postupka u
iznosu od: … f) 11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM;"

Conditions encoded: the estimated value from 800 001,00 KM to 9 000 000,00 KM, both bounds included
('od … do'); st. 5 as an exception. Compliant: a fee of 11 250 KM. -/
def classF : Norm Appeal Nat :=
  { source := lawSource "čl. 108 st. 1 tač. f"
    scope := fun a => 80000100 ≤ a.value ∧ a.value ≤ 900000000
    exceptions := [unknownValue]
    deontic := .duty fun _ fee => fee = 11250 }

/-- ZJN čl. 108 st. 1 tač. g: "g) 15.000,00 KM kada je vrijednost nabavke jednaka ili veća od
9.000.000,00 KM."

Conditions encoded: the value equal to or greater than 9 000 000,00 KM; st. 5 as an exception.
Compliant: a fee of 15 000 KM. -/
def classG : Norm Appeal Nat :=
  { source := lawSource "čl. 108 st. 1 tač. g"
    scope := fun a => 900000000 ≤ a.value
    exceptions := [unknownValue]
    deontic := .duty fun _ fee => fee = 15000 }

/-- Witness: an appeal in a procurement whose estimated value, published in the tender documents, is
exactly 9 000 000,00 KM. -/
def witness : Appeal := { value := 900000000, valueKnown := true }

theorem applies_of_known {n : Norm Appeal Nat} {a : Appeal} (hn : n.exceptions = [unknownValue])
    (hs : n.scope a) (hk : a.valueKnown = true) : n.applies a := by
  refine ⟨hs, ?_⟩
  rw [hn]
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  simp [unknownValue, hk]

theorem collide : Collide classF classG witness :=
  ⟨applies_of_known rfl (show 80000100 ≤ 900000000 ∧ 900000000 ≤ 900000000 by decide) rfl,
    applies_of_known rfl (show 900000000 ≤ 900000000 by decide) rfl,
    fun fee ⟨h1, h2⟩ => by simp at h1 h2; omega⟩

/-- 800 001,00 KM is in class f only, 10 000 000,00 KM in class g only: neither class is narrower. -/
theorem incomparable : ¬ MoreSpecific classF classG ∧ ¬ MoreSpecific classG classF :=
  ⟨not_moreSpecific_of (t := { value := 80000100, valueKnown := true })
      (show 80000100 ≤ 80000100 ∧ 80000100 ≤ 900000000 by decide)
      (show ¬ 900000000 ≤ 80000100 by decide),
    not_moreSpecific_of (t := { value := 1000000000, valueKnown := true })
      (show 900000000 ≤ 1000000000 by decide)
      (show ¬ (80000100 ≤ 1000000000 ∧ 1000000000 ≤ 900000000) by decide)⟩

/-- The witness in words: a contracting authority publishes tender documents for works with an estimated
value of exactly 9 000 000,00 KM, and a tenderer appeals. Class f ('od 800.001,00 KM do 9.000.000,00
KM') requires a fee of 11 250 KM, class g ('jednaka ili veća od 9.000.000,00 KM') one of 15 000 KM; no
amount is both. One act, neither class narrower than the other, no clause on priority: the collision is
genuine. -/
theorem conflict : GenuineConflict classF classG :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap is that one value: below it only class f governs, above it only class g. -/
theorem overlap_only_at_threshold (a : Appeal) (hf : classF.scope a) (hg : classG.scope a) :
    a.value = 900000000 := by
  simp only [classF, classG] at hf hg
  omega

end BihLaw.Findings.Bih0075
