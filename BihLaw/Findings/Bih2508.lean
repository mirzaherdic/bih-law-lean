import BihLaw.Defects

/-!
# BIH-2508: the child allowance ends if the legal representative did not deliver proof 'u propisanom roku' (FBiH law on material support to families with children čl. 16 tač. d), a time limit that 58/24 removed

Formalized in MH-1867. Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine ("the Law"): Službene novine Federacije
BiH 52/22, 58/24 (26. 7. 2024; applied in `corpus/`).

* čl. 16: 'Pravo na dječji dodatak prestaje: … d) ukoliko zakonski zastupnik djeteta nije u propisanom roku dostavio dokaze o ispunjavanju uslova za
  nastavak ostvarivanja prava'.
* čl. 15 as replaced by 58/24 čl. 6: the right 'traje dok postoje uslovi' (st. 2); 'Prvostepeni organ će najmanje jednom godišnje po službenoj dužnosti
  izvršiti provjeru ispunjenosti uslova za nastavak ostvarivanja prava' (st. 3).
* Before 58/24 the representative had to renew the application in the month before the right ended. The rulebook 69/22 čl. 24 st. 1 repeats it:
  'U skladu s odredbom iz člana 15. stav (3) Zakona, zakonski zastupnik … dužan je obnoviti zahtjev za nastavak ostvarivanja prava … u mjesecu prije isteka
  prava'. The rulebook 71/24 čl. 30 repealed it.
* čl. 25: the representative must report a change 'u roku od 15 dana od nastale promjene'. That is a report of a change, not proof that the conditions still hold.
* The rulebook in force (71/24, 4/25), read whole: čl. 26 repeats the check of the authority's own motion; čl. 27 st. 2 lets the authority ask the applicant
  for single documents and names no time limit.

**The reading.** 'Propisan' is a time limit laid down by a regulation. The Law keeps it apart from one an authority sets: čl. 28 st. 2 has the money returned
'u roku koji pismenom obavijesti … odredi nadležni prvostepeni ili drugostepeni organ', and čl. 48 uses 'propisati' of a bylaw. So does the Zakon o upravnom postupku
(2/98, 48/99, 61/22), which the Law applies subsidiarily (čl. 22 st. 3), čl. 97 st. 2: 'Ako rokovi nisu određeni zakonom ili drugim propisom, određuje ih … službena osoba
koja vodi postupak.' Not taken: that a time limit the official sets under that clause is enough. Then the rule has cases (`live_if_set_by_official`), so the
finding rests on the reading.

**Rights from before 58/24.** Under the first text the rule had cases (`live_under_first_text`); the finding is about the rule since the amendment. A new
regulation that sets such a time limit would give it cases again.
-/

namespace BihLaw.Findings.Bih2508

open BihLaw

/-- The time limits a legal representative of a child with the allowance may have to keep. -/
inductive Limit where
  /-- the month before the right ends (čl. 15 st. 3 of 52/22 as published) -/
  | renewal
  /-- 15 days from a change (čl. 25) -/
  | reportOfChange
  /-- set by the official who asks for a document (ZUP čl. 97 st. 2) -/
  | setByOfficial
  deriving DecidableEq, Repr

/-- The texts of the Law and of the rulebook made under it. -/
inductive Text where
  /-- 52/22 with 69/22 -/
  | first
  /-- with 58/24, and the rulebook 71/24 with 4/25 -/
  | since5824
  deriving DecidableEq, Repr

/-- The time limits laid down by the Law or a regulation in each text. -/
def InRegulation : Text → Limit → Prop
  | .first, .renewal => True
  | .since5824, .renewal => False
  | _, .reportOfChange => True
  | _, .setByOfficial => False

/-- What must be delivered within the limit is proof 'o ispunjavanju uslova za nastavak ostvarivanja prava'. -/
def ForProof : Limit → Prop
  | .renewal => True
  | .reportOfChange => False
  | .setByOfficial => True

/-- A time limit that ran for the representative. -/
structure Case where
  limit : Limit
  /-- what was due was not delivered in time -/
  missed : Bool
  deriving Repr

/-- čl. 16 tač. d (quoted above), with `P` for 'propisan'. Conditions encoded: the time limit is a prescribed one, it is one for proof of continued
conditions, and it was missed. No exception is written elsewhere. Conduct: whether the right is ended. -/
def endsWith (P : Limit → Prop) : Norm Case Bool :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 16 tač. d" }
    enacted := 20220709
    scope := fun s => P s.limit ∧ ForProof s.limit ∧ s.missed = true
    deontic := .duty fun _ ended => ended = true }

def ends (t : Text) : Norm Case Bool := endsWith (InRegulation t)

/-- Since 58/24 no regulation sets a time limit for proof of continued conditions, so none can be missed. -/
theorem defect : DeadRule (ends .since5824) := by
  intro ⟨l, _⟩ ⟨hp, hf, _⟩
  cases l
  · exact hp
  · exact hf
  · exact hp

/-- Control: under the first text a representative who did not renew in time met the conditions. -/
theorem live_under_first_text : ¬ DeadRule (ends .first) :=
  not_deadRule_of_scope (s := ⟨.renewal, true⟩) ⟨trivial, trivial, rfl⟩

/-- The reading not taken: a time limit set by the official is 'propisan' too. Then the rule has cases. -/
theorem live_if_set_by_official :
    ¬ DeadRule (endsWith fun l => InRegulation .since5824 l ∨ l = .setByOfficial) :=
  not_deadRule_of_scope (s := ⟨.setByOfficial, true⟩) ⟨Or.inr rfl, trivial, rfl⟩

end BihLaw.Findings.Bih2508
