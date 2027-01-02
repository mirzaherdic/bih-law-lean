import BihLaw.Defeasible

/-!
# BIH-4159 (rejected): an adult of 20 tried for an offence committed at 17: juvenile imprisonment possible (state Krivični zakon čl. 100 st. 3) vs only an institutional educational measure (čl. 100 st. 2)

Decided in MH-3667: no genuine conflict. Krivični zakon Bosne i Hercegovine čl. 100, 'Izricanje krivičnopravnih sankcija punoljetnim osobama za krivična djela koja su
učinile kao maloljetnici'.

* St. 1: 'Punoljetnoj osobi koja je navršila dvadeset i jednu godinu života ne može se suditi za krivično djelo koje je učinila kao mlađi maloljetnik.'
* St. 2: 'Ako punoljetna osoba u vrijeme suđenja nije navršila dvadeset i jednu godinu života, može joj se suditi samo za krivična djela s propisanom kaznom zatvora težom od pet
  godina. Takvoj osobi sud može izreći samo odgovarajuću zavodsku odgojnu mjeru …'
* St. 3: 'Punoljetnoj osobi može se za krivično djelo koje je učinila kao stariji maloljetnik izreći odgovarajuća zavodska odgojna mjera, a pod uvjetima iz člana 96. … i kazna
  maloljetničkog zatvora.'
* St. 4: 'Izuzetno od odredbe stava 3. ovog člana, punoljetnoj osobi koja je u vrijeme suđenja navršila dvadeset i jednu godinu života, sud može umjesto kazne maloljetničkog
  zatvora izreći kaznu zatvora ili uvjetnu osudu.'

**The reading taken.** St. 2 does not say as what the person acted, and cannot be taken by its words alone: they would also limit the trial of an adult of 19 for an offence
committed at 18, which the heading leaves out and čl. 101 regulates. Three things in the act fill the gap with st. 1's offence as a younger minor:
st. 1 and 2 divide one question (may the person be tried) at the age of 21; a younger minor gets only educational measures (čl. 80 st. 2), as st. 2 says; and st. 4 takes those who
have turned 21 out of st. 3, so st. 3 gives juvenile imprisonment to those under 21 too. With st. 2 on older minors as well, everyone who could get it under st. 3 would have turned
21 (`st4_age_idle_if_wide`), and the age in st. 4 would single out nobody. So st. 2 and st. 3 have no case in common (`not_genuine`). An inference: no word of st. 2 says 'mlađi'.

**The reading not taken.** St. 2 on every offence committed as a minor: then the conditions cross and the conflict is genuine (`conflict_if_any_minor`).
-/

namespace BihLaw.Findings.Bih4159

/-- The trial of a person for an offence. -/
structure Trial where
  /-- completed years at the time of the offence -/
  ageAtOffence : Nat
  /-- completed years at the time of the trial -/
  ageAtTrial : Nat
  /-- imprisonment of more than five years is prescribed for the offence -/
  overFiveYears : Bool
  /-- the conditions of juvenile imprisonment to which st. 3 refers are met -/
  juvenilePrisonConditions : Bool
  deriving Repr

inductive Outcome where
  | notTried
  | noSanction
  | institutionalMeasure
  | juvenilePrison
  | prisonOrSuspended
  deriving Repr, DecidableEq

/-- Čl. 80 st. 2: fourteen, not yet sixteen, at the time of the offence. -/
def YoungerMinor (age : Nat) : Prop := 14 ≤ age ∧ age < 16

/-- Čl. 80 st. 3: sixteen, not yet eighteen, at the time of the offence. -/
def OlderMinor (age : Nat) : Prop := 16 ≤ age ∧ age < 18

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- St. 2 (quoted above) for offences committed at an age in `who`: an adult under 21 at the trial is tried only for an offence with more than five years, and is given no sanction
but an institutional educational measure. -/
def st2 (who : Nat → Prop) : Norm Trial Outcome :=
  { source := src "čl. 100 st. 2"
    scope := fun t => who t.ageAtOffence ∧ 18 ≤ t.ageAtTrial ∧ t.ageAtTrial < 21
    deontic := .duty fun t o =>
      o = .notTried ∨ (t.overFiveYears = true ∧ (o = .noSanction ∨ o = .institutionalMeasure)) }

/-- St. 3 (quoted above): an adult, whatever the age at the trial, for an offence as an older minor. St. 4 adds another sentence from 21 on and takes nothing from the persons under 21. -/
def st3 : Norm Trial Outcome :=
  { source := src "čl. 100 st. 3"
    scope := fun t => OlderMinor t.ageAtOffence ∧ 18 ≤ t.ageAtTrial
    deontic := .permission fun t o =>
      o = .institutionalMeasure ∨ (t.juvenilePrisonConditions = true ∧ o = .juvenilePrison) }

/-- On the reading taken no trial falls under both paragraphs. -/
theorem not_genuine : ¬ GenuineConflict st3 (st2 YoungerMinor) :=
  fun ⟨_, ⟨h3, h2, _⟩, _⟩ => Nat.not_le_of_lt h2.1.1.2 h3.1.1.1

/-- St. 2 keeps its field: an adult of 18 tried for an offence committed at 15. -/
theorem st2_has_cases : ∃ t, (st2 YoungerMinor).applies t :=
  ⟨{ ageAtOffence := 15, ageAtTrial := 18, overFiveYears := true, juvenilePrisonConditions := false },
    Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, by decide, by decide⟩⟩

/-! ## Controls -/

/-- Every offence of a minor, younger or older. -/
def AnyMinor (age : Nat) : Prop := 14 ≤ age ∧ age < 18

/-- If st. 2 covered older minors too, whoever may be given juvenile imprisonment with both paragraphs kept would have turned 21: the age in st. 4 would single out nobody. -/
theorem st4_age_idle_if_wide (t : Trial) (h3 : st3.applies t)
    (hok : (st2 AnyMinor).applies t → ∃ f, (st2 AnyMinor).deontic = .duty f ∧ f t .juvenilePrison) :
    21 ≤ t.ageAtTrial := by
  refine Nat.le_of_not_lt fun hlt => ?_
  obtain ⟨⟨h16, h18⟩, hadult⟩ := h3.1
  obtain ⟨f, hf, hc⟩ := hok (Norm.applies_of_no_exceptions rfl ⟨⟨Nat.le_trans (by decide) h16, h18⟩, hadult, hlt⟩)
  cases hf
  rcases hc with h | ⟨_, h | h⟩ <;> cases h

/-- A person of 20 is tried for an offence committed at 17, with more than five years prescribed and the conditions of juvenile imprisonment met. -/
def witness : Trial :=
  { ageAtOffence := 17, ageAtTrial := 20, overFiveYears := true, juvenilePrisonConditions := true }

/-- The reading not taken: the conditions cross (an offence at 15; a trial at 22), and no clause decides. -/
theorem conflict_if_any_minor : GenuineConflict st3 (st2 AnyMinor) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, by decide, by decide⟩,
      .juvenilePrison, Or.inr ⟨rfl, rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with ageAtTrial := 22 }) ⟨⟨by decide, by decide⟩, by decide⟩
        (fun h => absurd h.2.2 (by decide)))
      (not_moreSpecific_of (t := { witness with ageAtOffence := 15 }) ⟨⟨by decide, by decide⟩, by decide, by decide⟩
        (fun h => absurd h.1.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro h
  rcases h with h | ⟨_, h | h⟩ <;> cases h

end BihLaw.Findings.Bih4159
