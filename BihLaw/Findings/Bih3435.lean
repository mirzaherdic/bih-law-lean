import BihLaw.Findings.Bih3424

/-!
# BIH-3435: Candidate for civil servant or employee in Kanton 10 charged with an offence punishable by up to five years: may not be admitted once criminal proceedings run (Zakon o državnim službenicima i namještenicima čl. 35 st. 1 tač. h, čl. 89 st. 1 tač. h) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2432. Cantonal act: Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji (Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22).
Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 35 st. 1 tač. h (civil servants): 'u državnu službu ne mogu biti primljene osobe protiv kojih se vodi kazneni postupak ili koje su osuđene za kaznena djela za koje je propisana kazna od najmanje dvije
  godine zatvora prema domaćem ili međunarodnom pravu za kaznena djela protiv života i tijela, čovječnosti, morala, javnog ili privatnog vlasništva, javne uprave i javnog interesa ili zbog pronevjere u
  javnom sektoru, osim ako je nastupila rehabilitacija prema posebnom zakonu.'
* čl. 89 st. 1 tač. h (employees): the same ('za koja').

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3424.lean`.

**The list and 'najmanje dvije godine'** may limit the convicted only, or the proceedings too; and the measure may be the highest or the least one prescribed (left open in BIH-2215). The witness offence is one
against life and body, punishable by six months to five years, so the conflict holds in the first case (`conflict`) and, with the highest measure, in the second (`conflict_if_listed`). If the least
measure limits the proceedings too, that witness falls away. What is left is the first sentence of čl. 19, for a heavier offence while proceedings run and the indictment is not yet confirmed
(`conflict_if_least_measure`).

**The convicted** are BIH-2215. The exception for rehabilitation presupposes a conviction and does not reach a person against whom proceedings only run.

**Does čl. 19 supply the first day?** As in BIH-3424 (`Bih3424.no_collision_if_zkp_sets_the_day`). **Other grounds** honour both laws; the witness has none.
-/

namespace BihLaw.Findings.Bih3435

open BihLaw Bih3299 Bih3424

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article }

/-- The witness in words: the indictment of a person who applies for a post as civil servant is confirmed for a grave bodily injury (Krivični zakon FBiH čl. 172 st. 1, 'od šest mjeseci do pet godina'). There
is no detention, no ban by the court, no judgment, and every other condition is met. Tač. h shuts the person out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (k10 "čl. 35 st. 1 tač. h") Running) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same for a post as employee ('namještenik'). -/
theorem conflict_employee : GenuineConflict (bar (k10 "čl. 89 st. 1 tač. h") Running) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls: the scope of the bar -/

/-- The narrower bar: proceedings run for an offence of the list (`listed`) whose prescribed punishment, by the measure `m`, is two years or more. -/
def RunningListed (m : Person → Nat) (s : Person) : Prop := Running s ∧ s.listed = true ∧ 24 ≤ m s

/-- The list and the highest measure limit the proceedings too: the same witness. -/
theorem conflict_if_listed :
    GenuineConflict (bar (k10 "čl. 35 st. 1 tač. h") (RunningListed Person.maxPrisonMonths)) (notBefore .anyRight) ∧
      GenuineConflict (bar (k10 "čl. 89 st. 1 tač. h") (RunningListed Person.maxPrisonMonths)) (notBefore .anyRight) :=
  ⟨⟨applicant, collision ⟨⟨rfl, rfl⟩, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩,
    ⟨applicant, collision ⟨⟨rfl, rfl⟩, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩⟩

/-- Proceedings for a grave bodily injury of a member of the family with danger to life (čl. 172 st. 4 with st. 2, 'od dvije do deset godina') run, but the indictment is not confirmed. -/
def heavierUnconfirmed : Person := { applicant with indictmentConfirmed := false, minPrisonMonths := 24, maxPrisonMonths := 120 }

/-- The least measure limits the proceedings too: the conflict is left for a heavier offence before the indictment is confirmed, if proceedings already 'run' then. -/
theorem conflict_if_least_measure :
    GenuineConflict (bar (k10 "čl. 35 st. 1 tač. h") (RunningListed Person.minPrisonMonths)) (notBefore .anyRight) :=
  ⟨heavierUnconfirmed, collision ⟨⟨rfl, rfl⟩, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- On that reading the witness of `conflict` is not barred. -/
theorem witness_not_barred_if_least_measure : ¬ RunningListed Person.minPrisonMonths applicant :=
  fun h => absurd h.2.2 (by decide)

end BihLaw.Findings.Bih3435
