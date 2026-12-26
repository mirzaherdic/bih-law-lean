import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2385: a producer without a licence connected to the distribution network: the operator may disconnect it (FBiH Opšti uslovi čl. 71 st. 8) vs must (Zakon o električnoj energiji čl. 63 st. 3)

Zakon o električnoj energiji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 60/23, 'E') and the bylaw made under its čl. 112,
Opšti uslovi za isporuku i snabdijevanje električnom energijom (59/24, 43/25, 'OU'). Formalized in MH-1801.

* E čl. 63 st. 3: 'Operator distributivnog sistema dužan je odbiti pristup, odnosno isključiti sa mreže proizvođača koji ne posjeduje dozvolu za
  obavljanje elektroenergetske djelatnosti u skladu sa ovim zakonom.'
* OU čl. 71 st. 8: 'ODS može isključiti sa mreže proizvođača koji ne posjeduje dozvolu za obavljanje elektroenergetske djelatnosti u skladu sa
  Zakonom.' St. 9: a prior written warning with a time limit; čl. 72 st. 2: then a notice at least eight days before.

Modelling choices.
* Conduct: what the operator does about a connected producer: disconnects it or leaves it connected.
* **'Može' is a choice here.** The neighbouring paragraphs on producers are worded as orders: st. 6 'vrši isključenje', st. 7 'vrši obustavu'. St. 8
  alone says 'može'. Read as a mere statement of competence, it would allow nothing the law forbids (`no_collision_if_competence`).
* **'U skladu sa ovim zakonom'**: E čl. 17 frees some producers from the licence (plants up to 1 MW, own needs, new plants for six months).
  They are not producers without the licence the law asks for; both norms need `licenceRequired`.
* **The warning is not the finding.** E sets no time for the disconnection, so a warning, a time limit and a notice may be ways to carry out
  the duty. The bylaw's norm is written for the moment when all of them have run out without result; even then it leaves the choice.
* Priority: a bylaw against its law; neither yields: `unsettled_of_rank_ne`. *Lex superior* names the law as the norm to apply
  (`law_prevails`) and leaves the defect.
-/

namespace BihLaw.Findings.Bih2385

open BihLaw

/-- A producer of electricity and the distribution system operator. -/
structure Producer where
  /-- connected to the distribution network -/
  connected : Bool
  /-- E asks a licence of it: none of the exemptions of čl. 17 applies -/
  licenceRequired : Bool
  hasLicence : Bool
  /-- warned in writing, the time limit has passed without result (OU čl. 71 st. 9), and the notice of čl. 72 st. 2 was given at least eight days ago -/
  warningAndNoticeSpent : Bool
  deriving Repr

inductive Action where
  | disconnect
  | leaveConnected
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := "čl. 63 st. 3" }

def bylawSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Opšti uslovi za isporuku i snabdijevanje električnom energijom",
    gazette := "Službene novine Federacije BiH 59/24, 43/25", article := "čl. 71 st. 8" }

/-- E čl. 63 st. 3 (quoted above), for a producer already connected ('odnosno isključiti sa mreže'). Conditions encoded: connected, a licence
is required (čl. 14, 17), there is none. Compliant: the operator disconnects it. -/
def law : Norm Producer Action :=
  { source := lawSource
    enacted := 20230817
    scope := fun s => s.connected = true ∧ s.licenceRequired = true ∧ s.hasLicence = false
    deontic := .duty fun _ a => a = .disconnect }

/-- OU čl. 71 st. 8 with st. 9 and čl. 72 st. 2 (quoted above). Conditions encoded: the same, and the warning and notice are spent. Allowed:
to disconnect, or not to. -/
def bylaw : Norm Producer Action :=
  { source := bylawSource
    enacted := 20240808
    scope := fun s => s.connected = true ∧ s.licenceRequired = true ∧ s.hasLicence = false ∧ s.warningAndNoticeSpent = true
    deontic := .permission fun _ a => a = .disconnect ∨ a = .leaveConnected }

/-- Witness: the licence of a 5 MW plant has expired and was not renewed; the operator warned the producer, the time limit passed, the notice was given. -/
def witness : Producer :=
  { connected := true, licenceRequired := true, hasLicence := false, warningAndNoticeSpent := true }

theorem collide : Collide bylaw law witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨.leaveConnected, Or.inr rfl, fun h => Action.noConfusion h⟩⟩

/-- The licence of a connected 5 MW plant has expired and every warning has run out. The bylaw lets the operator leave the plant connected; the
law obliges it to disconnect. A bylaw and its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict bylaw law :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply in the witness. -/
theorem law_prevails : Prevails law bylaw witness :=
  (superior_beats_posterior (a := law) (b := bylaw) rfl (by decide) (fun h => h) (fun h => h) collide.2.1
    collide.1).2

/-- Control: a producer that needs no licence (čl. 17) falls under neither norm. -/
theorem no_collision_exempt (s : Producer) (h : s.licenceRequired = false) : ¬ Collide bylaw law s := by
  intro ⟨_, ⟨⟨_, h', _⟩, _⟩, _⟩
  rw [h] at h'
  exact Bool.noConfusion h'

/-- The reading not taken: 'može' only says that the operator is competent to disconnect. -/
def bylawCompetence : Norm Producer Action := { bylaw with deontic := .permission fun _ a => a = .disconnect }

theorem no_collision_if_competence (s : Producer) : ¬ Collide bylawCompetence law s := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn hp

end BihLaw.Findings.Bih2385
