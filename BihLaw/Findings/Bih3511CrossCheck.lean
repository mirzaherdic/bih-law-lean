import BihLaw.Defeasible

/-!
# BIH-3511, second formalization (MH-2512)

Written from the claim and the articles alone. The Constitution of Bosansko-podrinjski kanton names the High Judicial and Prosecutorial
Council **of the Federation** as the body that chooses, appoints, disciplines and dismisses the judges of the cantonal court (čl. 45
st. 1) and of the municipal courts (čl. 57 st. 3). The state law on the Council čl. 17 tač. 1 gives the appointment of judges to all
courts, the cantonal and municipal ones by name, to the Council **of Bosnia and Herzegovina**, and čl. IV.C.4 st. 4 of the Constitution
of the Federation gives that Council the appointment, discipline and dismissal of judges in the Federation.

Two points the reader has to weigh:

* **Succession.** The state law abolished the Council of the Federation on 1. 6. 2004 (čl. 91 st. 1) and made the new Council the legal
  successor of the abolished ones (st. 2). If the name in the canton's Constitution is read as naming the successor, nothing collides:
  `no_conflict_by_succession`. The words of čl. 45 and 57 name the abolished body, no clause of the canton's Constitution carries
  the name over, and čl. 93 of the state law speaks only of laws ("Zakoni ili zakonske odredbe").
* The Constitution of the Federation itself still names the Council of the Federation in čl. V.11 st. 2 and VI.7 st. 3 beside
  čl. IV.C.4 st. 4. So the main theorem is on the state law; the pair with čl. IV.C.4 is proved beside it.
-/

namespace BihLaw.Findings.Bih3511CrossCheck

inductive Court where
  | municipal
  | cantonal
  /-- The constitutional court of an entity, which čl. 17 tač. 1 and čl. IV.C.4 st. 4 leave out. -/
  | entityConstitutional
  | other
  deriving Repr, DecidableEq

inductive Decision where
  | appointment
  | discipline
  | dismissal
  deriving Repr, DecidableEq

/-- A decision on a judge (or a president of a court) in the Federation is to be taken. -/
structure Situation where
  court : Court
  /-- The court is one of Bosansko-podrinjski kanton. -/
  inCanton : Bool
  decision : Decision
  /-- The day of the decision (`YYYYMMDD`). -/
  day : Nat
  deriving Repr, DecidableEq

/-- The body that takes the decision. -/
inductive Body where
  | councilOfFederation
  | councilOfBiH
  | other
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution, act := "Ustav Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04"
    article := "čl. 45 st. 1; čl. 57 st. 3" }

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
    article := "čl. 17 tač. 1; čl. 91 st. 1" }

def federationSource : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := "čl. IV.C.4 st. 4" }

/-- Čl. 45 st. 1: "Sudije Kantonalnog suda, uključujući i predsjednika suda, odabira, imenuje, provodi disciplinski postupak i smjenjuje
Visoko sudsko i tužilačko vijeće Federacije u skladu sa Zakonom." Čl. 57 st. 3 says the same of "Sudije općinskih sudova, uključujući i
predsjednike sudova". "U skladu sa Zakonom" says how the named body decides, not that a law may name another one: no `yields`. -/
def councilNamedByCanton : Norm Situation Body :=
  { source := cantonSource
    scope := fun s => s.inCanton = true ∧ (s.court = .cantonal ∨ s.court = .municipal)
    deontic := .duty fun _ b => b = .councilOfFederation }

/-- Čl. 17 tač. 1: the Council (čl. 1: "Visoko sudsko i tužilačko vijeće … samostalan organ Bosne i Hercegovine") "imenuje sudije,
uključujući predsjednike sudova, … u sve sudove na državnom, entitetskom, kantonalnom, okružnom, osnovnom i općinskom nivou u Bosni i
Hercegovini, …, sa izuzetkom ustavnih sudova entitetâ". In force from 1. 6. 2004 (čl. 95). -/
def appointedByStateCouncil : Norm Situation Body :=
  { source := stateSource
    enacted := 20040601
    scope := fun s => s.decision = .appointment ∧ s.court ≠ .entityConstitutional ∧ 20040601 ≤ s.day
    deontic := .duty fun _ b => b = .councilOfBiH }

