import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1480: taking over a civil servant from another cantonal body into the SBK Ministry of Internal Affairs (SBK Zakon o unutarnjim poslovima čl. 56 vs FBiH Zakon o državnoj službi čl. 22b, taken over by SBK 7/11)

Rejected in MH-1048: a take-over founds no new employment, so čl. 56 does not reach it.

SBK Zakon o unutarnjim poslovima (ZUP) čl. 56: 'Radni odnos u Ministarstvu ne može se zasnivati bez javnog oglasa.'

FBiH Zakon o državnoj službi (ZDS), the canton's own law by SBK 7/11 čl. 1, applied in its bodies by čl. 2:
* čl. 22b: 'Organ državne službe može sporazumno sa drugim organom državne službe istog nivoa vlasti i uz saglasnost ili pisani zahtjev
  državnog službenika preuzeti državnog službenika sa iste ili slične pozicije'.
* čl. 3 st. 2: 'Zapošljavanje u organima državne službe provodi se samo na osnovu javnog konkursa'.
* čl. 18 st. 1 tač. a: a civil servant has the right 'na stalni radni odnos do sticanja uvjeta za penziju, osim ako ovim zakonom nije
  drugačije utvrđeno'. Čl. 51 lists when employment 'u organu državne službe' ends; a take-over is not in the list.

Why the employment goes on. The employment of the person taken over does not end in the first body: čl. 51 has no such case, and tač. a
('dobrovoljnim istupanjem iz državne službe') is leaving the service, not moving within it. An employment that has not ended is not
founded again. The law itself shows it: it lets nobody be employed without a competition (čl. 3 st. 2) and allows take-overs without
one (čl. 22b, 24 st. 1), which fits only if a take-over is no employing. ZUP čl. 56 states the same principle as čl. 3 st. 2
and is read in the same way. The new decision ('rješenje o postavljenju', čl. 22b) sets the post, not a new employment.

The other reading: the person had no employment 'u Ministarstvu' before. BIH-1164 took it for employees (namještenici), whose law
itself calls the step 'prijem u radni odnos' (čl. 22 st. 3); the ZDS has no such words. On that reading the pair would be a genuine
conflict (`genuine_if_new_employment`), since the two priority clauses point opposite ways (ZUP čl. 55, ZDS čl. 47; see BIH-1481).
-/

namespace BihLaw.Findings.Bih1480

open BihLaw

/-- How a person comes to a post. -/
inductive Origin where
  /-- A civil servant of another civil service body of the same level of government, on the same or a similar position. -/
  | sameLevelSimilarPost
  /-- A civil servant of another body otherwise. -/
  | otherCivilServant
  /-- A person outside the civil service. -/
  | outside
  deriving DecidableEq, Repr

/-- Filling a post in a cantonal civil service body. -/
structure Filling where
  /-- The post is in the Ministry of Internal Affairs. -/
  inMinistry : Bool
  /-- A vacant post of a civil servant (ZDS čl. 22), not of a police officer (čl. 5 st. 6) or an employee. -/
  vacantCivilServicePost : Bool
  origin : Origin
  /-- Both bodies agree in writing (ZDS čl. 22b). -/
  agreement : Bool
  /-- 'uz saglasnost ili pisani zahtjev državnog službenika' -/
  consent : Bool
  /-- A managing post of čl. 6 st. 1 tač. a. -/
  managingPost : Bool
  /-- For a managing post: a servant of tač. 2, 4 or 5 on an identical position. -/
  identicalManagingPosition : Bool
  deriving DecidableEq, Repr

/-- The step by which the person gets the post. -/
inductive Step where
  | takeOver
  /-- A new employment. -/
  | employment
  | none
  deriving DecidableEq, Repr

structure Decision where
  step : Step
  /-- A public advertisement (or competition) preceded. -/
  advertised : Bool
  deriving DecidableEq, Repr

/-- Two readings of 'radni odnos u Ministarstvu … zasnivati'. -/
inductive Reading where
  /-- Beginning an employment; a take-over continues one. Taken here. -/
  | newEmployment
  /-- Any first employment with this Ministry, a take-over included. Not taken. -/
  | anyEntry
  deriving DecidableEq, Repr

