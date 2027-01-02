import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3975, cross-check (MH-3716)

Second formalization, written without reading `BihLaw.Findings.Bih3975` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/articles.jsonl` (the law) and
`corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje/articles.jsonl`
(the standards; the original with its three amending acts applied by hand, as its `meta.json` says).

**The law, čl. 41 st. 5.** "Javna predškolska ustanova može imati koordinatora u skladu sa uvjetima stručne spreme koji
odgovaraju VI ili VII stepenu stručne spreme, odnosno I, II ili III stepenu bolonjskog visokog obrazovnog procesa predškolskog
ili nastavničkog smjera uz prethodno pribavljenu saglasnost ministra zavisno od broja odgojnih grupa, broja objekata te
područnih ili izmještenih jedinica".

**The standards, čl. XII st. 2.** "Stručna sprema koordinatora: a) Završen prvi ciklus visokog obrazovanja ili ekvivalent,
usmjerenje predškolski odgoj i obrazovanje, pedagog, psiholog, pedagog-psiholog. b) Završeno više obrazovanje, usmjerenje
predškolski odgoj i obrazovanje." St. 9: one coordinator on ten groups, or where the institution has several buildings.

**The open point.** Whether the law fixes who may be coordinator, or only a frame the standards may narrow
(`no_collision_if_frame`). For the first: čl. 41 st. 6 lists what the standards regulate for the coordinator (rights and duties,
deployment, job description, norms, working hours) and leaves the qualification out, while for other posts the law sends the
qualification to the standards in words (čl. 41 st. 4, 48 st. 1, 49 st. 2, 73 st. 1). For the second: čl. 5 st. 2 counts "kvalifikacija
zaposlenih" among what the standards measure, and čl. 42 st. 1 c speaks of a degree "utvrđen ovim Zakonom ili Pedagoškim
standardima". The pair also collides the other way, where narrowing is no answer: the standards take a psychologist, whose
degree is of neither branch the law names (`conflict_psychologist`; it rests on psychology not being a 'nastavnički smjer').

**Čl. 96 st. 2 of the law.** "Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona
primjenjivat će se postojeći Pedagoški standardi i normativi za predškolski odgoj i obrazovanje („Službeni
glasnik Unsko-sanskog kantona“, broj: 27/18, 31/21, 26/22 i 25/25)." It keeps the standards applicable after the
law under which they were adopted ended, so both norms are in force together. It does not say that they
prevail over the law's own articles, so the law's norm has no `yields`. That is a reading: if the law stepped back
behind the standards until new ones are made, the pair would be settled (`settled_if_law_steps_back`).
No dates are given: *posterior* does not reach across ranks.
-/

namespace BihLaw.Findings.Bih3975CrossCheck

open BihLaw

def lawAct : String := "Zakon o predškolskom odgoju i obrazovanju"

def standardsAct : String := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje"

def lawSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := lawAct,
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := "čl. 41 st. 5" }

def standardsSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := standardsAct,
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25", article := "čl. XII st. 2 tač. a, b" }

inductive Level where
  | secondary
  /-- VI degree, 'više obrazovanje' -/
  | higher
  /-- VII degree, or the first, second or third Bologna cycle -/
  | university
  deriving DecidableEq

inductive Branch where
  | preschool
  /-- 'nastavnički smjer', e.g. class teaching -/
  | teaching
  | pedagogue
  | psychologist
  | pedagoguePsychologist
  | other
  deriving DecidableEq

/-- A preschool institution that wants a coordinator.

* `isPublic`: a public one (the law's paragraph speaks only of these);
* `ministerConsent`: the minister gave prior consent;
* `groups`, `severalBuildings`: what the number of coordinators depends on. -/
structure Situation where
  isPublic : Bool
  ministerConsent : Bool
  groups : Nat
  severalBuildings : Bool

/-- The person taken as coordinator; `general`: the general conditions of čl. 42 are met. -/
structure Conduct where
  level : Level
  branch : Branch
  general : Bool

/-- The institution may have a coordinator at all: a public one, the minister's consent (law čl. 41 st. 5), ten groups or
several buildings (standards čl. XII st. 9). Put in both norms alike. -/
def mayHaveCoordinator (s : Situation) : Prop :=
  s.isPublic = true ∧ s.ministerConsent = true ∧ (10 ≤ s.groups ∨ s.severalBuildings = true)

/-- The law's qualification: VI or VII degree, "predškolskog ili nastavničkog smjera". -/
def lawQualified (c : Conduct) : Prop :=
  (c.level = .higher ∨ c.level = .university) ∧ (c.branch = .preschool ∨ c.branch = .teaching) ∧ c.general = true

/-- The standards' qualification: tač. a or tač. b. -/
def standardsQualified (c : Conduct) : Prop :=
  ((c.level = .university ∧ (c.branch = .preschool ∨ c.branch = .pedagogue ∨ c.branch = .psychologist ∨
      c.branch = .pedagoguePsychologist)) ∨
    (c.level = .higher ∧ c.branch = .preschool)) ∧ c.general = true

/-- Law čl. 41 st. 5: the public institution "može imati koordinatora" with the qualification it names. -/
def lawNorm : Norm Situation Conduct :=
  { source := lawSource, scope := mayHaveCoordinator, deontic := .permission fun _ c => lawQualified c }

/-- Standards čl. XII st. 2: only a person with the qualification of tač. a or b. -/
def standardsNorm : Norm Situation Conduct :=
  { source := standardsSource, scope := mayHaveCoordinator, deontic := .duty fun _ c => standardsQualified c }

/-- A public preschool institution with twelve groups and the minister's consent. The person in question has a university
degree in class teaching. -/
def witness : Situation := { isPublic := true, ministerConsent := true, groups := 12, severalBuildings := false }

theorem witness_scope : mayHaveCoordinator witness := ⟨rfl, rfl, Or.inl (by decide)⟩

theorem collide : Collide lawNorm standardsNorm witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl witness_scope, Norm.applies_of_no_exceptions rfl witness_scope,
    ⟨.university, .teaching, true⟩, ⟨Or.inr rfl, Or.inr rfl, rfl⟩, ?_⟩
  intro h
  have h' : standardsQualified ⟨.university, .teaching, true⟩ := h
  simp [standardsQualified] at h'

/-- The law lets a graduate of class teaching be coordinator; the standards do not. -/

theorem conflict : GenuineConflict lawNorm standardsNorm :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior* says which norm to apply: the law. It does not settle the pair. -/
theorem law_prevails : Prevails lawNorm standardsNorm witness :=
  (superior_beats_posterior (a := lawNorm) (b := standardsNorm) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: the law's norm read as stepping back behind the standards čl. 96 st. 2 keeps applicable. -/
def lawNormSteppingBack : Norm Situation Conduct :=
  { lawNorm with yields := fun src => src.act = standardsAct }

/-- Control: on that reading the standards prevail by an express clause and nothing is left to certify. -/
theorem settled_if_law_steps_back : Settled standardsNorm lawNormSteppingBack := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- The law's paragraph as a limit: only a person with the qualification it names. -/
def lawNormLimit : Norm Situation Conduct :=
  { lawNorm with deontic := .duty fun _ c => lawQualified c }

/-- Control: read as a frame the standards may narrow, a graduate of preschool education keeps both. -/
theorem no_collision_if_frame : ¬ GenuineConflict lawNormLimit standardsNorm := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨.university, .preschool, true⟩
    ⟨⟨Or.inr rfl, Or.inl rfl, rfl⟩, ⟨Or.inl ⟨rfl, Or.inl rfl⟩, rfl⟩⟩

/-- The standards read as letting the institution take whoever they name. -/
def standardsNormPermission : Norm Situation Conduct :=
  { standardsNorm with deontic := .permission fun _ c => standardsQualified c }

/-- The other direction: the standards let a psychologist be coordinator, the law does not. -/
theorem conflict_psychologist : GenuineConflict standardsNormPermission lawNormLimit := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_scope,
    Norm.applies_of_no_exceptions rfl witness_scope, ⟨.university, .psychologist, true⟩,
    ⟨Or.inl ⟨rfl, Or.inr (Or.inr (Or.inl rfl))⟩, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  have h' : lawQualified ⟨.university, .psychologist, true⟩ := h
  simp [lawQualified] at h'

end BihLaw.Findings.Bih3975CrossCheck
