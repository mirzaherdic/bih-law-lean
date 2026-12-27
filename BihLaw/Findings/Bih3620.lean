import BihLaw.Defeasible

/-!
# BIH-3620 (rejected): pledging the pledge on without the pledgor's leave (RS Zakon o obligacionim odnosima čl. 976 st. 1 vs Zakon o stvarnim pravima čl. 153 st. 1)

Formalized in MH-2443 from the corpus text of the Zakon o obligacionim odnosima (ekavian, from a Serbian Government body, not a gazette page) and of
the Zakon o stvarnim pravima (Službeni glasnik Republike Srpske 124/08 with its later changes; none touched čl. 153 or 344).

Modelling choices.
* **Which rule is narrower is disputed, and the result does not depend on it.** Čl. 153 st. 1 covers whoever holds a pledged movable, also a carrier or a
  commission agent with a pledge given by law (Zakon o obligacionim odnosima čl. 679, 786). Čl. 976 covers the contract of pledge (čl. 966), but
  through čl. 996 also a pledged claim or other right. `reachesRights` says whether these are compared too.
  - Compared whole (`true`), the conditions cross and the later law prevails: the creditor may pledge on (`settled_if_compared_whole`).
  - Compared for movables alone (`false`), čl. 976 is the narrower and earlier rule (`special_for_movables`). Then it is the special law for which čl. 344
    st. 1 makes room: 'примјењују се одредбе овог закона, ако посебним законом није друкчије одређено'. Čl. 153 gives way and the ban stays.
  `not_genuine` covers both.
* **Čl. 344 st. 1 as an exception.** It is about the acquiring and the legal effect of real rights, so about the sub-pledge right of čl. 153. That it reaches
  a rule of the Zakon o obligacionim odnosima exactly when that rule is the special one is an inference: the Zakon o stvarnim pravima does not say
  which laws are 'посебни', and elsewhere it speaks of 'правила облигационог права' (čl. 38, 59 to 61).
* **The reading not taken**: čl. 976 is special for the priority rule and yet no 'посебни закон' for čl. 344 st. 1. Only then is the conflict genuine
  (`genuine_if_clause_does_not_reach`).
* **'У границама свог права'** limits the act, so it is in the conduct. As a condition of the rule it would only add a case čl. 153 leaves out.
-/

namespace BihLaw.Findings.Bih3620

open BihLaw

/-- What is pledged. -/
inductive Object where
  /-- 'pokretnu stvar' (čl. 966), 'заложену покретну ствар' (čl. 153 st. 1). -/
  | movable
  /-- A claim or another right (Zakon o obligacionim odnosima čl. 989 to 996). -/
  | right
  deriving DecidableEq, Repr

/-- A creditor who holds what was pledged to it. -/
structure Case where
  object : Object
  /-- The pledge rests on a contract of pledge (čl. 966), not on a law alone (čl. 679, 786). -/
  byContract : Bool
  /-- 'osim ako mu to dozvoli zalogodavac'. -/
  leave : Bool
  deriving Repr

/-- What the creditor does with it. -/
inductive Act where
  /-- Pledges it to a third person within the limits of its own right, in the manner laid down for a voluntary pledge. -/
  | subPledge
  /-- Pledges it to a third person beyond those limits or in another manner. -/
  | subPledgeBeyond
  | keep
  deriving DecidableEq, Repr

/-- Čl. 976 st. 1: '…, osim ako mu to dozvoli zalogodavac.' -/
def withLeave : Exception Case :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o obligacionim odnosima"
                gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni glasnik Republike Srpske 17/93, 3/96, 39/03, 74/04"
                article := "čl. 976 st. 1" }
    holds := fun s => s.leave = true }

/-- Čl. 976 st. 1: 'Zalogoprimac nema pravo da upotrebljava založenu stvar, ili da je preda drugome na upotrebu, ili u zalogu podzaloga, …' The
'zalogoprimac' is the creditor of the contract of pledge (čl. 966). Čl. 996: 'Odredbe o davanju u zalogu stvari primenjuju se i na zaloge potraživanja i
drugih prava, ukoliko za njih nije propisano što drugo' (`reachesRights`). Use of the thing is left out: it is not the claim, and both laws ask
for leave there (Zakon o stvarnim pravima čl. 159 st. 2). In force 1. 10. 1978 (čl. 1109). -/
def noSubPledge (reachesRights : Bool) : Norm Case Act :=
  { source := withLeave.source
    enacted := 19781001
    scope := fun s => s.byContract = true ∧ (s.object = .movable ∨ reachesRights = true)
    exceptions := [withLeave]
    deontic := .duty fun _ a => a = .keep }