/-- Čl. IV.C.4 st. 4: "Nadležnosti Visokog sudskog i tužilačkog vijeća [Bosne i Hercegovine], između ostalog, uključuju imenovanje,
vođenje disciplinskog postupka protiv i smjenjivanja sudija, osim sudija Ustavnog suda Federacije". The day is that of the state law
that set the Council up; the paragraph has these words from Amendment CIII (20/04). Čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim
ustavom", hence `outranks`. -/
def councilNamedByFederation : Norm Situation Body :=
  { source := federationSource
    scope := fun s => s.court ≠ .entityConstitutional ∧ 20040601 ≤ s.day
    outranks := fun src => src.act = cantonSource.act
    deontic := .duty fun _ b => b = .councilOfBiH }

/-- A judge is to be appointed to the municipal court in Goražde in 2020. -/
def witness : Situation := { court := .municipal, inCanton := true, decision := .appointment, day := 20200101 }

theorem bodies_differ (b : Body) : ¬ (b = .councilOfFederation ∧ b = .councilOfBiH) := by
  rintro ⟨h₁, h₂⟩
  rw [h₁] at h₂; cases h₂

/-- **BIH-3511.** For the judge of the witness situation the canton's Constitution asks that the Council of the Federation appoint, the
state law that the Council of BiH does. They are two bodies, of two legal orders; the first was abolished in 2004. -/
theorem conflict : GenuineConflict councilNamedByCanton appointedByStateCouncil :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
      Norm.applies_of_no_exceptions rfl (by simp [appointedByStateCouncil, witness]), bodies_differ⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a judge of the cantonal court. -/
theorem conflict_cantonal_court :
    GenuineConflictAt councilNamedByCanton appointedByStateCouncil { witness with court := .cantonal } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl (by simp [appointedByStateCouncil, witness]), bodies_differ⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. IV.C.4 st. 4 of the Federation's Constitution collides too, for each of the three decisions, dismissal among them. -/
theorem conflict_federation (d : Decision) :
    GenuineConflictAt councilNamedByCanton councilNamedByFederation { witness with decision := d } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
      Norm.applies_of_no_exceptions rfl (by simp [councilNamedByFederation, witness]), bodies_differ⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- There the Federation's Constitution is the norm to apply. -/
theorem federation_first : PrevailsBy .superior councilNamedByFederation councilNamedByCanton :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

/-- The canton's norm on the other reading: "Visoko sudsko i tužilačko vijeće Federacije" names, from 1. 6. 2004, the legal successor
(state law čl. 91 st. 2: "Vijeće je pravni sljednik bivših Visokih sudskih i tužilačkih vijeća"). -/
def councilOrSuccessor : Norm Situation Body :=
  { councilNamedByCanton with
    deontic := .duty fun s b => b = if 20040601 ≤ s.day then .councilOfBiH else .councilOfFederation }

/-- Control: on that reading nothing collides, in no situation. -/
theorem no_conflict_by_succession : ¬ GenuineConflict councilOrSuccessor appointedByStateCouncil := by
  rintro ⟨s, ⟨_, hb, hc⟩, _⟩
  exact hc .councilOfBiH ⟨(if_pos hb.1.2.2).symm, rfl⟩

/-- Control: before the state law was in force nothing collides with it. -/
theorem no_conflict_before (s : Situation) (h : s.day < 20040601) :
    ¬ GenuineConflictAt councilNamedByCanton appointedByStateCouncil s :=
  fun hg => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hg.1.2.1.1.2.2)

end BihLaw.Findings.Bih3511CrossCheck
