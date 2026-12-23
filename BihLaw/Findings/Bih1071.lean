import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1071 (rejected): a pupil educated abroad may be enrolled conditionally in a secondary school before the certificate is recognised (SBK Zakon o srednjoj školi čl. 56 st. 2) vs no enrolment 'bez konačnog rješenja o priznavanju' (SBK Zakon o priznavanju inostranih obrazovnih isprava čl. 29 st. 1): decided by čl. 56 st. 3

Decided in MH-920.

Zakon o srednjoj školi (SS; Službene novine Srednjobosanskog kantona 11/01, 17/04; the amending law 15/12 is not in corpus):
* čl. 56 st. 2: 'Učenici koji su se obrazovali u inozemstvu mogu se uvjetno upisati u odgovarajuću srednju školu dok se ne
  izvrši nostrifikacija, odnosno ekvivalencija njihovih svjedodžbi, a najduže do završetka prvog polugodišta tekuće godine.'
* čl. 56 st. 3: 'Upis učenika u srednju školu iz stava 2 ovoga člana obavlja se u skladu s posebnim zakonom o nostrifikaciji i
  ekvivalenciji stečenih obrazovnih isprava koje obavlja Ministarstvo.'

Zakon o priznavanju inostranih obrazovnih isprava (PR; Službene novine Srednjobosanskog kantona 8/26, in force 4 August 2026):
* čl. 29 st. 1: 'Obrazovne ustanove s područja Srednjobosanskog kantona ne mogu upisivati učenike u osnovnu i srednju školu …
  bez konačnog rješenja o priznavanju …'
* čl. 26: if the procedure for primary and secondary school certificates is not finished in 60 days 'ili do početka školske
  godine', the Ministry issues a confirmation (st. 1), which 'služi samo kao osnova za nastavak obrazovanja do okočanja
  postupka' (st. 2).
* čl. 38: the Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava 10/02 ceases to apply.

**What decides the pair.** Čl. 56 st. 3 says of the *enrolment* of st. 2 ('Upis učenika … iz stava 2'), not only of the
recognition, that it is carried out in accordance with the special law on recognition. It names that law by its subject, without a
gazette number, so it now points to PR, which took the place of the law of 2002 (čl. 38). What st. 2 allows is thus conditional
enrolment as far as the special law admits it (`Reading.enrolment`), and st. 2 permits nothing that PR čl. 29 st. 1 forbids.

**St. 2 keeps an effect.** The finding's reason for the other reading was that st. 2 would then be empty. It is not: a pupil with
the Ministry's confirmation may continue education until the procedure ends (PR čl. 26 st. 2), and that is what SS čl. 56 st. 2
calls conditional enrolment, with its own last day (`keeps_effect`).

**The reading not taken** (`Reading.procedureOnly`): st. 3 only sends the recognition procedure to the special law. Then the pair is a
genuine conflict, the earlier special law against the later general one (`genuine_if_procedure_only`). The rejection rests on st. 3.

Modelling choices.
* Situation: a pupil whose foreign certificate is subject to recognition asks to be enrolled: the level of the school, whether
  there is a final decision, whether the Ministry has issued the confirmation, whether the first half-year has ended.
* Conduct: the school enrols fully, enrols conditionally, or does not enrol.
* 'Upisivati' in PR čl. 29 st. 1 is read as any enrolment, the reading most favourable to a conflict.
* St. 3 is written into what st. 2 allows, not as `yields`: it does not rank two rules, it limits the permission.
-/

namespace BihLaw.Findings.Bih1071

inductive Level where
  | primary
  | secondary
  | higher
  deriving Repr, DecidableEq

/-- A pupil educated abroad, with a certificate subject to recognition, asks to be enrolled. -/
structure Request where
  level : Level
  /-- the final decision on recognition has been issued (PR čl. 25, 29) -/
  finalDecision : Bool
  /-- the Ministry has issued the confirmation of PR čl. 26 st. 1 -/
  confirmation : Bool
  /-- the first half-year of the current school year has ended -/
  firstHalfYearOver : Bool
  deriving Repr