/-- Čl. 153 st. 1: 'Заложни повјерилац може заложену покретну ствар коју држи даље заложити у границама свог права, на правном основу и на начин одређен за
оснивање добровољног заложног права (подзаложно право).' No leave is asked; st. 4 makes the creditor liable for accidental loss if the pledgor
objects. Without the clause of čl. 344 st. 1. In force 4. 1. 2009 (čl. 357: the eighth day after 27. 12. 2008). -/
def maySubPledgeBare : Norm Case Act :=
  { source := { jurisdiction := .rs, rank := .law, act := "Закон о стварним правима"
                gazette := "Službeni glasnik Republike Srpske 124/08, 3/09, 58/09, 95/11, 60/15, 18/16, 107/19, 1/21, 119/21, 21/26"
                article := "čl. 153 st. 1" }
    enacted := 20090104
    scope := fun s => s.object = .movable
    deontic := .permission fun _ a => a = .subPledge }

/-- Čl. 344 st. 1: 'На стицање, промјену, правно дејство и престанак стварних права ступањем на снагу овог закона примјењују се одредбе овог закона, ако
посебним законом није друкчије одређено.' It reaches čl. 976 if that is the special rule. -/
def specialLaw (r : Bool) : Exception Case :=
  { source := { maySubPledgeBare.source with article := "čl. 344 st. 1" }
    holds := fun s => MoreSpecific (noSubPledge r) maySubPledgeBare ∧ (noSubPledge r).scope s }

/-- Čl. 153 st. 1 with that clause. -/
def maySubPledge (r : Bool) : Norm Case Act :=
  { maySubPledgeBare with exceptions := [specialLaw r] }

/-- A machine pledged by contract; the pledgor has said nothing about a sub-pledge. -/
def machine : Case := { object := .movable, byContract := true, leave := false }

theorem noSubPledge_machine (r : Bool) : (noSubPledge r).applies machine := by
  refine ⟨⟨rfl, Or.inl rfl⟩, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-- Read side by side, without čl. 344 st. 1, the two rules collide on the machine. -/
theorem collide (r : Bool) : Collide maySubPledgeBare (noSubPledge r) machine :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, noSubPledge_machine r, .subPledge, rfl, fun h => Act.noConfusion h⟩

/-- Compared whole, čl. 976 is not narrower: it also covers a pledged claim. -/
theorem not_special_compared_whole : ¬ MoreSpecific (noSubPledge true) maySubPledgeBare :=
  not_moreSpecific_of (t := { machine with object := .right }) ⟨rfl, Or.inr rfl⟩ (fun h => Object.noConfusion h)

/-- Compared for movables alone it is: čl. 153 also covers a pledge given by law. -/
theorem special_for_movables : MoreSpecific (noSubPledge false) maySubPledgeBare :=
  ⟨fun _ h => h.2.resolve_right (fun h => Bool.noConfusion h), { machine with byContract := false }, rfl, fun h => Bool.noConfusion h.1⟩

/-- Unless čl. 976 is the narrower rule, the later law prevails. -/
theorem settled_unless_special (r : Bool) (hn : ¬ MoreSpecific (noSubPledge r) maySubPledgeBare) :
    Settled (maySubPledge r) (noSubPledge r) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [maySubPledge, maySubPledgeBare, noSubPledge, withLeave], by simp [noSubPledge],
    by simp [maySubPledge, maySubPledgeBare, noSubPledge]⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact hn h.2.2
  | posterior => exact absurd h.2.2.2.2 (by simp [maySubPledge, maySubPledgeBare, noSubPledge])
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [maySubPledge, maySubPledgeBare, noSubPledge, withLeave, Rank.Above])
    · exact absurd h (by simp [noSubPledge, withLeave])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- *Lex posterior*, compared whole: the creditor may pledge on without leave. -/
theorem settled_if_compared_whole : Settled (maySubPledge true) (noSubPledge true) :=
  settled_unless_special true not_special_compared_whole

/-- If čl. 976 is the special rule, čl. 344 st. 1 makes room for it and the ban stays. -/
theorem no_collision_if_special (r : Bool) (hs : MoreSpecific (noSubPledge r) maySubPledgeBare) (s : Case) :
    ¬ Collide (maySubPledge r) (noSubPledge r) s :=
  fun h => h.1.2 (specialLaw r) (List.Mem.head _) ⟨hs, h.2.1.1⟩

/-- The rejection, whichever comparison is right. -/
theorem not_genuine (r : Bool) : ¬ GenuineConflict (maySubPledge r) (noSubPledge r) := by
  intro ⟨s, h⟩
  cases r with
  | true => exact not_genuine_of_settled (Or.inl settled_if_compared_whole) h
  | false => exact no_collision_if_special false special_for_movables s h.1

/-! ## The reading not taken -/

/-- Control: čl. 976 is the special and earlier rule, and čl. 344 st. 1 makes no room for it. -/
theorem genuine_if_clause_does_not_reach : GenuineConflict (noSubPledge false) maySubPledgeBare :=
  ⟨machine,
    ⟨noSubPledge_machine false, Norm.applies_of_no_exceptions rfl rfl, .subPledge, rfl, fun h => Act.noConfusion h⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, special_for_movables⟩
      ⟨rfl, rfl, by simp [maySubPledgeBare, noSubPledge, withLeave], by simp [noSubPledge], by simp [maySubPledgeBare, noSubPledge]⟩⟩

end BihLaw.Findings.Bih3620
