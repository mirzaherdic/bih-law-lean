import BihLaw.Defects

/-!
# BIH-3958 (rejected): notice of the will of a testator who lives abroad to the court of the testator's residence in Bosnia and Herzegovina (Brčko Zakon o nasljeđivanju čl. 196): no impossible duty

Formalized in MH-2780 from the corpus text of the Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine (36/17, as adopted, not amended).

* Čl. 196, headed 'Obavještavanje suda zavještaočevog prebivališta': 'Ako je testament sastavljen u Osnovnom sudu Brčko distrikta BiH zavještaoca koji nema prebavalište u Brčko distriktu, ili ako je takav testament
  predat Osnovnom sudu Brčko distrikta BiH na čuvanje, ili je pred Osnovnim sudom Brčko distrikta BiH opozvan, Osnovni sud je dužan da o tome odmah izvijesti sud u Bosni i Hercegovini na čijem području zavještalac
  ima prebivalište' ('prebavalište' as published).
* Čl. 198 st. 5: the Osnovni sud opens a will also where 'drugi sud u Bosni i Hercegovini ili inostrani organ' is competent for the estate: the act names foreign bodies where it means them.
* Čl. 128 st. 1, 3: the Osnovni sud enters every will made, deposited or revoked in the Register, wherever the testator lives.

**The reading.** Čl. 196 describes the recipient by a relation: the court in Bosnia and Herzegovina in whose area the testator resides. The notice is owed where there is such a court. For a testator who resides
abroad there is nobody to inform, and the article asks for nothing. BIH-2023 and BIH-2111 read a duty towards a recipient described by a relation in the same way. The duty can then always be met (`not_defect`),
and it keeps its cases (`keeps_cases`).

**What the rejection rests on.** The condition of čl. 196 is only that the testator has no residence in the District, and the text has no exception for residence abroad. Read without the relation, the duty could not
be met (`impossible_if_unconditional`).
-/

namespace BihLaw.Findings.Bih3958

/-- Where the testator has his or her residence ('prebivalište'). -/
inductive Residence where
  | district
  /-- elsewhere in Bosnia and Herzegovina, in the area of this court -/
  | areaOf (court : Nat)
  /-- outside Bosnia and Herzegovina, and none in it -/
  | abroad
  deriving DecidableEq, Repr

/-- What was done before the Osnovni sud. -/
inductive Act where
  | made
  | deposited
  | revoked
  deriving DecidableEq, Repr

structure Will where
  act : Act
  residence : Residence
  deriving DecidableEq, Repr

/-- The court in Bosnia and Herzegovina, outside the District, in whose area the testator resides. -/
def Residence.court : Residence → Option Nat
  | .areaOf k => some k
  | _ => none

/-- Conduct: the court the Osnovni sud informs at once, if any. -/
abbrev Notice := Option Nat

/-- Čl. 196 (quoted above), with the cases in which a notice is owed left open as `owed`. Conditions: a will made, deposited or revoked in the Osnovni sud (each value of `Act`), of a testator without a residence in the
District. Compliant: a notice is given where owed, and only the court of the testator's residence can be its recipient. -/
def inform (owed : Will → Prop) : Norm Will Notice :=
  { source :=
      { jurisdiction := .brcko, rank := .law, act := "Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine"
        gazette := "Službeni glasnik Brčko distrikta BiH 36/17", article := "čl. 196" }
    scope := fun w => w.residence ≠ .district
    deontic := .duty fun w c => (owed w → c ≠ none) ∧ ∀ k, c = some k → w.residence.court = some k }

/-- Čl. 196 as read here: owed where there is a court of the testator's residence. -/
def duty : Norm Will Notice := inform fun w => w.residence.court ≠ none

/-- **The rejection**: the duty can be met in every case. -/
theorem not_defect : ¬ ImpossibleDuty duty :=
  not_impossibleDuty_of_meetable (n := duty) rfl fun w _ => ⟨w.residence.court, fun h => h, fun _ h => h⟩

/-- For a testator who resides elsewhere in Bosnia and Herzegovina the court of that place, and no other, must be informed. -/
theorem keeps_cases (a : Act) (k : Nat) : duty.applies ⟨a, .areaOf k⟩ ∧
    ∀ c : Notice, ((Residence.court (.areaOf k) ≠ none → c ≠ none) ∧ ∀ j, c = some j → Residence.court (.areaOf k) = some j) →
      c = some k := by
  refine ⟨Norm.applies_of_no_exceptions rfl (fun h => Residence.noConfusion h), fun c ⟨h, h'⟩ => ?_⟩
  cases c with
  | none => exact absurd rfl (h (fun e => Option.noConfusion e))
  | some j => exact (h' j rfl).symm

/-- The reading **not** taken, that of the candidate: a notice is owed for every testator without a residence in the District. Then the will of one who resides in Vienna leaves the court no way to comply. -/
theorem impossible_if_unconditional : ImpossibleDuty (inform fun _ => True) := by
  refine (impossibleDuty_iff (n := inform fun _ => True) rfl).2
    ⟨⟨.made, .abroad⟩, Norm.applies_of_no_exceptions rfl (fun h => Residence.noConfusion h), fun c h => ?_⟩
  cases c with
  | none => exact h.1 trivial rfl
  | some k => exact Option.noConfusion (h.2 k rfl)

end BihLaw.Findings.Bih3958
