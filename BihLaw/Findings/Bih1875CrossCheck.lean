import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1875, cross-check (MH-1710)

Second formalization, written without reading `BihLaw.Findings.Bih1875` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1710 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-ustanovama/` and `corpus/fbih/ustav-federacije-bosne-i-hercegovine/`.

**The texts.**

* Canton, čl. 22: "Naziv ustanove mora biti na službenom jeziku i latiničnom pismu." (st. 1) "Naziv ustanove može sadržavati pojedine
  strane riječi, ako su uobičajene u službenom jeziku ili ako se radi o riječima na mrtvom jeziku." (st. 2)
* Canton, čl. 6, 7: a public institution, founded by the canton or a municipality for an activity carried on as a public service.
  Čl. 23: the institution must use its name as entered in the court register.
* Constitution of the Federation, čl. I.6 st. 1: "Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik, hrvatski jezik i
  srpski jezik. Službena pisma su latinica i ćirilica."

**Readings.**

* 'Mora biti … latiničnom pismu' leaves no other script for the name; čl. 22 st. 2 is about foreign words and frees no name from the
  Latin script.
* Čl. I.6 is not worded as a permission. It makes both scripts official in the whole Federation, without ranking them, and that is read as
  allowing either in official use. The reading rests on the word 'službena'. It is applied only to public institutions, whose name is an
  official one, entered in the court register and shown on the building; whether it reaches the name of a private institution is left out.
* The Constitution names no exception and does not leave the scripts to the cantons.

**Priority.** Different legal orders and ranks, neither text yields: nothing settles the pair. A cantonal law has to agree with the
Constitution of the Federation, whose Constitutional Court may review it (čl. IV.C.10 st. 2).
-/

namespace BihLaw.Findings.Bih1875CrossCheck

open BihLaw

/-- An institution founded in the canton under the law on institutions, choosing its name. -/
structure Situation where
  /-- a public institution (čl. 6, 7) -/
  publicInstitution : Bool
  deriving DecidableEq, Repr

inductive Language where
  | bosanski
  | hrvatski
  | srpski
  /-- any language that is not official -/
  | drugi
  deriving DecidableEq, Repr

inductive Script where
  | latinica
  | cirilica
  | druga
  deriving DecidableEq, Repr

/-- The name as it is entered in the register: its language and its script. -/
structure Name where
  language : Language
  script : Script
  deriving DecidableEq, Repr

def Language.official (l : Language) : Prop := l ≠ .drugi

/-- Čl. 22 st. 1. Condition: an institution under this law, public or not. Duty: an official language and the Latin script. -/
def latinName : Norm Situation Name where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o ustanovama"
      gazette := "Narodne novine Županije Zapadnohercegovačke 7/98, 21/12, 2/21", article := "čl. 22 st. 1" }
  enacted := 19980624
  scope _ := True
  deontic := .duty fun _ n => n.language.official ∧ n.script = .latinica

/-- Čl. I.6 st. 1, read as above. Condition: official use, here the name of a public institution. Allowed: an official language in either
official script. -/
def officialScripts : Norm Situation Name where
  source :=
    { jurisdiction := .fbih, rank := .constitution
      act := "Ustav Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
      article := "čl. I.6 st. 1" }
  scope s := s.publicInstitution = true
  deontic := .permission fun _ n => n.language.official ∧ (n.script = .latinica ∨ n.script = .cirilica)

theorem unsettled : ¬ Settled latinName officialScripts ∧ ¬ Settled officialScripts latinName :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- In any official language, a public institution's Cyrillic name is allowed by the Constitution and forbidden by the canton. -/
theorem conflict_in (l : Language) (h : l.official) :
    GenuineConflictAt latinName officialScripts { publicInstitution := true } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ⟨l, .cirilica⟩,
    ⟨h, Or.inr rfl⟩, fun hn => Script.noConfusion hn.2⟩, unsettled⟩

/-- A public institution of the canton takes a name in Serbian and in Cyrillic, an official language and an official script (čl. I.6 st. 1).
It is an institution under the cantonal law, so čl. 22 st. 1 requires its name in the Latin script. -/
theorem conflict : GenuineConflict latinName officialScripts :=
  ⟨_, conflict_in .srpski (by intro h; cases h)⟩

end BihLaw.Findings.Bih1875CrossCheck
