import BihLaw.Defeasible

/-!
# BIH-3028 (rejected): rules on the exchange of data from the Agency's registers: a special decision of the Council of Ministers (state Zakon o Agenciji za identifikacione dokumente čl. 21 tač. e) and a rulebook of the director with the Council's consent (čl. 23 st. 2 tač. b)

Formalized in MH-2862. Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka BiH (Službeni glasnik BiH 56/08).

* Čl. 21: 'Na prijedlog direktora Agencije, za sve evidencije utvrđene članom 20. ovog zakona posebnom odlukom Vijeća ministara bit će definirano sljedeće: … e) načini i pravila razmjene
  podataka; …'
* Čl. 23 st. 2: 'Uz saglasnost Vijeća ministara, direktor Agencije donijet će … sljedeće akte: … b) Pravilnik o načinu pristupa evidencijama i razmjeni podataka.'

**Two acts.** The law names two acts of two kinds: a 'posebna odluka' of the Council that lays down, for each register, eight matters (purpose, content, sources, delivery, exchange, protection, …),
and a rulebook of the director on access and exchange. Neither provision says 'only'. The Council can define the manner and rules of exchange for the registers and the director can adopt the
rulebook that works them out; the Council's consent to the rulebook keeps the two in line. So one course of conduct honours both (`no_collision`).

Unlike BIH-1083, where čl. 77 cites the very act of čl. 17 st. 2, and BIH-3027, where both provisions give all questions of one subject in the same words to one author, neither provision here takes in
the other's act. This is an inference from the two names, not a clause. The reading not taken, that the exchange is to be regulated in one act only, gives a genuine conflict
(`conflict_if_one_act`).
-/

namespace BihLaw.Findings.Bih3028

open BihLaw

/-- The rules of exchange are to be laid down for a register. -/
structure Register where
  /-- one of the registers of čl. 20 -/
  ofArticle20 : Bool
  deriving DecidableEq, Repr

/-- What is adopted. -/
structure Acts where
  /-- the Council's special decision, on the director's proposal, defines the manner and rules of exchange -/
  councilDecision : Bool
  /-- the director adopts the rulebook on access and exchange with the Council's consent -/
  directorRulebook : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 56/08", article }

/-- Čl. 21 tač. e (quoted above). Condition: a register of čl. 20. -/
def byDecision : Norm Register Acts :=
  { source := src "čl. 21 tač. e"
    enacted := 20080722
    scope := fun r => r.ofArticle20 = true
    deontic := .duty fun _ a => a.councilDecision = true }

/-- Čl. 23 st. 2 tač. b (quoted above). Condition: the same registers ('evidencijama'). -/
def byRulebook : Norm Register Acts :=
  { source := src "čl. 23 st. 2 tač. b"
    enacted := 20080722
    scope := fun r => r.ofArticle20 = true
    deontic := .duty fun _ a => a.directorRulebook = true }

/-- Both acts can be adopted, and then both provisions are met. -/
theorem no_collision (r : Register) : ¬ Collide byDecision byRulebook r :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict byDecision byRulebook :=
  fun ⟨r, h, _⟩ => no_collision r h

/-! ## The reading not taken: one act only -/

def onlyDecision : Norm Register Acts :=
  { byDecision with deontic := .duty fun _ a => a.councilDecision = true ∧ a.directorRulebook = false }

def onlyRulebook : Norm Register Acts :=
  { byRulebook with deontic := .duty fun _ a => a.directorRulebook = true ∧ a.councilDecision = false }

/-- If each provision gave the whole of the exchange to its author alone, the conflict would be genuine. -/
theorem conflict_if_one_act : GenuineConflict onlyDecision onlyRulebook :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.1.symm.trans h2.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3028