/-- The step founds an employment in the sense of ZUP čl. 56. -/
def Founds : Reading → Step → Prop
  | _, .employment => True
  | r, .takeOver => r = .anyEntry
  | _, .none => False

def zupAct : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"
def zdsAct : String := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine"

/-- ZUP čl. 56 (quoted above).

Conditions encoded: a post in the Ministry; the text sets no other. Compliant: no employment is founded without a public advertisement.
`overrides`: čl. 55, 'Zakoni, drugi propisi i opći akti kojima su uređeni radni odnosi … za djelatnike u tijelima uprave Kantona,
primjenjuju se i za djelatnike Ministarstva, ako zakonom nije drugačije propisano.' -/
def advertisement (r : Reading) : Norm Filling Decision :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := zupAct,
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article := "čl. 56" }
    enacted := 19970314
    scope := fun f => f.inMinistry = true
    overrides := fun src => src.act = zdsAct
    deontic := .duty fun _ d => Founds r d.step → d.advertised = true }

/-- ZDS čl. 22 and 22b, as cantonal law (7/11 čl. 1, 2).

Conditions encoded: a vacant civil service post; a civil servant of another body of the same level, from the same or a similar position;
for a managing post, from an identical one of tač. 2, 4 or 5; agreement of both bodies; the servant's consent or request. Allows: the take-over, with no
advertisement. `overrides`: čl. 47, 'Na državnog službenika primjenjuje se Zakon o radu, ostali zakoni i kolektivni ugovori kojima se
uređuju prava i obaveze iz radnih odnosa, osim ako ovim zakonom nije drugačije utvrđeno.' -/
def takeOver : Norm Filling Decision :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := zdsAct,
        gazette := "Službene novine Srednjobosanskog kantona 7/11", article := "čl. 1 (ZDS čl. 22, 22b)" }
    enacted := 20110702
    scope := fun f => f.vacantCivilServicePost = true ∧ f.origin = .sameLevelSimilarPost ∧ f.agreement = true ∧ f.consent = true ∧
      (f.managingPost = true → f.identicalManagingPosition = true)
    overrides := fun src => src.act = zupAct
    deontic := .permission fun _ d => d.step = .takeOver ∧ d.advertised = false }

/-- A take-over founds no employment, so what čl. 22b allows never breaks čl. 56. -/
theorem no_collision (f : Filling) : ¬ Collide takeOver (advertisement .newEmployment) f := by
  intro ⟨_, _, d, ⟨hs, _⟩, hn⟩
  refine hn fun hf => ?_
  rw [hs] at hf
  exact Reading.noConfusion hf

/-- The rejection of BIH-1480. -/
theorem not_genuine : ¬ GenuineConflict takeOver (advertisement .newEmployment) :=
  fun ⟨f, h⟩ => no_collision f h.1

/-- The candidate's witness: an expert associate of another cantonal ministry moves to the same post in the Ministry of Internal
Affairs at their own request, both heads agreeing. -/
def witness : Filling :=
  { inMinistry := true, vacantCivilServicePost := true, origin := .sameLevelSimilarPost, agreement := true, consent := true,
    managingPost := false, identicalManagingPosition := false }

/-- Both provisions govern the witness (the rejection is not vacuous). -/
theorem both_apply (r : Reading) : takeOver.applies witness ∧ (advertisement r).applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, fun h => Bool.noConfusion h⟩, Norm.applies_of_no_exceptions rfl rfl⟩

/-- Čl. 56 keeps its effect: a new employment without an advertisement breaks it on either reading. -/
theorem new_employment_needs_advertisement (r : Reading) :
    ¬ (Founds r .employment → (Decision.mk .employment false).advertised = true) :=
  fun h => Bool.noConfusion (h True.intro)

/-- On the reading not taken the pair is a genuine conflict: each law puts itself first (ZUP čl. 55, ZDS čl. 47). -/
theorem genuine_if_new_employment : GenuineConflict takeOver (advertisement .anyEntry) :=
  ⟨witness, ⟨(both_apply .anyEntry).1, (both_apply .anyEntry).2, ⟨.takeOver, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

end BihLaw.Findings.Bih1480
