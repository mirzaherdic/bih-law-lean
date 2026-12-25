import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2050: who sets the compensation of SBK police officers for weekend work: the minister (SBK Zakon o policijskim službenicima čl. 99 st. 5, 2) vs the cantonal government (FBiH Zakon o plaćama i naknadama policijskih službenika čl. 34, 16 st. 1)

Formalized in MH-1484, beside BIH-2049 (Unsko-sanski kanton). The conflict rests on an open term: whether the canton's later pay law ended
čl. 99 st. 5 for weekend work.

Zakon o policijskim službenicima Kantona Središnja Bosna (12/06, 1/08, 12/09, 9/18, 7/24; "ZPS"):
* čl. 99 st. 2: 'Posebnim uvjetima smatraju se: rad po izvanrednom rasporedu, rad u dvokratnoj smjeni, rad u smjenama, rad subotom,
  nedjeljom, blagdanima i u ostale slobodne dane te rad noću i rad na pojedinim lokacijama.'
* čl. 99 st. 5: 'Za poslove iz stavaka (2) i (3) ovoga članka policijski službenici imaju pravo na naknadu, u novcu ili slobodnim satima. Na
  prijedlog policijskoga komesara, ministar će, podzakonskim aktom, utvrditi način isplate i iznos ovih naknada.' (Also čl. 133 tač. n.)

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (11/11, 5/14, 6/19, 8/26; "pay law"):
* čl. 35 tač. a): 'prestaju važiti: a) odredbe Zakona o policijskim službenicima Srednjobosanskog kantona koje se odnose na plaće, dodatke na
  plaću, naknade i ostala materijalna primanja ako su drugačije uređena ovim zakonom'.
* čl. 17 st. 3–5: night work and state holidays, 15 to 20 %. Nothing on weekends.
* čl. 13: 'Policijski službenik ima pravo na naknade utvrđene u odredbama članova od 14. do 28. ovoga zakona.'
* čl. 31: 'Vlada Kantona je dužna donijeti uredbu o načinu ostvarivanja prava na naknade i dodatke na plaću te o njihovu iznosu …'

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (45/10; "FBiH"): čl. 16 st. 1 ('rada u neradne dane') and
čl. 34: 'Dodaci na plaću i naknade utvrđene ovim zakonom odnose se i na policijske službenike u kantonalnim ministarstvima, čiju visinu i
način ostvarivanja utvrđuje vlada kantona.'

**The open term.** Night work and state holidays are regulated in the pay law, so čl. 99 st. 5 has ended for them. For weekends the text
points both ways. Not ended: čl. 31 speaks of the 'prava na naknade', and čl. 13 says which these are, those of čl. 14 to 28, none for
weekends; 'drugačije uređena' asks for another rule on the matter, not silence. Ended: the words of čl. 31 have no such limit, and it carries
out FBiH čl. 34, which covers weekend work. The first is the more natural reading, but the clause names no article, so the determination is
a hypothesis here. If čl. 99 st. 5 has ended there is no conflict (`no_collision_if_ended`).

Modelling choices.
* The clause of čl. 35 is an `Exception` of the minister's norm.
* 'vlada kantona' and 'visinu … utvrđuje' as in BIH-2049; the other reading is `no_collision_if_framework`.
* ZPS `enacted` is left out: the issue 12/06 is not in `corpus/`, so the day of entry into force was not read. The date decides nothing between
  two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2050

open BihLaw

/-- The work compensated. -/
inductive Work where
  | night
  /-- Saturday, Sunday or another free day that is not a holiday -/
  | nonWorkingDay
  | stateHoliday
  /-- 'blagdan' that is not a state holiday -/
  | otherHoliday
  | overtime
  /-- extraordinary schedule, split shift, shifts, certain places (ZPS čl. 99 st. 2) -/
  | otherSpecial
  deriving Repr, DecidableEq

/-- Who lays down the amount and manner of payment of the compensation of SBK police officers. -/
inductive Setting where
  | byMinister
  | byGovernment
  /-- the government sets a framework or consents, the minister the amount -/
  | ministerWithinGovernmentFramework
  deriving Repr, DecidableEq

def payLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

