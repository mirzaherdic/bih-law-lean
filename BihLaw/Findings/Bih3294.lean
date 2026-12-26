import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3294: union dues of a worker who consented: the employer may withhold them (ŽZH čl. 18 st. 2) vs must (FBiH čl. 18 st. 2)

Formalized in MH-2301. Acts: Zapadnohercegovački kanton, Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; "ŽZH"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"). Both are the corpus's consolidations, not official ones.

* ŽZH čl. 18 st. 2: 'Poslodavac može, uz pisanu suglasnost radnika, obračunati i iz plaće radnika obustavljati sindikalnu članarinu, te ju
  uplaćivati na račun sindikata, sukladno uputama sindikata.'
* FBiH čl. 18 st. 2: 'Poslodavac je dužan, uz pisanu saglasnost radnika, obračunati i iz plaće radnika, obustavljati sindikalnu članarinu, te je
  uplaćivati na račun sindikata, u skladu sa uputama sindikata.'

**Does 'može' give a choice?** The finding rests on this. Taken here: yes, the employer may withhold or decline. The grounds are in the article
itself: st. 1 says of the same employer 'je dužan osigurati odgovarajuće uvjete', st. 2 says 'može'; and st. 2 is otherwise the federal sentence
word for word (Kanton 10 kept 'je dužan', čl. 18 st. 2 of its law). A 'može' set against 'obavezno' beside it was read so in BIH-0072. Not taken:
'može' only authorises a deduction from the salary, with the worker's consent as its condition, and says nothing of a refusal; the employer who
withholds then honours both laws (`no_collision_if_power`). In favour of that: a deduction for a third party needs a basis, and čl. 82
shows how the law guards the salary. Nothing in the text excludes it, so the doubt stays in the finding.

**Priority (čl. 1 of both laws).** Each law applies 'ako drugim zakonom ili međunarodnim ugovorom' does not provide otherwise. As decided in
MH-1001 (`BihLaw/Findings/Bih1320.lean`), the clause covers special laws (an exception to both norms here); neither general labour law is a
'drugi zakon' for the other, so neither norm `yields`. Two legal orders: *posterior* and *specialis* do not order the norms.
-/

namespace BihLaw.Findings.Bih3294

/-- The employer and a worker who is a member of a union. -/
structure Case where
  /-- 'uz pisanu suglasnost radnika' -/
  writtenConsent : Bool
  /-- The union gave its instructions for the payment ('sukladno uputama sindikata'). -/
  instructions : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- ŽZH čl. 18 st. 2 (quoted above). Conduct: whether the employer withholds the dues and pays them to the union.

Conditions encoded: written consent, the union's instructions. Exception: čl. 1. Allowed: withholding and declining. -/
def cantonalChoice : Norm Case Bool :=
  { source := zzhSrc "čl. 18 st. 2"
    enacted := 20170811
    scope := fun s => s.writtenConsent = true ∧ s.instructions = true
    exceptions := [specialLaw (zzhSrc "čl. 1")]
    deontic := .permission fun _ withholds => withholds = true ∨ withholds = false }

/-- FBiH čl. 18 st. 2 (quoted above).

Conditions encoded: written consent, the union's instructions. Exception: čl. 1. Compliant: the employer withholds and pays. -/
def federalDuty : Norm Case Bool :=
  { source := fbihSrc "čl. 18 st. 2"
    scope := fun s => s.writtenConsent = true ∧ s.instructions = true
    exceptions := [specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun _ withholds => withholds = true }

def witness : Case := { writtenConsent := true, instructions := true, specialLaw := false }

theorem collision : Collide cantonalChoice federalDuty witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, false, Or.inr rfl, fun h => Bool.noConfusion h⟩
  · simp [cantonalChoice, specialLaw, witness]
  · simp [federalDuty, specialLaw, witness]

/-- A worker in Ljubuški gave the employer written consent to withhold the union dues, the union named its account, and the employer declines.
The cantonal law leaves that to the employer; the federal law obliges the employer to withhold and pay. -/
theorem conflict : GenuineConflict cantonalChoice federalDuty :=
  ⟨witness, collision, unsettled_of_order_ne (by simp [cantonalChoice, federalDuty, zzhSrc, fbihSrc]) (fun h => h) (fun h => h)⟩

/-- The reading not taken: 'može' only authorises the withholding. -/
def cantonalPower : Norm Case Bool := { cantonalChoice with deontic := .permission fun _ withholds => withholds = true }

/-- On the reading not taken nothing collides: what the cantonal law allows is what the federal law orders. -/
theorem no_collision_if_power (s : Case) : ¬ Collide cantonalPower federalDuty s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih3294
