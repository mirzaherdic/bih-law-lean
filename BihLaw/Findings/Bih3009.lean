import BihLaw.Defeasible

/-!
# BIH-3009: grant agreements of Kanton Sarajevo: the premier only informs the Assembly (Ustav Kantona Sarajevo čl. 41 st. 3) vs the Assembly consents to agreements in international cooperation (čl. 29 st. 1 tač. e, 18 st. 1 tač. k)

Formalized in MH-2088. Result: no finding. Two readings of čl. 41 st. 3 are possible and neither leaves a conflict.

Ustav Kantona Sarajevo:
* čl. 41 st. 2: 'Sporazumi i drugi akti iz oblasti međunarodnih odnosa stupaju na snagu nakon verifikacije u Skupštini.'
* čl. 41 st. 3: 'Sporazumi ili drugi akti međunarodnog karaktera kojima se pruža bespovratna ili besplatna pomoć Kantonu za vršenje njegovih funkcija ne podliježu
  verifikaciji iz prethodnog stava, ali je Premijer Kantona dužan o njima redovno obavještavati Skupštinu.'
* čl. 29 st. 1 tač. e: the premier concludes contracts, 's tim da se za ugovore veće vrijednosti, u skladu sa zakonom, i ugovore iz oblasti međunarodne
  saradnje, mora pribaviti saglasnost Skupštine, …'
* čl. 18 st. 1 tač. k: the Assembly 'odobrava zaključivanje ugovora i sporazuma u oblasti međunarodnih odnosa i međunarodne suradnje'.

Modelling choices.
* Situation: an agreement the premier concludes for the canton ('drugi akti' that are no agreement are outside for all the norms alike). Conduct: which approvals of the
  Assembly the premier obtains, and whether the premier reports.
* **Wide reading** (`aid`): for grants the report takes the place of the Assembly's approval of an international agreement, before or after conclusion. Then čl. 41
  st. 3 covers only a part of the agreements in international cooperation, and prevails as the special rule of the same act (`settled_consent`, `settled_approval`).
* **Narrow reading** (`aidNarrow`): st. 3 lifts only the verification of st. 2, after conclusion, and leaves the prior consent of čl. 29 and 18 as it is. Then the
  premier obtains the consent, and nothing collides (`no_collision_narrow`).
* **Contracts of greater value.** Čl. 29 asks for consent to these too, whether international or not. St. 3 names only the verification of international
  agreements, so it is read as leaving that consent alone on both readings (`no_collision_value`).
* The amendments of 2004 wrote čl. 29 tač. e; provisions of one act are not ordered by date.
* The consent of the Parliaments of the Federation and of BiH (čl. 29 st. 1 tač. e) is not lifted by st. 3 and is not modelled.
-/

namespace BihLaw.Findings.Bih3009

open BihLaw

/-- An agreement the premier concludes for the canton. -/
structure Agreement where
  /-- In 'oblast međunarodne saradnje' (čl. 29, 18), 'međunarodnog karaktera' (čl. 41 st. 3). -/
  international : Bool
  /-- Gives the canton 'bespovratna ili besplatna pomoć' for its functions (čl. 41 st. 3). -/
  grant : Bool
  /-- 'veće vrijednosti, u skladu sa zakonom' (čl. 29 st. 1 tač. e). -/
  greaterValue : Bool
  deriving Repr, DecidableEq

/-- What the premier does about the Assembly. -/
structure Conduct where
  /-- Obtains consent to the conclusion as an international agreement. -/
  consent : Bool
  /-- Obtains consent as a contract of greater value. -/
  valueConsent : Bool
  /-- Submits the concluded agreement for verification (čl. 41 st. 2). -/
  verified : Bool
  /-- Reports to the Assembly (čl. 41 st. 3). -/
  informed : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
    article := article }

/-- Čl. 41 st. 3, wide reading (quoted above). Conditions encoded: international character, and a grant or free aid to the canton for its functions. Allowed: to report
only, with no approval of the agreement as an international one. -/
def aid : Norm Agreement Conduct :=
  { source := src "čl. 41 st. 3"
    scope := fun a => a.international = true ∧ a.grant = true
    deontic := .permission fun a c => c.informed = true ∧ (a.greaterValue = true → c.valueConsent = true) }

/-- Čl. 41 st. 3, narrow reading: only the verification of st. 2 may be left out; the prior consent is untouched. -/
def aidNarrow : Norm Agreement Conduct :=
  { aid with deontic := .permission fun a c =>
      c.informed = true ∧ c.consent = true ∧ (a.greaterValue = true → c.valueConsent = true) }

/-- Čl. 29 st. 1 tač. e, for contracts in international cooperation (quoted above). -/
def consentDuty : Norm Agreement Conduct :=
  { source := src "čl. 29 st. 1 tač. e"
    scope := fun a => a.international = true
    deontic := .duty fun _ c => c.consent = true }

/-- Čl. 18 st. 1 tač. k (quoted above): the Assembly approves the conclusion. -/
def approvalDuty : Norm Agreement Conduct :=
  { consentDuty with source := src "čl. 18 st. 1 tač. k" }

/-- Čl. 29 st. 1 tač. e, for contracts of greater value (quoted above). -/
def valueDuty : Norm Agreement Conduct :=
  { source := src "čl. 29 st. 1 tač. e"
    scope := fun a => a.greaterValue = true
    deontic := .duty fun _ c => c.valueConsent = true }

/-- A foreign city gives the canton a grant for a hospital. -/
def witness : Agreement := { international := true, grant := true, greaterValue := false }

/-- An agreement in international cooperation that is no grant. -/
def cooperation : Agreement := { international := true, grant := false, greaterValue := false }

/-- On the wide reading the words do collide: the premier may only report, and must have consent. -/
theorem collide_literal : Collide aid consentDuty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨{ consent := false, valueConsent := false, verified := false, informed := true }, by decide, by decide⟩⟩

/-- Lex specialis inside one act: grants are a part of the agreements in international cooperation. -/
theorem settled_consent : Settled aid consentDuty :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, cooperation, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem settled_approval : Settled aid approvalDuty :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, cooperation, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On the narrow reading nothing collides: whoever keeps to st. 3 has the consent. -/
theorem no_collision_narrow (a : Agreement) :
    ¬ Collide aidNarrow consentDuty a ∧ ¬ Collide aidNarrow approvalDuty a :=
  ⟨fun hc => hc.2.2.elim fun _ h => h.2 h.1.2.1, fun hc => hc.2.2.elim fun _ h => h.2 h.1.2.1⟩

/-- The consent to contracts of greater value stands beside st. 3. -/
theorem no_collision_value (a : Agreement) : ¬ Collide aid valueDuty a :=
  fun hc => hc.2.2.elim fun _ h => h.2 (h.1.2 hc.2.1.1)

/-- No genuine conflict on either reading, for any agreement and either article. -/
theorem not_genuine :
    ¬ GenuineConflict aid consentDuty ∧ ¬ GenuineConflict aid approvalDuty ∧
      ¬ GenuineConflict aidNarrow consentDuty ∧ ¬ GenuineConflict aidNarrow approvalDuty :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_consent) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_approval) h,
    fun ⟨a, h⟩ => (no_collision_narrow a).1 h.1,
    fun ⟨a, h⟩ => (no_collision_narrow a).2 h.1⟩

end BihLaw.Findings.Bih3009
