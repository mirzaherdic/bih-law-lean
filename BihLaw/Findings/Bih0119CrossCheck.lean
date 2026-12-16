import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0119, cross-check (MH-329)

Second formalization, written without reading `BihLaw.Findings.Bih0119` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/` (13/24, not
amended) and `corpus/state/pravilnik-o-provodjenju-zakona-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/`
(8/26, not amended).

**The provisions.** Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni
glasnik BiH 13/24):

* čl. 5 st. 1: the obliged entities ("obveznici"): banks, microcredit organisations, leasing, …
* čl. 11 st. 1: the measures of identification and monitoring (identity, beneficial owner, purpose,
  ongoing monitoring, PEP status).
* čl. 12 st. 1: "Obveznik iz člana 5. ovog zakona dužan je preduzeti mjere identifikacije i praćenja
  klijenta prilikom: … e) postojanja sumnje na pranje novca ili finansiranje terorističkih aktivnosti bez
  obzira na iznos transakcije ili sredstava, bez obzira na sva moguća odstupanja, izuzeća ili pragove."
* čl. 15 st. 9: in that case the obliged entity collects all the data of čl. 15 st. 1.
* čl. 88 st. 1 forbids telling the client that data were or will be sent to the FIU (FOO), but makes no
  exception to čl. 12; no provision of the law lets an obliged entity stop the measures to avoid tipping
  off ("dojavljivanje" appears only in čl. 52, on group programmes).
* čl. 101 st. 1: the Council of Ministers adopts the bylaws the law provides for. čl. 105: in force on
  the eighth day after publication (19. 2. 2024), so 27. 2. 2024.

Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti
(Službeni glasnik BiH 8/26), a bylaw of the Council of Ministers under the law's čl. 101:

* čl. 17 st. 3: "U slučajevima kada obveznik ustanovi sumnju na pranje novca, finansiranje terorističkih
  aktivnosti ili finansiranje širenja oružja za masovno uništenje i opravdano vjeruju da će provođenje
  postupka identifikacije i praćenja klijenta inicirati dojavu klijentu, neće nastaviti postupak i
  podnijet će izvještaj o sumnjivoj transakciji."
* čl. 48: in force on the eighth day after publication (3. 2. 2026), so 11. 2. 2026.

**The collision.** A bank suspects money laundering by a client and justifiably believes that carrying on
the identification and monitoring would tip the client off. The law obliges it to carry out the measures
whatever the exemptions; the Pravilnik obliges it not to continue them (and to report). No conduct does
both.

**Priority.** A state law and a state bylaw; neither yields to the other. Genuine
(`unsettled_of_rank_ne`); the law prevails as the higher norm (`law_prevails`).

**Open term.** "opravdano vjeruju" (justifiably believes) that the measures would tip the client off is a
judgement of the obliged entity on the facts, reviewed by its supervisor; no criteria are given. It is an
`OpenTerm`, and the theorem takes its determination as a hypothesis.

**Readings.**

* "neće nastaviti postupak" is read as a duty not to carry the measures further (the indicative "neće" in
  a bylaw commands), not as a mere permission.
* "ustanovi sumnju" and the law's "postojanja sumnje" are the same fact: the obliged entity has a
  suspicion. Both norms rest on it, so it is a field of the situation, not an open term. The Pravilnik also
  covers a suspicion of proliferation financing, which the law's tač. e does not; the witness is a
  suspicion of money laundering.
* The law's duty is read as a duty to carry the measures of čl. 11 st. 1 through; the Pravilnik's
  report is a second element of its duty that the law does not contradict (čl. 42 requires the report
  too), so the clash is on carrying on the measures alone.
-/

namespace BihLaw.Findings.Bih0119CrossCheck

open BihLaw

/-- An obliged entity facing a suspicion about a client. -/
structure Situation where
  /-- an obliged entity of the law's čl. 5 -/
  obligedEntity : Bool
  /-- it suspects money laundering or terrorist financing (law čl. 12 st. 1 tač. e) -/
  mlOrTfSuspicion : Bool
  /-- it suspects financing of the proliferation of weapons of mass destruction (Pravilnik čl. 17 st. 3) -/
  pfSuspicion : Bool
  deriving Repr, DecidableEq

/-- What the obliged entity does. -/
structure Conduct where
  /-- it carries on the measures of identification and monitoring of the client -/
  carriesOnMeasures : Bool
  /-- it files a suspicious transaction report with the FIU -/
  reports : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def pravilnikSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 8/26", article }

/-- Pravilnik čl. 17 st. 3: "opravdano vjeruju da će provođenje postupka identifikacije i praćenja
klijenta inicirati dojavu klijentu". -/
def tipOffBelief : OpenTerm Situation :=
  { term := "opravdano vjeruju da će provođenje postupka identifikacije i praćenja klijenta inicirati dojavu klijentu",
    source := pravilnikSrc "čl. 17 st. 3",
    decidedBy := "the obliged entity, under review by its supervisor (law čl. 93) and the FIU",
    why := "whether a belief that the measures would tip the client off is justified is a judgement on the facts of the case; the Pravilnik gives no criteria" }

/-- Law čl. 12 st. 1 tač. e: "Obveznik iz člana 5. ovog zakona dužan je preduzeti mjere identifikacije i
praćenja klijenta prilikom: … postojanja sumnje na pranje novca ili finansiranje terorističkih aktivnosti
…, bez obzira na sva moguća odstupanja, izuzeća ili pragove." Conditions: an obliged entity; a suspicion of
ML or TF. Duty: carry on the measures. No exception. -/
def lawDuty : Norm Situation Conduct :=
  { source := lawSrc "čl. 12 st. 1 tač. e",
    enacted := 20240227,
    scope := fun s => s.obligedEntity = true ∧ s.mlOrTfSuspicion = true,
    deontic := .duty fun _ c => c.carriesOnMeasures = true }

/-- Pravilnik čl. 17 st. 3: where the obliged entity "ustanovi sumnju na pranje novca, finansiranje
terorističkih aktivnosti ili finansiranje širenja oružja za masovno uništenje i opravdano vjeruju da će
provođenje postupka … inicirati dojavu klijentu, neće nastaviti postupak i podnijet će izvještaj o
sumnjivoj transakciji". Conditions: an obliged entity; a suspicion of ML, TF or PF; the justified belief
(open term). Duty: stop the measures and report. -/
def pravilnikDuty : Norm Situation Conduct :=
  { source := pravilnikSrc "čl. 17 st. 3",
    enacted := 20260211,
    scope := fun s => s.obligedEntity = true ∧ (s.mlOrTfSuspicion = true ∨ s.pfSuspicion = true) ∧
      tipOffBelief.Holds s,
    deontic := .duty fun _ c => c.carriesOnMeasures = false ∧ c.reports = true }

/-- The witness: an obliged entity (a bank) that suspects money laundering. -/
def witness : Situation := { obligedEntity := true, mlOrTfSuspicion := true, pfSuspicion := false }

theorem collide (h : Determined [tipOffBelief] witness) : Collide pravilnikDuty lawDuty witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, h _ (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro c hc
  have h₁ : c.carriesOnMeasures = false := hc.1.1
  have h₂ : c.carriesOnMeasures = true := hc.2
  rw [h₁] at h₂
  exact Bool.false_ne_true h₂

theorem unsettled : ¬ Settled pravilnikDuty lawDuty ∧ ¬ Settled lawDuty pravilnikDuty :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is applied where they collide: it is the higher norm of one legal order. -/
theorem law_prevails (h : Determined [tipOffBelief] witness) : Prevails lawDuty pravilnikDuty witness :=
  (superior_beats_posterior (a := lawDuty) (b := pravilnikDuty) rfl (by decide) (fun h => h)
    (fun h => h) (collide h).2.1 (collide h).1).2

/-- A bank suspects that a client launders money and, as the bank determines, justifiably believes that
carrying on the identification and monitoring would tip the client off. Law čl. 12 st. 1 tač. e obliges
it to take the measures whatever the exemptions; Pravilnik čl. 17 st. 3 obliges it not to continue them.
No conduct honours both; bylaw against law, so no reconciling rule decides it. The conclusion rests on the
determination of the open term. -/
theorem conflict (h : Determined [tipOffBelief] witness) : GenuineConflict pravilnikDuty lawDuty :=
  ⟨witness, collide h, unsettled⟩

end BihLaw.Findings.Bih0119CrossCheck
