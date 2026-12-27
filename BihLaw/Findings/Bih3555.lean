import BihLaw.Defeasible

/-!
# BIH-3555 (rejected): first-instance enforcement decisions of the Court of BiH by a single judge (Zakon o izvršnom postupku pred Sudom BiH čl. 10 st. 1) or by a panel of three (Zakon o Sudu BiH čl. 13 st. 4)

Formalized in MH-2438. The enforcement law is special and later: settled for it.

**Date of čl. 13 st. 4.** It is čl. 23 st. 4 of the numbering before the consolidated text 49/09.
* 29/00 and 16/02, čl. 23 st. 1: 'Krivično i upravno odjeljenje sude u vijećima sastavljenim od po trojice sudija.'
* 3/03, čl. 6 rewrote the article: '4. Odjeljenja sude u vijećima sastavljenim od po troje sudija.' In force 1. 2. 2003 (čl. 13).
* 42/03 (published 27. 12. 2003) is Parliament's adoption of 3/03 with the same words. Its čl. 13: 'stupio je na snagu 1. februara 2003. godine'.
* 61/04 changed only st. 5 of it (čl. 7).

The enforcement law (18/03 of 1. 7. 2003, čl. 257) entered into force on 9. 7. 2003.

Modelling choices.
* 42/03 states its own day, 1. 2. 2003, so it does not make the rule younger than the enforcement law. The reading by its publication: `unsettled_if_dated_by_publication`.
* 'Sude' is read widely, as covering enforcement. Read as trying a case only, there is no collision at all, so the rejection holds either way.
* Čl. 14 st. 2 (single judges for preliminary proceedings and hearings) is an exception of čl. 13 st. 4.
-/

namespace BihLaw.Findings.Bih3555

open BihLaw

def courtLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Sudu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 49/09 (prečišćeni tekst), 74/09 (ispravka), 97/09", article }

def enforcementLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o izvršnom postupku pred Sudom Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 18/03", article }

/-- *Lex posterior* settles two laws of one legal order when the earlier one is not the narrower and no clause orders them. -/
theorem settled_of_later {S C : Type} {a b : Norm S C} (hj : a.source.jurisdiction = .state) (hr : a.source.rank = .law)
    (hpost : PrevailsBy .posterior a b) (hspec : ¬ MoreSpecific b a) (hya : ∀ src, ¬ a.yields src)
    (hob : ∀ src, ¬ b.overrides src) (hout : ∀ src, ¬ b.outranks src) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hpost⟩, fun β h => ?_⟩
  have hj' : b.source.jurisdiction = .state := hpost.1.symm.trans hj
  have hr' : b.source.rank = .law := hpost.2.1.symm.trans hr
  cases β with
  | specialis => exact hspec h.2.2
  | posterior => exact Nat.lt_asymm h.2.2.2.2 hpost.2.2.2.2
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · rw [hr, hr'] at h; exact absurd h (by decide)
    · rw [hr'] at h; cases h
    · exact hout _ h
  | express =>
    rcases h with h | h
    · exact hya _ h
    · exact hob _ h.1

/-- What a division of the Court decides at first instance. -/
inductive Matter where
  /-- 'Izvršni postupak i postupak obezbjeđenja'. -/
  | enforcement
  | otherCase
  /-- Preliminary proceedings or hearing in a criminal case (čl. 14 st. 2). -/
  | criminalPreliminary
  deriving DecidableEq, Repr

inductive Formation where
  | singleJudge
  | panelOfThree
  deriving DecidableEq, Repr

/-- Čl. 10 st. 1: 'Izvršni postupak i postupak obezbjeđenja provodi i odluke donosi sudija pojedinac Upravnog odjeljenja Suda'. -/
def singleJudge : Norm Matter Formation :=
  { source := enforcementLaw "čl. 10 st. 1"
    enacted := 20030709
    scope := fun s => s = .enforcement
    deontic := .duty fun _ f => f = .singleJudge }

/-- Čl. 13 st. 4: 'Odjeljenja sude u vijećima sastavljenim od po trojice sudija.' Exception: čl. 14 st. 2, 'Sudije pojedinci iz svojih odjela mogu
obavljati i dužnosti sudije za prethodni postupak ili sudije za prethodno saslušanje.' -/
def panelOfThree : Norm Matter Formation :=
  { source := courtLaw "čl. 13 st. 4"
    enacted := 20030201
    scope := fun _ => True
    exceptions := [{ source := courtLaw "čl. 14 st. 2", holds := fun s => s = .criminalPreliminary }]
    deontic := .duty fun _ f => f = .panelOfThree }

theorem panel_applies : panelOfThree.applies .enforcement := by
  refine ⟨trivial, fun e he hs => ?_⟩
  simp only [panelOfThree, List.mem_singleton] at he
  subst he
  exact absurd hs (by decide)

/-- On the wide reading of 'sude' the two rules collide over a request for enforcement. -/
theorem collide : Collide singleJudge panelOfThree .enforcement :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, panel_applies, fun _ ⟨h, h'⟩ => absurd (h.symm.trans h') (by decide)⟩

theorem special : MoreSpecific singleJudge panelOfThree := ⟨fun _ _ => trivial, .otherCase, trivial, by simp [singleJudge]⟩

/-- The enforcement law is the special one and the later one. -/
theorem settled : Settled singleJudge panelOfThree :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩
    (fun h => by simpa [singleJudge] using h.1 .otherCase trivial) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict singleJudge panelOfThree :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Control: only with čl. 13 st. 4 dated by the publication of 42/03, against that law's own words, would the rules point opposite ways. -/
theorem unsettled_if_dated_by_publication :
    ¬ Settled singleJudge { panelOfThree with enacted := 20031227 } ∧ ¬ Settled { panelOfThree with enacted := 20031227 } singleJudge :=
  unsettled_specialis_posterior ⟨rfl, rfl, special⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih3555