/-- What the school does. -/
inductive Handling where
  | enrolsFully
  | enrolsConditionally
  | doesNotEnrol
  deriving Repr, DecidableEq

def prSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o priznavanju inostranih obrazovnih isprava",
    gazette := "Službene novine Srednjobosanskog kantona 8/26", article }

def ssSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- PR čl. 29 st. 1 (quoted above). Condition encoded: no final decision. Exception: a primary or secondary pupil with the
confirmation of čl. 26 may continue education. Compliant: the school does not enrol. In force 4 August 2026 (čl. 43). -/
def ban : Norm Request Handling :=
  { source := prSource "čl. 29 st. 1"
    enacted := 20260804
    scope := fun r => r.finalDecision = false
    exceptions := [{ source := prSource "čl. 26 st. 2",
                     holds := fun r => r.confirmation = true ∧ r.level ≠ .higher }]
    deontic := .duty fun _ h => h = .doesNotEnrol }

/-- Two readings of SS čl. 56 st. 3. -/
inductive Reading where
  /-- The enrolment of st. 2 must itself accord with the special law (taken). -/
  | enrolment
  /-- Only the recognition procedure is left to the special law. -/
  | procedureOnly
  deriving Repr, DecidableEq

/-- SS čl. 56 st. 2 with st. 3 (quoted above). Conditions encoded: a secondary school, recognition not finished, the first
half-year not over. Allowed: conditional enrolment; on the reading `.enrolment` only where the special law does not forbid it
(st. 3). In force 1 September 2001 (čl. 127, the eighth day after 24 August 2001). -/
def conditional (rd : Reading) : Norm Request Handling :=
  { source := ssSource "čl. 56 st. 2"
    enacted := 20010901
    scope := fun r => r.level = .secondary ∧ r.finalDecision = false ∧ r.firstHalfYearOver = false
    deontic := .permission fun r h => h = .enrolsConditionally ∧ (rd = .enrolment → ¬ ban.applies r) }

/-- The rejection: read with st. 3, čl. 56 st. 2 allows nothing PR čl. 29 st. 1 forbids, in any situation. -/
theorem not_genuine : ¬ GenuineConflict (conditional .enrolment) ban :=
  fun ⟨_, ⟨_, hb, _, ⟨_, hp⟩, _⟩, _⟩ => hp rfl hb

/-- A pupil returns from Austria; the recognition is not finished at the start of the school year and the Ministry has issued the
confirmation. -/
def withConfirmation : Request :=
  { level := .secondary, finalDecision := false, confirmation := true, firstHalfYearOver := false }

/-- St. 2 is not empty on the reading taken: with the confirmation the pupil may be enrolled conditionally. -/
theorem keeps_effect :
    (conditional .enrolment).applies withConfirmation ∧ ¬ ban.applies withConfirmation ∧
      ∃ p, (conditional .enrolment).deontic = .permission p ∧ p withConfirmation .enrolsConditionally := by
  have hb : ¬ ban.applies withConfirmation :=
    Norm.not_applies_of_defeated ⟨_, List.mem_singleton.mpr rfl, rfl, by decide⟩
  exact ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, hb, _, rfl, rfl, fun _ => hb⟩

/-- The candidate's witness: the pupil files for recognition on 5 October 2026 and asks for conditional enrolment the same week,
with neither decision nor confirmation. -/
def witness : Request :=
  { level := .secondary, finalDecision := false, confirmation := false, firstHalfYearOver := false }

theorem ban_applies_witness : ban.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [ban, List.mem_singleton] at he
  subst he
  intro h
  exact Bool.noConfusion h.1

/-- On the reading not taken the pair would be a genuine conflict: *specialis* for the school law, *posterior* for the recognition
law. The rejection rests on čl. 56 st. 3. -/
theorem genuine_if_procedure_only : GenuineConflict (conditional .procedureOnly) ban :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ban_applies_witness,
      ⟨.enrolsConditionally, ⟨rfl, fun h => Reading.noConfusion h⟩, fun h => Handling.noConfusion h⟩⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2.1, { witness with level := .primary }, rfl, fun h => Level.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih1071
