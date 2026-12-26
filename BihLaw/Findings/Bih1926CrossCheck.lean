import BihLaw.Defeasible

/-!
# BIH-1926, second formalization (MH-1743): who forms a registry for several bodies

Written without sight of the first module. Read in `corpus/`: the federal Pravilnik o kancelarijskom poslovanju (96/19, 91/23), čl. 1–4, 10; the cantonal
Pravilnik (1/21), čl. 1–8; the two laws on the organisation of the administration.

**Both rulebooks bind the same bodies.** The federal one is made under čl. 153 of the federal Zakon o organizaciji organa uprave (35/05), which
names cantonal, municipal and city bodies, and čl. 145 st. 3 of that law orders office work to be kept as that rulebook lays down. The cantonal
one is made under čl. 131 st. 4 of the canton's law (9/06, 6/20) and has no clause that gives way to federal rules or claims priority. Two legal
orders, so neither *lex posterior* nor *lex specialis* orders them.
-/

namespace BihLaw.Findings.Bih1926CrossCheck

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23"
    article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := article }

inductive Level where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq

inductive Kind where
  /-- organ uprave; in a city or municipality, služba za upravu -/
  | administration
  /-- upravna organizacija -/
  | organisation
  /-- public enterprises, persons with public powers, institutions, … -/
  | other
  deriving DecidableEq

/-- Two or more bodies of one kind, level and unit (one canton, city or municipality) whose office work is to be arranged. A group of bodies of
different levels is left out: federal čl. 10 st. 2 names nobody for it. -/
structure Group where
  inCanton : Bool
  level : Level
  kind : Kind

inductive Authority where
  | federalGovernment
  | cantonalGovernment
  | mayorOfCity
  | mayorOfMunicipality
  deriving DecidableEq

/-- How the office work is arranged. -/
structure Arrangement where
  /-- one registry does it for all bodies of the group -/
  oneRegistry : Bool
  /-- who, if anyone, has decided to form that registry -/
  decidedBy : Option Authority
  /-- the heads of the bodies have agreed on it in writing -/
  headsAgreed : Bool

/-- Čl. 10 st. 2: who decides. -/
def competent : Level → Authority
  | .federal => .federalGovernment
  | .cantonal => .cantonalGovernment
  | .city => .mayorOfCity
  | .municipal => .mayorOfMunicipality

/-- Čl. 10 st. 1: office work "vrši se u pisarnici, kao njegovoj organizacijskoj jedinici ili radnom mjestu ili u okviru zajedničke pisarnice za
sve … ili pojedine kantonalne organe uprave i upravne organizacije, a u gradu odnosno općini - za sve ili pojedine gradske, odnosno općinske
službe za upravu". St. 2: "O formiranju zajedničke pisarnice iz stava (1) ovog člana odlučuje: … b) za kantonalne organe uprave i upravne
organizacije - vlada kantona, c) za gradske, odnosno općinske službe za upravu - gradonačelnik, odnosno općinski načelnik."
St. 1 knows two ways only, an own registry or a common one. A registry of one body that works for another is not the other's own, so it is a
common one and needs the decision of st. 2 (were it not, st. 1 would exclude it altogether). City and municipal administrative organisations
are not in st. 1 and stay outside. -/
def decisionNeeded : Norm Group Arrangement :=
  { source := federal "čl. 10 st. 2"
    enacted := 20191228
    scope := fun s => s.kind = .administration ∨ (s.kind = .organisation ∧ (s.level = .federal ∨ s.level = .cantonal))
    deontic := .duty fun s c => c.oneRegistry = true → c.decidedBy = some (competent s.level) }

/-- Čl. 7 st. 4: "Pisarnica jednog obveznika vođenja uredskog poslovanja može obavljati uredske poslove i za jednog ili više drugih obveznika
vođenja uredskog poslovanja, ako se rukovoditelji u pisanom obliku o tome dogovore." The written agreement is the only condition; the bodies
are those of čl. 1 (cantonal, city and municipal, also each city and municipal service). -/
def agreementSuffices : Norm Group Arrangement :=
  { source := cantonal "čl. 7 st. 4"
    enacted := 20210214
    scope := fun s => s.inCanton = true ∧ s.level ≠ .federal
    deontic := .permission fun _ c => c.oneRegistry = true ∧ c.headsAgreed = true }

/-- One registry on the heads' written agreement, with no decision of a government or mayor. -/
def byAgreement : Arrangement := { oneRegistry := true, decidedBy := none, headsAgreed := true }

/-- The collision for every group both norms govern. -/
theorem collide_of (s : Group) (hd : decisionNeeded.scope s) (ha : agreementSuffices.scope s) :
    Collide agreementSuffices decisionNeeded s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hd, byAgreement, ⟨rfl, rfl⟩, fun h => by cases h rfl⟩

theorem unsettled : ¬ Settled agreementSuffices decisionNeeded ∧ ¬ Settled decisionNeeded agreementSuffices :=
  unsettled_of_order_ne (by simp [agreementSuffices, decisionNeeded, cantonal, federal]) (fun h => h) (fun h => h)

/-- **The heads' agreement against the decision of the government.** Two ministries of the canton agree in writing that the registry of one does
the office work of both; the government of the canton has decided nothing (federal tač. b). -/
theorem conflict : GenuineConflict agreementSuffices decisionNeeded :=
  ⟨⟨true, .cantonal, .administration⟩, collide_of _ (Or.inl rfl) ⟨rfl, by decide⟩, unsettled⟩

/-- The same for two services of one municipality, without a decision of the mayor (tač. c). -/
theorem conflict_municipal : GenuineConflict agreementSuffices decisionNeeded :=
  ⟨⟨true, .municipal, .administration⟩, collide_of _ (Or.inl rfl) ⟨rfl, by decide⟩, unsettled⟩

/-! ## Controls -/

/-- An agreement that the competent government or mayor also decides on honours both. -/
theorem both_honoured_with_decision (s : Group) :
    ∃ c : Arrangement, (c.oneRegistry = true ∧ c.headsAgreed = true) ∧
      (c.oneRegistry = true → c.decidedBy = some (competent s.level)) :=
  ⟨⟨true, some (competent s.level), true⟩, ⟨rfl, rfl⟩, fun _ => rfl⟩

/-- Nothing collides for public enterprises and other persons: federal čl. 10 st. 2 names nobody for them. -/
theorem none_for_others (s : Group) (hs : s.kind = .other) : ¬ Collide agreementSuffices decisionNeeded s := by
  intro h
  rcases h.2.1.1 with h | h
  · rw [hs] at h; cases h
  · rw [hs] at h; cases h.1

end BihLaw.Findings.Bih1926CrossCheck
