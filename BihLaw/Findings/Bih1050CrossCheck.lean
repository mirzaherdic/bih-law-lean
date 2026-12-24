import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1050, cross-check (MH-1215)

Second formalization, written without reading `BihLaw.Findings.Bih1050` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1215 and the text in `corpus/` of Zeničko-dobojski kanton's Zakon o
osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje (11/97, 2/98, 11/98).

**How it arose.** As adopted (11/97) čl. 17 agreed with čl. 15: "Direktora Zavoda … imenuje Upravni odbor na prijedlog
ministra, uz saglasnost Vlade". 2/98 čl. 6 replaced čl. 17 and left čl. 15 st. 1 alineja 11 as it was, though its čl. 8
changed another word in čl. 15. The text says nothing on which of the two prevails.

**Consent is not appointment.** Under alineja 11 the Government consents to the board's act; under čl. 17 the act is
the Government's own. The appointment is one act, and its issuer is one body: the conduct below is that act.

**The acting director** (čl. 24: "Vlada će imenovati Upravni odbor i vršioca dužnosti direktora") is not the director
of čl. 15 and 17, so both norms leave that office out.
-/

namespace BihLaw.Findings.Bih1050CrossCheck

open BihLaw

/-- The office to be filled or vacated. -/
inductive Office where
  | direktor
  | vrsilacDuznosti
  deriving DecidableEq, Repr

/-- 'imenuje i razrješava': both articles cover both acts. -/
inductive Act where
  | imenovanje
  | razrjesenje
  deriving DecidableEq, Repr

inductive Body where
  | upravniOdbor
  | vladaKantona
  deriving DecidableEq, Repr

/-- An appointment or dismissal at the Institute that is to be made. -/
structure Situation where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  office : Office
  act : Act
  deriving DecidableEq, Repr

/-- The act by which the director is appointed or dismissed. -/
structure Conduct where
  /-- the body whose act it is -/
  issuer : Body
  onMinistersProposal : Bool
  governmentConsent : Bool
  deriving DecidableEq, Repr

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje"
    gazette := "Službene novine Zeničko-dobojskog kantona 11/97, 2/98, 11/98", article }

/-- Čl. 15 st. 1 alineja 11: "Upravni odbor Zavoda: … imenuje i razriješava direktora Zavoda na prijedlog ministra
zdravlja uz saglasnost Vlade". -/
def boardAppoints : Norm Situation Conduct :=
  { source := zdk "čl. 15 st. 1 alineja 11"
    enacted := 19970826
    scope := fun s => 19980220 ≤ s.day ∧ s.office = .direktor
    deontic := .duty fun _ c =>
      c.issuer = .upravniOdbor ∧ c.onMinistersProposal = true ∧ c.governmentConsent = true }

/-- Čl. 17, as replaced by 2/98 čl. 6 (in force 20. 2. 1998): "Direktora Zavoda imenuje i razrješava Vlada Kantona na
prijedlog ministra". Both scopes begin on that day: the text formalized is the one in force since. -/
def governmentAppoints : Norm Situation Conduct :=
  { source := zdk "čl. 17"
    enacted := 19980220
    scope := fun s => 19980220 ≤ s.day ∧ s.office = .direktor
    deontic := .duty fun _ c => c.issuer = .vladaKantona ∧ c.onMinistersProposal = true }

/-- In every appointment or dismissal of the director since 2/98 the two collide. -/
theorem collide_always {s : Situation} (h : 19980220 ≤ s.day) (ho : s.office = .direktor) :
    Collide boardAppoints governmentAppoints s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h, ho⟩, Norm.applies_of_no_exceptions rfl ⟨h, ho⟩, ?_⟩
  intro c ⟨hb, hg⟩
  have e := hb.1.symm.trans hg.1
  cases e

/-- A director is to be appointed today. -/
def witness : Situation := { day := 20261224, office := .direktor, act := .imenovanje }

/-- Witness: the Institute needs a new director and the minister has proposed one. By čl. 15 st. 1 alineja 11 the
appointment is the governing board's act, with the Government's consent; by čl. 17 it is the Government's own act. Both
are in one law, with the same conditions and no clause on priority, so neither is settled over the other. -/
theorem conflict : GenuineConflict boardAppoints governmentAppoints :=
  ⟨witness, collide_always (by decide) rfl,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- An acting director is no case of the conflict. -/
theorem no_conflict_acting {s : Situation} (h : s.office = .vrsilacDuznosti) :
    ¬ GenuineConflictAt boardAppoints governmentAppoints s := by
  intro hg
  have e := h.symm.trans hg.1.1.1.2
  cases e

end BihLaw.Findings.Bih1050CrossCheck
