import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1486: who sets the rules of the disciplinary procedure against civil servants of the SBK Ministry of Internal Affairs (SBK Zakon o unutarnjim poslovima čl. 68 vs FBiH Zakon o državnoj službi čl. 55 st. 4, taken over by SBK 7/11)

Rejected in MH-1048: both regulations can be adopted and followed in one procedure.

* SBK Zakon o unutarnjim poslovima (ZUP) čl. 68: 'Postupak za određivanje stegovne i materijalne odgovornosti službenika Ministarstva
  odredit će se Pravilnikom o stegovnoj i materijalnoj odgovornosti, koji donosi ministar.'
* ZUP čl. 17 st. 3 item 3: the minister adopts rulebooks 'radi izvršenja zakona i drugih propisa Kantona'. Čl. 55: the laws and 'drugi
  propisi' on the employment of the canton's administrative staff apply to the Ministry's staff too, unless a law provides otherwise.
* FBiH Zakon o državnoj službi (ZDS), cantonal law by SBK 7/11 čl. 1, čl. 55 st. 4: 'Vlada Federacije donosi podzakonske akte kojima će
  se pobliže urediti povrede službene dužnosti i regulirati pravila disciplinskog postupka.' Čl. 56: who starts and conducts the
  procedure.

Why nothing collides. Each provision tells one body to adopt a regulation; neither says that no other body may, and neither forbids
following the other's. Two regulations on one procedure can stand together: the Government's rules for all civil service bodies, and the minister's rulebook, which executes the laws (čl. 17), for what they leave to the body, and for material
liability, on which čl. 55 st. 4 is silent. So the minister, the Government and whoever conducts the procedure can honour both laws. A rulebook that departs from the ZDS or the Government's rules would be another finding, about that
rulebook; neither text is in corpus/, and nothing is claimed about their content.

Not the same as BIH-1168 (the trainee's exam): there the federal law itself has the exam sat 'prema propisu' of the federal minister, so
the one exam cannot be held by another regulation. ZDS čl. 55 st. 4 gives a power and has no such words.

The reading not taken: čl. 68 reserves the procedure to the rulebook alone, and the ZDS to the Government's acts alone. Then the pair is
a genuine conflict (`genuine_if_exclusive`).
-/

namespace BihLaw.Findings.Bih1486

open BihLaw

/-- Staff of a cantonal civil service body. -/
inductive Staff where
  | civilServant
  | employee
  /-- Outside the ZDS (čl. 5 st. 6). -/
  | policeOfficer
  deriving DecidableEq, Repr

/-- A disciplinary procedure against a member of staff. -/
structure Procedure where
  inMinistry : Bool
  staff : Staff
  deriving DecidableEq, Repr

/-- Which regulations are adopted and followed in the procedure. -/
structure Rules where
  /-- The minister's rulebook. -/
  rulebook : Bool
  /-- The bylaws of the Government of the Federation. -/
  governmentBylaws : Bool
  deriving DecidableEq, Repr

/-- Whether each provision reserves the procedure to its own regulation. -/
inductive Reading where
  /-- Each asks for its regulation and does not exclude the other. Taken here. -/
  | concurrent
  /-- Each reserves the rules to its own regulation. Not taken. -/
  | exclusive
  deriving DecidableEq, Repr

def zupAct : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"
def zdsAct : String := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine"

/-- ZUP čl. 68 (quoted above).

Conditions encoded: a 'službenik' of the Ministry, read widely as any staff. Compliant: the minister's rulebook sets the procedure; on the exclusive
reading, it alone. `overrides`: čl. 55, 'ako zakonom nije drugačije propisano'. -/
def ministersRulebook (r : Reading) : Norm Procedure Rules :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := zupAct,
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article := "čl. 68" }
    enacted := 20021206
    scope := fun p => p.inMinistry = true
    overrides := fun src => src.act = zdsAct
    deontic := .duty fun _ x => x.rulebook = true ∧ (r = .exclusive → x.governmentBylaws = false) }

/-- ZDS čl. 55 st. 4, as cantonal law (7/11 čl. 1, 2; quoted above).

Conditions encoded: a civil servant, not a police officer. Compliant: the Government's bylaws regulate the procedure; on the exclusive
reading, they alone. `overrides`: čl. 47, 'osim ako ovim zakonom nije drugačije utvrđeno'. -/
def governmentRules (r : Reading) : Norm Procedure Rules :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := zdsAct,
        gazette := "Službene novine Srednjobosanskog kantona 7/11", article := "čl. 1 (ZDS čl. 55 st. 4)" }
    enacted := 20110702
    scope := fun p => p.staff = .civilServant
    overrides := fun src => src.act = zupAct
    deontic := .duty fun _ x => x.governmentBylaws = true ∧ (r = .exclusive → x.rulebook = false) }

/-- With both regulations adopted and followed, both laws are honoured, whoever the procedure is against. -/
theorem compatible (p : Procedure) : ¬ Collide (ministersRulebook .concurrent) (governmentRules .concurrent) p :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨⟨rfl, fun h => Reading.noConfusion h⟩, ⟨rfl, fun h => Reading.noConfusion h⟩⟩

/-- The rejection of BIH-1486. -/
theorem not_genuine : ¬ GenuineConflict (ministersRulebook .concurrent) (governmentRules .concurrent) :=
  fun ⟨p, h⟩ => compatible p h.1

/-- The candidate's witness: proceedings against an administrative civil servant of the Ministry. -/
def witness : Procedure := { inMinistry := true, staff := .civilServant }

/-- Both provisions govern the witness (the rejection is not vacuous). -/
theorem both_apply (r : Reading) : (ministersRulebook r).applies witness ∧ (governmentRules r).applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- On the reading not taken the pair is a genuine conflict; the two priority clauses point opposite ways. -/
theorem genuine_if_exclusive : GenuineConflict (ministersRulebook .exclusive) (governmentRules .exclusive) :=
  ⟨witness, ⟨(both_apply _).1, (both_apply _).2, fun _ ⟨h, h'⟩ => Bool.noConfusion (h.1.symm.trans (h'.2 rfl))⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

end BihLaw.Findings.Bih1486
