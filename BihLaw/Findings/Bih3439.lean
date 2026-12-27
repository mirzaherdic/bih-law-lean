import BihLaw.Findings.Bih3424

/-!
# BIH-3439: Candidate for civil servant or employee in Županija Posavska charged with an offence punishable by up to five years: may not be admitted once criminal proceedings run (Zakon o državnim službenicima i namještenicima čl. 28 tač. g, čl. 64 tač. g) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2432. Cantonal act: Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj (Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17). Federal act:
Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 28 tač. g (civil servants), čl. 64 tač. g (employees): 'mora ispunjavati slijedeće opće uvjete: … da se ne vodi kazneni postupak protiv tog kandidata, odnosno da mu pravomoćnom sudskom presudom nije
  izrečena zaštitna mjera zabrane obavljanja poslova u državnoj službi a čije trajanje nije isteklo do dana objavljivanja javnog natječaja.'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3424.lean`.

**'Odnosno'** joins two conditions here, and both are asked for: the lead-in demands the conditions listed, and the two concern different facts (running proceedings, a measure after a final judgment). If it
offered a choice, a person without such a measure would meet the point although proceedings run, and nothing would collide (`no_conflict_if_either_condition_suffices`). That reading would let in a person whose
ban still runs as long as no new proceedings do, so it is not taken.

**Does čl. 19 supply the first day?** As in BIH-3424 (`Bih3424.no_collision_if_zkp_sets_the_day`). **Other grounds** honour both laws; the witness has none.
-/

namespace BihLaw.Findings.Bih3439

open BihLaw Bih3299 Bih3424

def posavina (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

/-- Tač. g (quoted above). Conditions: a candidate; proceedings run, or a protective measure of a final judgment is in force (`finalJudgment`). -/
def RunningOrBanned (s : Person) : Prop := s.holds = false ∧ (s.started = true ∨ s.finalJudgment = true)

/-- The witness in words: the indictment of a person who applies for a post as civil servant is confirmed for a light bodily injury, punishable by a fine or up to one year. There is no detention, no ban by
the court, no judgment, and every other condition is met. Tač. g shuts the person out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (posavina "čl. 28 tač. g") RunningOrBanned) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, Or.inl rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same for a post as employee ('namještenik'). -/
theorem conflict_employee : GenuineConflict (bar (posavina "čl. 64 tač. g") RunningOrBanned) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, Or.inl rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls -/

/-- The reading not taken: either condition suffices, so only who fails both is barred. That person has the ban of a final judgment as another ground, and nothing collides. -/
theorem no_conflict_if_either_condition_suffices (src : Source) (r : Reading) :
    ¬ GenuineConflict (bar src fun s => s.holds = false ∧ s.started = true ∧ s.finalJudgment = true) (notBefore r) :=
  fun ⟨s, h, _⟩ => no_collision_with_other_ground src _ r s (Or.inl h.1.1.2.2) [] h

/-- On the reading that čl. 19 covers only rights already held nothing collides. -/
theorem no_conflict_on_narrow_reading (src : Source) : ¬ GenuineConflict (bar src RunningOrBanned) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

end BihLaw.Findings.Bih3439
