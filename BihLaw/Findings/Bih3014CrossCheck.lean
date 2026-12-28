import BihLaw.Defeasible

/-!
# BIH-3014, cross-check (MH-2743): a cantonal civil service agency founded by the Government

Written from the articles, before the first module was opened.

* Zakon o državnoj službi u Kantonu Sarajevo (31/16, 45/19, 6/25) čl. 67 st. 2: 'Vlada svojim aktom može osnovati kantonalnu agenciju za državnu službu.'
  (`Vlada` is the Government of the Canton, čl. 3 st. 3.) St. 1 entrusts the recruitment and training of civil servants to the Federation's agency.
* Ustav Kantona Sarajevo čl. 30 st. 2: 'Zakonom Kantona, sukladno načelima i principima organizacije uprave, utvrđuje se ukupna organizacija kantonalne uprave.'
* FBiH Zakon o organizaciji organa uprave (35/05) čl. 46 st. 1: 'Kantonalni organi uprave i kantonalne upravne organizacije osnivaju se i ukidaju i njihov djelokrug
  utvrđuje kantonalnim zakonom o organizaciji i djelokrugu kantonalnih organa uprave i upravnih organizacija, u skladu sa ovim Zakonom i kantonalnim zakonom.'
  Čl. 47 st. 2: 'Kantonalne upravne organizacije su: kantonalni zavodi, kantonalne direkcije i kantonalne agencije.' The law binds 'na svim nivoima vlasti u
  Federaciji' (čl. 1).

**Readings.**

* The agency of čl. 67 st. 2 is part of the cantonal administration and a 'kantonalna agencija' of čl. 47 st. 2: it has that name, and the tasks it would have are
  those of st. 1, which include decisions in the administrative procedure (čl. 38 st. 5). It is not a service of čl. 54 (35/05), which the cantonal Government
  founds itself for 'stručnih, tehničkih i drugih poslova za potrebe organa uprave'. An inference: `no_federal_conflict_if_service` is the other reading.
* 'Svojim aktom' is an act of the Government and no law; laws are passed by the Assembly (Ustav čl. 18 b). The permission covers founding with nothing but that act.
* Čl. 67 st. 2 stands in a law of the canton, but it neither founds the agency nor lays down its tasks: it leaves that to the Government. If a law that empowers the
  Government were enough for 'zakonom', nothing collides: `no_conflict_if_authorisation_suffices`. The cantonal law on ministries (čl. 1, 2, 22) founds the
  administrative organisations by name and has no such agency.

**Priority.** Against the canton's Constitution the ranks differ, against the federal law the legal orders differ; no clause gives way. Neither pair is settled.
-/

namespace BihLaw.Findings.Bih3014CrossCheck

/-- What is to be founded. -/
inductive Kind where
  /-- A ministry or a cantonal administration (uprava), čl. 47 st. 1. -/
  | organ
  /-- An institute or a directorate, čl. 47 st. 2. -/
  | instituteOrDirectorate
  /-- The cantonal agency for the civil service. -/
  | civilServiceAgency
  /-- Another cantonal agency. -/
  | otherAgency
  /-- A service or other body for the needs of the administration, čl. 54 (35/05). -/
  | service
  deriving DecidableEq

/-- Who is to have it. -/
inductive Level where
  | canton
  | federation
  | municipality
  deriving DecidableEq

structure Case where
  level : Level
  kind : Kind

/-- How it is founded and its tasks are laid down. -/
structure Founding where
  /-- A cantonal law itself founds it and lays down its tasks. -/
  byCantonalLaw : Bool
  /-- A cantonal law empowers the Government to found it. -/
  lawEmpowers : Bool
  /-- The Government passes an act that founds it. -/
  byGovernmentAct : Bool

def civilService : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o državnoj službi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 31/16, 45/19, 6/25", article := "čl. 67 st. 2" }

def constitution : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution
    act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17", article := "čl. 30 st. 2" }

def organisation : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05", article := "čl. 46 st. 1, čl. 47 st. 2" }

/-- Čl. 67 st. 2. Condition: the agency for the civil service of the Canton. Content: the Government may found it by its own act; no law that founds it is asked
for. -/
def governmentMayFound : Norm Case Founding :=
  { source := civilService
    enacted := 20160812
    scope := fun s => s.level = .canton ∧ s.kind = .civilServiceAgency
    deontic := .permission fun _ c => c.byGovernmentAct = true }

/-- Ustav čl. 30 st. 2. Condition: the organisation of the cantonal administration, here every body and organisation of čl. 47 (35/05); the services of čl. 54 are
left out, which favours the law. Content: a law of the Canton lays it down. -/
def constitutionByLaw : Norm Case Founding :=
  { source := constitution
    enacted := 19960311
    scope := fun s => s.level = .canton ∧ s.kind ≠ .service
    deontic := .duty fun _ c => c.byCantonalLaw = true }

/-- 35/05 čl. 46 st. 1 with 47 st. 1 and 2. Condition: a cantonal administrative body or organisation, agencies among them. Content: a cantonal law founds it. -/
def federalByLaw : Norm Case Founding :=
  { source := organisation
    scope := fun s => s.level = .canton ∧ s.kind ≠ .service
    deontic := .duty fun _ c => c.byCantonalLaw = true }

/-- The Canton is to have its own agency for the civil service. -/
def witness : Case := ⟨.canton, .civilServiceAgency⟩

/-- The Government founds it by its act, on čl. 67 st. 2 alone. -/
def actAlone : Founding := ⟨false, true, true⟩

/-- **The conflict with the Constitution of the Canton.** The Government founds a cantonal agency for the civil service by its own act. Čl. 67 st. 2 allows it; čl. 30
st. 2 of the Constitution has the whole organisation of the cantonal administration laid down by a law. -/
theorem conflict : GenuineConflict governmentMayFound constitutionByLaw :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      actAlone, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **The conflict with the federal law.** The same founding, against čl. 46 st. 1 with 47 st. 2: cantonal agencies are founded by a cantonal law. -/
theorem conflict_federal : GenuineConflict governmentMayFound federalByLaw :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      actAlone, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: 'zakonom' if a law that empowers the Government is enough, and the permission as what it is, a power that law gives. -/
def authorisationSuffices (n : Norm Case Founding) : Norm Case Founding :=
  { n with deontic := .duty fun _ c => c.byCantonalLaw = true ∨ c.lawEmpowers = true }

def underTheLaw : Norm Case Founding :=
  { governmentMayFound with deontic := .permission fun _ c => c.byGovernmentAct = true ∧ c.lawEmpowers = true }

theorem no_conflict_if_authorisation_suffices (n : Norm Case Founding) :
    ¬ GenuineConflict underTheLaw (authorisationSuffices n) :=
  fun ⟨_, ⟨_, _, _, h, hn⟩, _⟩ => hn (Or.inr h.2)

/-- The empowered founding still collides on the reading taken. -/
theorem conflict_under_the_law : GenuineConflict underTheLaw constitutionByLaw :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      actAlone, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the agency if it were a service of čl. 54 (35/05), which the cantonal Government founds itself. -/
def federalIfService : Norm Case Founding :=
  { federalByLaw with
    exceptions := [{ source := { organisation with article := "čl. 54 st. 1, st. 2 tač. 2" }, holds := fun s => s.kind = .civilServiceAgency }] }

theorem no_federal_conflict_if_service : ¬ GenuineConflict governmentMayFound federalIfService :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_singleton.2 rfl) ha.1.2

end BihLaw.Findings.Bih3014CrossCheck
