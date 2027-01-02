import BihLaw.Defeasible

/-!
# BIH-3054: a child under 14 applying for temporary residence without the criminal-record certificates: refused (state Zakon o strancima čl. 49 st. 1 tač. g, st. 3, 84 st. 1 tač. a) vs the certificates are not submitted (rulebook on foreigners čl. 27 st. 11)

Formalized in MH-2120.

**The law.** Čl. 49 st. 1: 'Strancu se može odobriti privremeni boravak ako dostavi: … g) potvrdu koju je izdao nadležni organ države porijekla da se protiv njega ne vodi krivični postupak i da nije kažnjavan za krivično djelo, …'. St. 3, for an extension: the foreigner 'dužan je dostaviti
dokaz da se protiv njega ne vodi krivični postupak i da nije kažnjavan za krivično djelo, izdat od nadležnog organa u BiH'. Čl. 84 st. 1 tač. a: the application for approval or extension 'odbija se ako: a) ne ispunjava opće uslove za odobrenje privremenog boravka iz člana 49.'

**The rulebook**, čl. 27 st. 11: 'Dokazi iz stava (1) tačke i) i stava (10) ovog člana ne dostavljaju se za maloljetnike do 14 godina života.' (the certificate of the state of origin; on an extension, that of the body in BiH). The application is then complete without them, and the Service may approve it:
an exemption after which every application had to be refused would exempt nobody (an inference; `no_collision_if_filing_only` is the other reading).

**The doubts.**
* *The Ministry prescribes the evidence* (čl. 104 st. 1: a bylaw 'kojim se propisuju dokazi koji se dostavljaju uz zahtjev za odobrenje boravka'). That lets it lay down the evidence for the law's conditions, not drop a document the law itself makes the condition ('ako dostavi'). Where the law wants an
  exemption from a proof of čl. 49 it writes it there (st. 3: the Service decides, on an extension; st. 4: daily migrants) or in čl. 58 st. 2, 3. `no_collision_if_delegated` is the other reading.
* *A child cannot have a record.* In BiH a person under 14 is a child for the criminal code (state Krivični zakon čl. 1 st. 13). The certificate speaks of the state of origin, whose law sets its own lowest age (Konvencija o pravima djeteta čl. 40 st. 3 a leaves it to each state). And the
  condition is the document, for every 'stranac'. Where age matters the law says so: čl. 122 st. 2 to 4 (fingerprints, under 12, 6 and 14), čl. 79 st. 6 (language examination).

**Priority.** A bylaw against its law: *specialis* and *posterior* do not reach across ranks, so dates are not given.
-/

namespace BihLaw.Findings.Bih3054

open BihLaw

/-- An application for temporary residence. -/
structure Application where
  /-- the applicant's age in completed years -/
  age : Nat
  /-- for an extension; otherwise for a first approval -/
  extension : Bool
  /-- the certificate of the state of origin is submitted (čl. 49 st. 1 tač. g) -/
  originCertificate : Bool
  /-- the certificate of the competent body in BiH is submitted (čl. 49 st. 3) -/
  bihCertificate : Bool
  /-- every other condition of the law for the residence is met and no other ground of refusal exists -/
  othersMet : Bool
  /-- humanitarian grounds for which the conditions of čl. 49 need not be met (čl. 58 st. 2, 3) -/
  humanitarian : Bool
  /-- a child of foreigners with residence who applies within the times of čl. 81 st. 2, 3 -/
  newbornOfResidents : Bool
  /-- the Council of Ministers approves in the interest of BiH (čl. 84 st. 9) -/
  councilApproves : Bool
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

/-- Čl. 58 st. 2, 3: residence on humanitarian grounds 'može se odobriti i strancu koji ne ispunjava uslove … iz člana 49.' -/
def humanitarianCase : Exception Application :=
  { source := lawSource "čl. 58 st. 2, 3", holds := fun s => s.humanitarian = true }

/-- Čl. 81: the child of foreigners with residence gets residence for the same period; read as a rule with its own conditions (an inference in the rulebook's favour; not the witness's case). -/
def newbornCase : Exception Application :=
  { source := lawSource "čl. 81", holds := fun s => s.newbornOfResidents = true }

/-- Čl. 84 st. 9: 'Izuzetno od stava (1) ovog člana, Vijeće ministara može, na prijedlog Ministarstva, ako je to u interesu BiH, odobriti strancu privremeni boravak u BiH.' -/
def councilCase : Exception Application :=
  { source := lawSource "čl. 84 st. 9", holds := fun s => s.councilApproves = true }

def lawExceptions : List (Exception Application) := [humanitarianCase, newbornCase, councilCase]

