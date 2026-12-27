import BihLaw.Defeasible

/-!
# BIH-3294, second formalization (MH-2423)

Written from the claim and the articles, before the first module was opened.

Čl. 18 st. 2: 'Poslodavac može, uz pisanu suglasnost radnika, obračunati i iz plaće radnika obustavljati sindikalnu članarinu, te ju
uplaćivati na račun sindikata, sukladno uputama sindikata' (canton); 'Poslodavac je dužan, uz pisanu saglasnost radnika, …'
(Federation). 'Može' is read as leaving the choice to the employer: st. 1 of the same article says 'dužan je', and the canton
changed that word of the federal sentence and nothing else. So the employer may also not withhold. If 'može' only lifted a ban and
said nothing on a duty, nothing would collide (`no_collision_if_only_authorised`): withholding meets both laws.

**Čl. 1 of both laws** ('ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno') is read as reaching special laws and
treaties, not the other general labour law: the federal law writes 'propisom kantona' where it gives way to a canton (čl. 33, 40, 53,
63, 81) and orders the cantons to align their regulations with it (čl. 181); the cantonal law names the federal labour law where it
means it (čl. 160). It is an exception to both norms. If each law yielded to the other the conflict would stand
(`conflict_if_both_yield`).
-/

namespace BihLaw.Findings.Bih3294CrossCheck

/-- A pay day of a worker in the canton. -/
structure Case where
  /-- 'uz pisanu suglasnost radnika' -/
  writtenConsent : Bool
  /-- The worker is a member who owes dues, and the union gave instructions for the payment. -/
  duesOwed : Bool
  /-- A collective agreement, the work rules or the contract oblige the employer to withhold (ŽZH čl. 18 st. 1, 19 st. 2). -/
  agreedDuty : Bool
  specialLaw : Bool

inductive Act where
  /-- Withhold the dues and pay them to the union's account. -/
  | withhold
  | payFullSalary
  deriving DecidableEq

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: 'ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno'. A special law or a treaty regulates
the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- ŽZH čl. 18 st. 2: with the worker's written consent the employer may withhold the dues, or not. An agreement that obliges the
employer takes the choice away. -/
def cantonal : Norm Case Act :=
  { source := zzhSrc "čl. 18 st. 2"
    scope := fun s => s.writtenConsent = true ∧ s.duesOwed = true
    exceptions := [specialLaw (zzhSrc "čl. 1"), { source := zzhSrc "čl. 19 st. 2", holds := fun s => s.agreedDuty = true }]
    deontic := .permission fun _ _ => True }

/-- FBiH čl. 18 st. 2: with the worker's written consent the employer must withhold the dues and pay them to the union. -/
def federal : Norm Case Act :=
  { source := fbihSrc "čl. 18 st. 2"
    scope := fun s => s.writtenConsent = true ∧ s.duesOwed = true
    exceptions := [specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun _ c => c = .withhold }

def witness : Case := { writtenConsent := true, duesOwed := true, agreedDuty := false, specialLaw := false }

theorem collision : Collide cantonal federal witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, .payFullSalary, trivial, fun h => Act.noConfusion h⟩
  · simp [cantonal, specialLaw, witness]
  · simp [federal, specialLaw, witness]

/-- A worker in Grude has asked in writing that the dues be withheld; no agreement binds the employer to do so. The employer pays the
full salary and leaves the dues to the worker. The cantonal law allows that, the federal law forbids it. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collision, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: 'može' only makes withholding lawful. -/
theorem no_collision_if_only_authorised (s : Case) :
    ¬ Collide { cantonal with deontic := .permission fun _ c => c = .withhold } federal s := by
  intro ⟨_, _, c, h, hn⟩
  exact hn h

/-- Control: if 'drugi zakon' in čl. 1 reached the other labour law in both laws, neither would be settled over the other. -/
theorem conflict_if_both_yield :
    GenuineConflict { cantonal with yields := fun _ => True } { federal with yields := fun _ => True } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inl trivial), fun h => h.2 .express (Or.inl trivial)⟩

end BihLaw.Findings.Bih3294CrossCheck