/-- Pay law čl. 35 tač. a. Held to be met when the pay law regulates differently who sets the compensation for work it does not name. -/
def regulatedOtherwise : OpenTerm Work :=
  { term := "ako su drugačije uređena ovim zakonom"
    source := payLaw "čl. 35 st. 1 tač. a"
    decidedBy := "the court deciding a dispute on the compensation, or the Constitutional Court of FBiH"
    why := "the clause names no article, and čl. 31 (the Government's decree on the amount of allowances) does not say whether it goes beyond the allowances of čl. 14 to 28" }

/-- ZPS čl. 99 st. 5 with st. 2 (quoted above). Conditions encoded: work in special conditions; overtime is not among them (čl. 90).
Exception: pay law čl. 35 tač. a, certain for night work and state holidays (čl. 17 st. 3–5), an open term for the rest. -/
def ministerSets : Norm Work Setting :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law,
                act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
                gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article := "čl. 99 st. 5" }
    scope := fun w => w ≠ .overtime
    exceptions := [{ source := payLaw "čl. 35 st. 1 tač. a"
                     holds := fun w => w = .night ∨ w = .stateHoliday ∨ regulatedOtherwise.Holds w }]
    deontic := .duty fun _ x => x = .byMinister ∨ x = .ministerWithinGovernmentFramework }

/-- FBiH čl. 34 with čl. 16 st. 1 (quoted above). Conditions encoded: a compensation the federal law establishes: overtime, non-working
days, night, state holidays; for officers of a cantonal ministry (the situation type). -/
def governmentSets : Norm Work Setting :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 45/10", article := "čl. 34" }
    enacted := 20100730
    scope := fun w => w = .overtime ∨ w = .nonWorkingDay ∨ w = .night ∨ w = .stateHoliday
    deontic := .duty fun _ x => x = .byGovernment }

theorem unsettled : ¬ Settled ministerSets governmentSets ∧ ¬ Settled governmentSets ministerSets :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Witness: the compensation for work on a Saturday or Sunday. Set by the minister's bylaw it breaks FBiH čl. 34, set by the government it
breaks ZPS čl. 99 st. 5. A conflict **if** the pay law did not regulate the matter differently, so that čl. 99 st. 5 still applies. -/
theorem conflict (h : ¬ regulatedOtherwise.Holds .nonWorkingDay) : GenuineConflict ministerSets governmentSets := by
  refine ⟨.nonWorkingDay, ⟨⟨by show Work.nonWorkingDay ≠ .overtime; decide, ?_⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)), ?_⟩, unsettled⟩
  · intro e he
    have he' := List.mem_singleton.1 he
    subst he'
    intro hx
    rcases hx with hx | hx | hx
    · cases hx
    · cases hx
    · exact h hx
  · intro x ⟨hm, hg⟩
    have hg' : x = .byGovernment := hg
    subst hg'
    rcases hm with h | h <;> cases h

/-- Control: if čl. 35 tač. a ended čl. 99 st. 5 for the work in question, nothing collides. -/
theorem no_collision_if_ended (w : Work) (h : regulatedOtherwise.Holds w) : ¬ Collide ministerSets governmentSets w :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, Or.inr (Or.inr h)⟩

/-- Control: weekend work is all that is left; night work and state holidays are regulated in the pay law, other work is not in the federal
law, and overtime is not in čl. 99. -/
theorem only_non_working_days (w : Work) (h : Collide ministerSets governmentSets w) : w = .nonWorkingDay := by
  obtain ⟨hm, hg, _⟩ := h
  have h1 : w ≠ .overtime := hm.1
  have hx := hm.2 _ (List.mem_singleton.2 rfl)
  have h2 : w = .overtime ∨ w = .nonWorkingDay ∨ w = .night ∨ w = .stateHoliday := hg.1
  rcases h2 with h | h | h | h
  · exact absurd h h1
  · exact h
  · exact absurd (Or.inl h) hx
  · exact absurd (Or.inr (Or.inl h)) hx

/-- FBiH čl. 34 read as letting the government set a framework or consent, and the minister the amount. -/
def governmentSetsFramework : Norm Work Setting :=
  { governmentSets with deontic := .duty fun _ x => x = .byGovernment ∨ x = .ministerWithinGovernmentFramework }

/-- Control: on that reading both are honoured. -/
theorem no_collision_if_framework (w : Work) : ¬ Collide ministerSets governmentSetsFramework w := by
  intro ⟨_, _, h⟩
  exact h .ministerWithinGovernmentFramework ⟨Or.inr rfl, Or.inr rfl⟩

end BihLaw.Findings.Bih2050
