import BihLaw.Findings.Bih3299

/-!
# BIH-4419: a person charged with an offence punishable by up to five years may not provide counselling or home care independently in Kanton 10 once an investigation or criminal proceedings run (Zakon o socijalnoj skrbi čl. 143 st. 2) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-3758. Cantonal act: Zakon o socijalnoj skrbi (Narodne novine Hercegbosanske županije 5/98, 6/23). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP").

* čl. 143 st. 2: 'Poslove iz članka 142. ovoga Zakona ne može obavljati osoba protiv koje se vodi istražni ili kazneni postupak ili je pravomoćno osuđena za kazneno djelo protiv života i tijela,
  protiv slobode i prava čovjeka i građanina, protiv dostojanstva osobe i morala, protiv braka, obitelji i mladeži, protiv imovine te kazneno djelo protiv Županije.'
* čl. 144 st. 1: the ministry gives the approval once it has established that the conditions are met.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a permit is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`.

**The stage.** The bar needs no more than an investigation. Čl. 19 speaks of 'pokretanje krivičnog postupka', and whether an investigation is already that may be argued. So the main witness has a
confirmed indictment (`conflict`), where proceedings run on any reading; the investigation is a second case (`conflict_during_investigation`), for which ZKP čl. 2 st. 2 points the same way: 'Prije
donošenja pravomoćne presude osumnjičeni, odnosno optuženi može biti ograničen u … drugim pravima, samo pod uvjetima koje propisuje ovaj zakon.'

**Does čl. 19 supply the first day of the bar?** That doubt of BIH-3311 and 3424 is weaker here: a bar that names the investigation begins, by its own words, before the indictment.

**The list of offences** may limit the convicted only, or the proceedings too. The witnesses are charged with an offence against life and body, so the conflict holds on both readings (`conflict_if_listed`).

**Who holds an approval.** 'ne može obavljati' also reaches them, but čl. 151 does not name proceedings among what ends an approval, so only the applicant is claimed. If čl. 19 covered rights already held
only, nothing would collide for the applicant (`no_conflict_on_narrow_reading`).

**Priority.** Two legal orders, no clause of either.
-/

namespace BihLaw.Findings.Bih4419

open BihLaw Bih3299

def k10 : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := "čl. 143 st. 2" }

/-- Čl. 143 st. 2, its first limb. Conditions: an applicant for the approval; an investigation or criminal proceedings run, for any offence. -/
def Running (s : Person) : Prop := s.holds = false ∧ (s.investigated = true ∨ s.started = true)

/-- The same, if the list limits the proceedings too. -/
def RunningListed (s : Person) : Prop := Running s ∧ s.listed = true

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for a grave bodily injury (KZ čl. 172 st. 1, 'od šest mjeseci do pet godina'). There is no detention, no ban
by the court and no judgment, and every condition of čl. 143 st. 1 is met. Čl. 143 st. 2 shuts the person out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar k10 Running) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, Or.inr rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- An investigation runs for a grave bodily injury by negligence (KZ čl. 172 st. 5, 'kaznom zatvora do tri godine'); there is no indictment. -/
def suspect : Person :=
  { applicant with started := false, investigated := true, indictmentConfirmed := false, minPrisonMonths := 0, maxPrisonMonths := 36, violent := false }

/-- The same during an investigation. -/
theorem conflict_during_investigation : GenuineConflict (bar k10 Running) (notBefore .anyRight) :=
  ⟨suspect, collision ⟨rfl, Or.inl rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- A heavier offence (KZ čl. 172 st. 2, one to eight years) under investigation: here the first sentence of čl. 19 waits for the confirmation of the indictment, and the bar does not. -/
theorem conflict_heavier_before_indictment : GenuineConflict (bar k10 Running) (notBefore .anyRight) :=
  ⟨{ suspect with minPrisonMonths := 12, maxPrisonMonths := 96 }, collision ⟨rfl, Or.inl rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls -/

/-- The list limits the proceedings too: both witnesses stay. -/
theorem conflict_if_listed :
    GenuineConflictAt (bar k10 RunningListed) (notBefore .anyRight) applicant ∧ GenuineConflictAt (bar k10 RunningListed) (notBefore .anyRight) suspect :=
  ⟨⟨collision ⟨⟨rfl, Or.inr rfl⟩, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩,
    ⟨collision ⟨⟨rfl, Or.inl rfl⟩, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩⟩

/-- On the reading that čl. 19 covers only rights already held nothing collides. -/
theorem no_conflict_on_narrow_reading : ¬ GenuineConflict (bar k10 Running) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

/-- If the bar is a mere condition of the activity outside čl. 19 nothing collides. -/
theorem no_conflict_if_condition : ¬ GenuineConflict (bar k10 Running) (notBefore .outside) :=
  no_conflict_if_outside _

end BihLaw.Findings.Bih4419
