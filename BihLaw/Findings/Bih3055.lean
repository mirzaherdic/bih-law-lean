import BihLaw.Defeasible

/-!
# BIH-3055: a child under 14 applying for permanent residence without the criminal-record certificates: refused (state Zakon o strancima čl. 79 st. 1 tač. g, h, 88 st. 1 tač. a) vs the certificates are not submitted (rulebook on foreigners čl. 73 st. 3)

Formalized in MH-2120.

**The law.** Čl. 79 st. 1: 'Stalni boravak može se odobriti strancu pod uslovom da: … g) da se protiv njega ne vodi krivični postupak i da nije kažnjavan za krivično djelo, što se dokazuje potvrdom koju je izdao nadležni organ države porijekla, …'; tač. h: the same, 'što se dokazuje potvrdom koju je
izdao nadležni organ u BiH'. Čl. 88 st. 1 tač. a: the application 'odbija se ako: a) nisu ispunjeni uslovi za odobrenje stalnog boravka iz člana 79.'

**The rulebook**, čl. 73 st. 3: 'Dokaz iz stava (1) tač. h) i i) ovog člana ne dostavlja se za maloljetnike do 14 godina života.' (the same two certificates). The Service may then approve without them (an inference: otherwise the exemption would exempt nobody).

**The doubts.**
* *The condition and its proof.* The condition is a fact (no proceedings, no conviction), and a child may meet it without the paper. The law fixes how it is proved ('što se dokazuje potvrdom'), in the condition itself, so without the certificate the condition is not shown to be met. For the state of origin the fact is
  not certain from the age either: its law sets its own lowest age (Konvencija o pravima djeteta čl. 40 st. 3 a leaves it to each state; state Krivični zakon čl. 1 st. 13 has 14 for BiH). For tač. h the doubt is stronger, so the theorem rests on tač. g alone: the witness has the certificate of BiH.
  `no_collision_if_fact_suffices` is the other reading.
* *The Ministry prescribes the evidence* (čl. 104 st. 1). Čl. 79 itself writes the exemptions from its proofs, by age too (st. 6: preschool children and persons over 60 take no language examination), and has none here. `no_collision_if_delegated` is the other reading.

**Priority.** A bylaw against its law: *specialis* and *posterior* do not reach across ranks, so dates are not given.
-/

namespace BihLaw.Findings.Bih3055

open BihLaw

/-- An application for permanent residence. -/
structure Application where
  /-- the applicant's age in completed years -/
  age : Nat
  /-- the certificate of the state of origin is submitted (tač. g) -/
  originCertificate : Bool
  /-- the certificate of the competent body in BiH is submitted (tač. h) -/
  bihCertificate : Bool
  /-- in fact no proceedings are pending and there is no conviction -/
  cleanInFact : Bool
  /-- every other condition of čl. 79 is met (five years, passport, means, lodging, insurance, language), čl. 80 does not exclude the applicant's residences, and no other ground of čl. 88 exists -/
  othersMet : Bool
  deriving Repr

/-- What the Service for Foreigners' Affairs decides on the application. -/
inductive Decision where
  | approve
  | refuse
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article }

/-- Čl. 79 st. 1 tač. g, h with čl. 88 st. 1 tač. a (quoted above). Conditions: one of the certificates is missing. Compliant: refusing. -/
def refuse : Norm Application Decision :=
  { source := lawSource "čl. 79 st. 1 tač. g, h, čl. 88 st. 1 tač. a"
    scope := fun s => s.originCertificate = false ∨ s.bihCertificate = false
    deontic := .duty fun _ c => c = .refuse }

/-- Rulebook čl. 73 st. 3 (quoted above). Conditions: a minor up to 14 (read as under 14, the narrower reading), everything else the law asks for met. Allowed: approving without the certificates. -/
def notSubmitted : Norm Application Decision :=
  { source := rulebookSource "čl. 73 st. 3"
    scope := fun s => s.age < 14 ∧ s.cleanInFact = true ∧ s.othersMet = true
    deontic := .permission fun _ c => c = .approve }

/-- Witness: a twelve-year-old who has lived for five years with the mother, a citizen of BiH, on residence for family reunification, goes to school here, and submits everything, the certificate of BiH too, but not that of the state of origin. -/
def witness : Application :=
  { age := 12, originCertificate := false, bihCertificate := true, cleanInFact := true, othersMet := true }

theorem collide : Collide notSubmitted refuse witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    .approve, rfl, fun h => Decision.noConfusion h⟩

/-- A twelve-year-old with five years of residence applies for permanent residence without the certificate of the state of origin. The law has the condition proved by that certificate and orders refusal when the conditions are not met; under the rulebook it is not submitted for a child of that age, and the
residence may be approved. -/
theorem conflict : GenuineConflict notSubmitted refuse :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails refuse notSubmitted witness :=
  (superior_beats_posterior (a := refuse) (b := notSubmitted) rfl (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- The reading not taken: the condition is the fact alone, which may be shown in any way. -/
def refuseIfFactSuffices : Norm Application Decision :=
  { refuse with scope := fun s => s.cleanInFact = false }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_fact_suffices : ¬ GenuineConflict notSubmitted refuseIfFactSuffices :=
  fun ⟨_, h⟩ => Bool.noConfusion ((show _ = false from h.1.2.1.1).symm.trans h.1.1.1.2.1)

/-- The reading not taken: čl. 104 st. 1 lets the bylaw say from whom the evidence of čl. 79 is not asked. -/
def refuseIfDelegated : Norm Application Decision :=
  { refuse with exceptions := [{ source := lawSource "čl. 104 st. 1", holds := notSubmitted.scope }] }

/-- Control: on that reading nothing collides either. -/
theorem no_collision_if_delegated : ¬ GenuineConflict notSubmitted refuseIfDelegated :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_cons_self _ _) h.1.1.1

/-- Control: with both certificates the law orders no refusal on this ground. -/
theorem no_collision_with_certificates (s : Application) (hg : s.originCertificate = true) (hh : s.bihCertificate = true) :
    ¬ Collide notSubmitted refuse s := by
  intro hc
  rcases hc.2.1.1 with h | h
  · exact Bool.noConfusion (h.symm.trans hg)
  · exact Bool.noConfusion (h.symm.trans hh)

end BihLaw.Findings.Bih3055
