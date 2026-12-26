import BihLaw.Defeasible

/-!
# BIH-3362: insignificant defect too costly to remove: the customer may choose rescission (ZOO čl. 618 st. 3) vs may not rescind (čl. 620 st. 4)

Formalized in MH-2370. Act: Zakon o obligacionim odnosima (Službeni list SFRJ 29/78 with later changes, taken over in the Federation; "ZOO"). The corpus has the
ekavian edition of a Serbian Government body, not a gazette page; the quotes are from it.

* Čl. 618 st. 1: 'Naručilac koji je uredno obavestio poslenika da izvršeni rad ima neki nedostatak može zahtevati od njega da nedostatak ukloni …' St. 3:
  'Ako uklanjanje nedostatka zahteva preterane troškove, poslenik može odbiti da ga izvrši, ali u tom slučaju naručiocu pripada, po njegovom izboru,
  pravo na sniženje naknade ili raskid ugovora, kao i pravo na naknadu štete.'
* Čl. 620 st. 1: 'Kad izvršeni posao ima nedostatak zbog koga delo nije neupotrebljivo, odnosno kad posao nije izvršen u suprotnosti sa izričitim uslovima
  ugovora, naručilac je dužan dopustiti posleniku da nedostatak otkloni.' St. 3: if it is not removed within the time limit, the customer may remove it at
  the contractor's cost, reduce the remuneration or rescind. St. 4: 'Kad se radi o neznatnom nedostatku, naručilac se ne može koristiti pravom na raskid
  ugovora.'

The conditions cross: čl. 618 st. 3 covers a serious defect too, and work contrary to the express terms; čl. 620 st. 4 also defects cheap to remove.

**Two readings under which nothing collides**, neither said by the text; they point opposite ways.
* Čl. 620 st. 4 limits every rescission for a defect, that of čl. 618 st. 3 too (`no_conflict_if_general_limit`). For it: its words name no paragraph, and
  čl. 131 has the like rule for every contract. It is a ban on using a power the same act gives; of the four conditions of `docs/method/conflicts.md`
  the fourth (another ban of the act that writes its exception, which shows that such bans reach the ground) is missing, so this does not settle the pair.
* Čl. 620 st. 4 limits only the rescission of its own st. 3, after a time limit the contractor let pass (`no_collision_if_only_after_time_limit`). For it:
  its place, and the words 'u tom slučaju … po njegovom izboru' of čl. 618 st. 3.

Situations: work that is finished and received, the rights raised within the periods of čl. 614 to 616, nothing else agreed.
-/

namespace BihLaw.Findings.Bih3362

open BihLaw

/-- A defect, by the facts a court would weigh, in KM. -/
structure Defect where
  removalCost : Nat
  lossOfValue : Nat
  deriving DecidableEq, Repr

structure Work where
  defect : Defect
  /-- The contractor was duly notified (čl. 618 st. 1). -/
  notified : Bool
  /-- The contractor refused to remove the defect (čl. 618 st. 3). -/
  refused : Bool
  /-- The defect makes the work unusable (čl. 619, 620 st. 1). -/
  unusable : Bool
  /-- The work is contrary to the express terms of the contract (čl. 619, 620 st. 1). -/
  againstTerms : Bool
  /-- A time limit set for the removal has run out without it (čl. 620 st. 3). -/
  limitPassed : Bool
  deriving DecidableEq, Repr

inductive Remedy where
  | reduction
  | rescission
  deriving DecidableEq, Repr

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- Čl. 618 st. 3, 'preterane troškove'. -/
def excessive : OpenTerm Defect :=
  { term := "zahteva preterane troškove", source := zoo "čl. 618 st. 3", decidedBy := "the court that decides the dispute"
    why := "the law gives no measure for when the costs of removal are excessive" }

/-- Čl. 620 st. 4, 'neznatnom nedostatku'. -/
def insignificant : OpenTerm Defect :=
  { term := "neznatnom nedostatku", source := zoo "čl. 620 st. 4", decidedBy := "the court that decides the dispute"
    why := "the law gives no measure for when a defect is insignificant" }

/-- Čl. 618 st. 3 (quoted above). Conditions: due notice; removal needs excessive costs; the contractor refuses it. Allowed: reduction or rescission,
at the customer's choice. -/
def mayChoose : Norm Work Remedy :=
  { source := zoo "čl. 618 st. 3"
    scope := fun s => s.notified = true ∧ excessive.Holds s.defect ∧ s.refused = true
    deontic := .permission fun _ r => r = .reduction ∨ r = .rescission }

/-- Čl. 620 st. 4 (quoted above). Conditions: an insignificant defect; the work is one čl. 620 is about (st. 1), usable and not contrary to the express
terms. Forbidden: rescission. -/
def noRescission : Norm Work Remedy :=
  { source := zoo "čl. 620 st. 4"
    scope := fun s => insignificant.Holds s.defect ∧ s.unusable = false ∧ s.againstTerms = false
    deontic := .duty fun _ r => r ≠ .rescission }

/-- A slight unevenness of a floor: 50 KM less value, 9.000 KM to take the floor up and lay it again. -/
def unevenFloor : Defect := ⟨9000, 50⟩

/-- Witness: the floor is usable and not contrary to the express terms; the customer gave due notice, the contractor refuses because of the cost. If a
court finds the costs excessive and the defect insignificant, čl. 618 st. 3 lets the customer rescind and čl. 620 st. 4 forbids it. -/
theorem conflict (h : Determined [excessive, insignificant] unevenFloor) : GenuineConflict mayChoose noRescission := by
  have he : excessive.Holds unevenFloor := h _ (List.Mem.head _)
  have hi : insignificant.Holds unevenFloor := h _ (List.Mem.tail _ (List.Mem.head _))
  exact ⟨⟨unevenFloor, true, true, false, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, he, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨hi, rfl, rfl⟩,
      .rescission, Or.inr rfl, fun hn => hn rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨unevenFloor, true, true, false, true, false⟩) ⟨rfl, he, rfl⟩ (fun e => Bool.noConfusion e.2.2))
      (not_moreSpecific_of (t := ⟨unevenFloor, true, false, false, false, false⟩) ⟨hi, rfl, rfl⟩ (fun e => Bool.noConfusion e.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- First other reading: čl. 620 st. 4 as an exception of every right to rescind for a defect. -/
def mayChooseLimited : Norm Work Remedy :=
  { mayChoose with exceptions := [{ source := zoo "čl. 620 st. 4", holds := noRescission.scope }] }

theorem no_conflict_if_general_limit : ¬ GenuineConflict mayChooseLimited noRescission := by
  rintro ⟨s, hg⟩
  have hd : mayChooseLimited.Defeated s := ⟨_, List.Mem.head _, hg.1.2.1.1⟩
  exact not_genuine_of_defeated (Or.inl hd) hg

/-- Second other reading: čl. 620 st. 4 only for the rescission of its st. 3, against a contractor who let the time limit pass without a refusal under
čl. 618 st. 3. -/
def noRescissionAfterLimit : Norm Work Remedy :=
  { noRescission with scope := fun s => noRescission.scope s ∧ s.limitPassed = true ∧ s.refused = false }

theorem no_collision_if_only_after_time_limit (s : Work) : ¬ Collide mayChoose noRescissionAfterLimit s := by
  rintro ⟨⟨⟨_, _, hr⟩, _⟩, ⟨⟨_, _, hn⟩, _⟩, _⟩
  exact Bool.noConfusion (hr.symm.trans hn)

end BihLaw.Findings.Bih3362
