import BihLaw.Defeasible

/-!
# BIH-3876: a citizen who applies for consent to a qualifying holding in an RS bank: proof of misdemeanour penalties with the application (decision of the Banking Agency čl. 17 st. 2 tač. 2) vs nobody may ask citizens for it (RS Zakon o prekršajima čl. 228 st. 5)

Formalized in MH-2594, on the shape of BIH-2150 and 2151.

* Decision ("Odluka", 96/25, 18/26) čl. 17 st. 2: 'Уз захтјев из става 1. овог члана, доставља се сљедећа документација: … 2) Физичка лица: … 2. доказ из евиденција надлежних органа да ли је кандидату изречена казна, мјера или
  прекршајна санкција за дјела из т. 15. и 16. Упитника у периоду од пет година од дана правоснажности пресуде, …' St. 1: applications for a holding of over 20, 30 or 50%, 'Физичка и правна лица'.
* Banking law (Zakon o bankama Republike Srpske 4/17 to 45/25) čl. 45 st. 3: if the application 'nije uredan', the Agency 'pismenim putem će zatražiti od podnosioca zahtjeva dodatnu dokumentaciju neophodnu za rješavanje zahtjeva'.
* Banking law čl. 41 st. 6: 'Agencija donosi akt kojim razrađuje uslove, te propisuje dokumentaciju i podatke koji se prilažu uz zahtjev za izdavanje prethodne saglasnosti za sticanje kvalifikovanog učešća iz ovog člana.'
* Banking law čl. 44 st. 1 tač. 2, the criterion on convictions, names criminal offences and economic offences ('privredni prestup'), not misdemeanours.
* Misdemeanour law ("ZP", 63/14 to 90/23) čl. 228 st. 5: 'Niko nema pravo da traži od građana da podnesu dokaze o svojoj kažnjivosti ili nekažnjivosti.' St. 3: on a reasoned request a competent body can be given the data itself, if there is 'opravdan interes
  zasnovan na zakonu'. St. 6: persons get the data on themselves on request.

**Shape.** What must be enclosed the Agency may demand, and does when it is missing. The ZP gives that right to nobody. So: a permission to demand against a prohibition. The Agency honours both by not demanding (`both_can_be_met`); a proof
handed in unasked and the assessment of the person as such are not touched.

**Whom 'niko' binds.** Everybody, as decided for the same sentence of the FBiH criminal procedure law (MH-1591): the article is on giving out data from the record to bodies and persons outside the proceedings. If it bound only the bodies in
misdemeanour proceedings, nothing would collide (`no_conflict_if_only_proceedings`).

**The delegation of the banking law.** Čl. 41 st. 6 lets the Agency say which documents are enclosed. Read here: within the laws. It does not mention proof of misdemeanours, nor does the criterion of čl. 44 st. 1 tač. 2. The banking law is later and special, so if the
delegation were read as an exception of čl. 228 st. 5, nothing would collide (`no_conflict_if_delegation_is_exception`).

**Not covered.** Čl. 26 st. 9 tač. 7 and čl. 28 st. 4 tač. 9 ask the same proof of the bank for its candidates: the bank is no 'građanin', and the banking law itself asks for documents on the candidates' conditions (čl. 61 st. 3, 70 st. 5).
The questionnaire (Prilog 1), whose points 15 and 16 name the acts, is not in `corpus/`; the case is one of the acts it lists that was a misdemeanour.

**Priority.** One legal order; the law stands above the decision, which does not settle the collision.
-/

namespace BihLaw.Findings.Bih3876

inductive Applicant where
  /-- a natural person, citizen -/
  | citizen
  | foreignPerson
  | legalPerson
  deriving DecidableEq, Repr

/-- An application for consent to a qualifying holding in a bank with its seat in Republika Srpska. -/
structure Application where
  applicant : Applicant
  /-- the holding passes 20, 30 or 50% (čl. 17 st. 1) -/
  overThreshold : Bool
  /-- the proof from the record on misdemeanour penalties is not enclosed -/
  proofMissing : Bool
  deriving DecidableEq, Repr

/-- What the Agency does about the missing proof. -/
inductive Handling where
  | demandsProof
  | doesNotDemand
  deriving DecidableEq, Repr

def decisionSource : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност у Републици Српској",
    gazette := "Službeni glasnik Republike Srpske 96/25, 18/26", article := "čl. 17 st. 2 tač. 2" }

def zpSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article := "čl. 228 st. 5" }

def delegationSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article := "čl. 41 st. 6" }

/-- Odluka čl. 17 st. 2 tač. 2 with banking law čl. 45 st. 3 (quoted above). Conditions: a natural person applies for a holding over a threshold; the proof is missing. Allowed: demanding it. -/
def mayDemand : Norm Application Handling :=
  { source := decisionSource
    enacted := 20251115
    scope := fun s => s.applicant ≠ .legalPerson ∧ s.overThreshold = true ∧ s.proofMissing = true
    deontic := .permission fun _ h => h = .demandsProof }

/-- ZP čl. 228 st. 5 (quoted above). Conditions: a citizen; `bindsAll` is the reading of 'niko'. Compliant: the proof is not demanded. -/
def noDemand (bindsAll : Prop) : Norm Application Handling :=
  { source := zpSource
    enacted := 20140726
    scope := fun s => bindsAll ∧ s.applicant = .citizen
    deontic := .duty fun _ h => h ≠ .demandsProof }

def witness : Application := { applicant := .citizen, overThreshold := true, proofMissing := true }

/-- The witness in words: a citizen applies for consent to buy 25% of a bank's shares and encloses everything but the proof from the misdemeanour record. The decision makes it a part of the application, so the Agency may demand it; the misdemeanour law
gives nobody that right. The decision is a bylaw, so the collision is not settled. -/
theorem conflict : GenuineConflict mayDemand (noDemand True) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Applicant.noConfusion h, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      .demandsProof, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The Agency can honour both by not demanding the proof. -/
theorem both_can_be_met : ∃ h : Handling, h ≠ .demandsProof := ⟨.doesNotDemand, fun h => Handling.noConfusion h⟩

/-- The reading not taken: čl. 228 st. 5 binds only the bodies in misdemeanour proceedings. -/
theorem no_conflict_if_only_proceedings : ¬ GenuineConflict mayDemand (noDemand False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- The reading not taken: the banking law's delegation is an exception of čl. 228 st. 5 for these applications. -/
def noDemandButDelegated : Norm Application Handling :=
  { noDemand True with exceptions := [{ source := delegationSource, holds := fun s => s.overThreshold = true }] }

theorem no_conflict_if_delegation_is_exception : ¬ GenuineConflict mayDemand noDemandButDelegated :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_singleton.2 rfl) ha.1.2.1

/-- Foreigners and legal persons: čl. 228 st. 5 does not govern. -/
theorem no_collision_other_applicants (s : Application) (h : s.applicant ≠ .citizen) : ¬ Collide mayDemand (noDemand True) s :=
  fun ⟨_, hb, _⟩ => h hb.1.2

end BihLaw.Findings.Bih3876