/-- Čl. 49 st. 1 tač. g with čl. 84 st. 1 tač. a (quoted above). Conditions: a first application without the certificate of the state of origin; on an extension the Service may waive it (st. 3). Compliant: refusing. -/
def refuseFirst : Norm Application Decision :=
  { source := lawSource "čl. 49 st. 1 tač. g, čl. 84 st. 1 tač. a"
    scope := fun s => s.extension = false ∧ s.originCertificate = false
    exceptions := lawExceptions
    deontic := .duty fun _ c => c = .refuse }

/-- Čl. 49 st. 3 with čl. 84 st. 1 tač. a (quoted above). Conditions: an application for extension without the certificate of the body in BiH, which st. 3 lets nobody waive. Compliant: refusing. -/
def refuseExtension : Norm Application Decision :=
  { source := lawSource "čl. 49 st. 3, čl. 84 st. 1 tač. a"
    scope := fun s => s.extension = true ∧ s.bihCertificate = false
    exceptions := lawExceptions
    deontic := .duty fun _ c => c = .refuse }

/-- Rulebook čl. 27 st. 11 (quoted above). Conditions: a minor up to 14 (read as under 14, the narrower reading), everything else the law asks for met. Allowed: approving without the certificates. -/
def notSubmitted : Norm Application Decision :=
  { source := rulebookSource "čl. 27 st. 11"
    scope := fun s => s.age < 14 ∧ s.othersMet = true
    deontic := .permission fun _ c => c = .approve }

/-- Witness: a ten-year-old who applies for a first residence to live with the mother, a citizen of BiH, with everything but the certificate of the state of origin. -/
def witness : Application :=
  { age := 10, extension := false, originCertificate := false, bihCertificate := false, othersMet := true,
    humanitarian := false, newbornOfResidents := false, councilApproves := false }

/-- A year later the same child applies for an extension, without the certificate of the body in BiH. -/
def extensionWitness : Application := { witness with age := 11, extension := true }

theorem not_excepted {s : Application} (hh : s.humanitarian = false) (hn : s.newbornOfResidents = false)
    (hc : s.councilApproves = false) : ∀ e ∈ lawExceptions, ¬ e.holds s := by
  intro e he h
  simp only [lawExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact Bool.noConfusion (hh.symm.trans h)
  · exact Bool.noConfusion (hn.symm.trans h)
  · exact Bool.noConfusion (hc.symm.trans h)

theorem collide : Collide notSubmitted refuseFirst witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, ⟨⟨rfl, rfl⟩, not_excepted rfl rfl rfl⟩,
    .approve, rfl, fun h => Decision.noConfusion h⟩

/-- A ten-year-old applies for a first temporary residence and submits everything but the certificate of the state of origin. The law makes submitting it a condition for every foreigner and orders refusal when a condition of čl. 49 is not met; under the rulebook it is not
submitted for a child of that age, and the residence may be approved. -/
theorem conflict : GenuineConflict notSubmitted refuseFirst :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same on an extension, for the certificate of the body in BiH (čl. 49 st. 3; rulebook čl. 27 st. 10, 11). -/
theorem conflict_extension : GenuineConflict notSubmitted refuseExtension :=
  ⟨extensionWitness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, ⟨⟨rfl, rfl⟩, not_excepted rfl rfl rfl⟩,
      .approve, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails refuseFirst notSubmitted witness :=
  (superior_beats_posterior (a := refuseFirst) (b := notSubmitted) rfl (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- The reading not taken: čl. 104 st. 1 lets the bylaw say from whom the evidence of čl. 49 is not asked. -/
def refuseFirstIfDelegated : Norm Application Decision :=
  { refuseFirst with exceptions := { source := lawSource "čl. 104 st. 1", holds := notSubmitted.scope } :: lawExceptions }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_delegated : ¬ GenuineConflict notSubmitted refuseFirstIfDelegated :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_cons_self _ _) h.1.1.1

/-- The reading not taken: the exemption concerns the filing alone and leaves the refusal to the law. -/
def filingOnly : Norm Application Decision :=
  { notSubmitted with deontic := .permission fun s c => c = .approve ∧ s.originCertificate = true }

/-- Control: on that reading nothing collides either. -/
theorem no_collision_if_filing_only : ¬ GenuineConflict filingOnly refuseFirst := by
  intro ⟨_, h⟩
  obtain ⟨_, ⟨_, hc⟩, _⟩ := h.1.2.2
  exact Bool.noConfusion (h.1.2.1.1.2.symm.trans hc)

/-- Control: from 14 on the rulebook exempts nobody. -/
theorem no_collision_from_14 (s : Application) (h : 14 ≤ s.age) : ¬ Collide notSubmitted refuseFirst s :=
  fun hc => Nat.not_lt.2 h hc.1.1.1

end BihLaw.Findings.Bih3054
