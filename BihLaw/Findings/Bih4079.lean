import BihLaw.Defeasible

/-!
# BIH-4079 (rejected): refusal of treatment by a mentally ill patient who can understand it (Brčko Zakon o zdravstvenoj zaštiti čl. 32 st. 1 vs Zakon o zaštiti lica s mentalnim poremećajima čl. 6)

Examined in MH-3550.

**The health care law (ZZZ).** Čl. 32 st. 1: 'Pacijent ima pravo da odbije predloženi medicinski tretman, čak i u slučaju kada se njime spašava ili održava njegov život, izuzev lica oboljelih od mentalnih bolesti.'
Čl. 30 st. 2, 3: 'Pacijent daje pisanu izjavu o pristanku na predloženi medicinski tretman …'; 'Pristanak … pacijent može pismeno opozvati.' Čl. 35 sends the urgent placement of the mentally ill to the Zakon o zaštiti lica s mentalnim poremećajem.

**The law on persons with mental disorders (ZZL).** Čl. 6 st. 1: a person who can understand the procedure and decide 'može se pregledati ili podvrgnuti ljekarskom postupku samo uz njegov pismeni pristanak'; st. 6: consent 'može se povući u bilo kojem trenutku'. Čl. 7: no consent in an emergency, nor, under conditions, after
involuntary placement.

**The reading taken: the words 'izuzev lica …' take these persons out of the right čl. 32 gives, and order or allow nothing.** An exclusion from a right is no ban and no licence to treat. Three grounds in the text:
1. Čl. 30 asks for the written consent of every patient and lets every patient withdraw it, with no exception for the mentally ill. A licence to treat them against their will would contradict it (`licence_contradicts_own_act`), and the institution is fined for treatment contrary to čl. 30 (čl. 176 st. 1 tač. h).
2. The act has a rule for what it lets be done without consent (čl. 34, emergencies), and it does not name the mentally ill.
3. Another law governs them, and čl. 35 knows it. There refusal is regulated by capacity. The exclusion keeps a use: for those who cannot decide, the absolute right of čl. 32 ('čak i … spašava … život') does not hold, and čl. 6 st. 3, 4 and čl. 7 of the special law apply.

So where the person is mentally ill, čl. 32 st. 1 is silent and čl. 6 alone governs (`not_genuine`). This is an interpretation, not a proof.

**The reading not taken.** Read a contrario as a licence to treat the mentally ill despite refusal, the earlier special law and the later general one point opposite ways and the conflict is genuine (`genuine_if_licence`).
-/

namespace BihLaw.Findings.Bih4079

open BihLaw

/-- A patient to whom a treatment is proposed. -/
structure Patient where
  /-- 'lice oboljelo od mentalne bolesti' (ZZZ čl. 32), 'lice s mentalnim poremećajima' (ZZL čl. 3 tač. a: 'mentalnih poremećaja ili bolesti') -/
  mentallyIll : Bool
  /-- can understand the procedure and decide (ZZL čl. 6 st. 1); an adult with legal capacity (ZZZ čl. 31, 32 st. 2) -/
  capable : Bool
  /-- immediate danger to life or health (ZZL čl. 7 st. 1; ZZZ čl. 34) -/
  emergency : Bool
  /-- placed involuntarily, treated under ZZL čl. 7 st. 3 or čl. 11 st. 2 -/
  involuntary : Bool
  deriving Repr

inductive Course where
  /-- the patient consents and is treated -/
  | treatedWithConsent
  /-- the patient refuses, or withdraws consent, and is not treated -/
  | refusedNotTreated
  /-- the patient refuses and is treated all the same -/
  | treatedDespiteRefusal
  deriving DecidableEq, Repr

def healthSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article }

def mentalSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zaštiti lica s mentalnim poremećajima",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/06", article }

/-- 'izuzev lica oboljelih od mentalnih bolesti' -/
def excluded : Exception Patient :=
  { source := healthSource "čl. 32 st. 1", holds := fun p => p.mentallyIll = true }

/-- ZZZ čl. 32 st. 1 (quoted above): the right to refuse. In force 11. 11. 2011 (čl. 190). -/
def mayRefuse : Norm Patient Course :=
  { source := healthSource "čl. 32 st. 1"
    enacted := 20111111
    scope := fun p => p.capable = true
    exceptions := [excluded]
    deontic := .permission fun _ c => c ≠ .treatedDespiteRefusal }

/-- The two cases of ZZL čl. 7 without consent. -/
def withoutConsent : Exception Patient :=
  { source := mentalSource "čl. 7 st. 1, 3", holds := fun p => p.emergency = true ∨ p.involuntary = true }

/-- ZZL čl. 6 st. 1, 6 (quoted above): treatment only with consent that stands. `enacted`: the act was adopted on 25. 1. 2006 and published in 12/06; the day is not known, and only the year matters here. -/
def onlyWithConsent : Norm Patient Course :=
  { source := mentalSource "čl. 6 st. 1, 6"
    enacted := 20061231
    scope := fun p => p.mentallyIll = true ∧ p.capable = true
    exceptions := [withoutConsent]
    deontic := .duty fun _ c => c ≠ .treatedDespiteRefusal }

/-- No patient is under both rules: the exclusion takes out everybody the special law governs. -/
theorem not_genuine : ¬ GenuineConflict mayRefuse onlyWithConsent :=
  fun ⟨_, h⟩ => h.1.1.2 excluded (List.mem_singleton.2 rfl) h.1.2.1.1.1

/-- ZZZ čl. 34: an emergency in which the patient cannot consent. -/
def urgent : Exception Patient :=
  { source := healthSource "čl. 34", holds := fun p => p.emergency = true }

/-- ZZZ čl. 30 st. 2, 3 (quoted above): consent of every patient who can give it. -/
def everyPatientConsents : Norm Patient Course :=
  { source := healthSource "čl. 30 st. 2, 3"
    enacted := 20111111
    scope := fun p => p.capable = true
    exceptions := [urgent]
    deontic := .duty fun _ c => c ≠ .treatedDespiteRefusal }

/-- The reading not taken: the exclusion allows treating the mentally ill despite refusal. -/
def licence : Norm Patient Course :=
  { source := healthSource "čl. 32 st. 1"
    enacted := 20111111
    scope := fun p => p.mentallyIll = true
    deontic := .permission fun _ c => c = .treatedDespiteRefusal }

/-- A person with a mental illness who understands the proposed procedure and refuses it; no emergency, no involuntary placement. -/
def witness : Patient := { mentallyIll := true, capable := true, emergency := false, involuntary := false }

theorem consent_applies : onlyWithConsent.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he h => ?_⟩
  simp only [onlyWithConsent, List.mem_singleton] at he
  subst he
  rcases h with h | h <;> exact Bool.noConfusion h

/-- Control: on that reading the conflict is genuine; the special law is the earlier one. -/
theorem genuine_if_licence : GenuineConflict licence onlyWithConsent := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, consent_applies, .treatedDespiteRefusal, rfl, fun h => h rfl⟩, ?_⟩
  have h := unsettled_specialis_posterior (a := onlyWithConsent) (b := licence)
    ⟨rfl, rfl, fun _ h => h.1, { witness with capable := false }, rfl, fun h => Bool.noConfusion h.2⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  exact ⟨h.2, h.1⟩

/-- That reading would also set čl. 32 st. 1 against čl. 30 of the same act. -/
theorem licence_contradicts_own_act : Collide licence everyPatientConsents witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, fun e he h => ?_⟩, .treatedDespiteRefusal, rfl, fun h => h rfl⟩
  simp only [everyPatientConsents, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

end BihLaw.Findings.Bih4079
