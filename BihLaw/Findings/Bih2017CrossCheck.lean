import BihLaw.Defeasible

/-!
# BIH-2017, cross-check (MH-1785)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

May the Federal Ministry of Labour and Social Policy supervise how an authorised organisation trains workers or assesses
risks? The rulebook says it does; the law on administrative bodies asks for a law, and the law on safety at work gives
the Ministry supervision of inspections of equipment only.
-/

namespace BihLaw.Findings.Bih2017CrossCheck

/-- The expert tasks (law čl. 64 st. 1; rulebook čl. 4), by their letters. -/
inductive Task where
  /-- a) inspections of harmful agents and microclimate in premises -/
  | harmfulAgents
  /-- b) inspections of means of work, protective equipment and installations -/
  | equipment
  /-- c) 'osposobljavanje radnika za siguran rad' -/
  | training
  /-- d) 'procjenu rizika' -/
  | riskAssessment
  deriving DecidableEq

/-- An organisation and the part of its work in question. -/
structure Work where
  /-- 'pravno lice': a company or an institution -/
  legalPerson : Bool
  /-- 'koje su dobile dozvolu' -/
  licensed : Bool
  task : Task
  /-- a law entrusted the organisation with public powers for this task (35/05, čl. 26 st. 2); čl. 29 then authorises
  the supervision -/
  publicPowers : Bool
  /-- another law gives the Ministry the supervision of this work -/
  otherLawAuthorises : Bool

/-- Whether the Ministry supervises the lawfulness of that work. -/
structure Conduct where
  supervises : Bool

def rulebook22 : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article := "čl. 22" }

def administration102 : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article := "čl. 102 st. 1" }

/-- Rulebook čl. 22: 'Nadzor nad zakonitošću rada ovlaštenih organizacija koje su dobile dozvolu iz člana 4. ovog
pravilnika, u dijelu koji se odnosi na obavljanje stručnih poslova iz oblasti zaštite na radu, vrši Ministarstvo.' All
four tasks of čl. 4. -/
def ministrySupervisesAll : Norm Work Conduct :=
  { source := rulebook22
    enacted := 20210325
    scope := fun s => s.licensed = true
    deontic := .permission fun _ c => c.supervises = true }

/-- Zakon o zaštiti na radu čl. 68: 'Nadzor … u dijelu koji se odnosi na obavljanje periodičnih pregleda i ispitivanja
sredstava za rad i sredstava i opreme lične zaštite, vrši ministarstvo.' Read widely here: the inspections of premises are
counted in, since premises are 'sredstva za rad' (čl. 3 st. 1 tač. e). Training and risk assessment are not
inspections. -/
def SafetyLawAuthorises (s : Work) : Prop :=
  s.licensed = true ∧ (s.task = .equipment ∨ s.task = .harmfulAgents)

/-- 'kada su za to ovlašteni zakonom'. -/
def AuthorisedByLaw (s : Work) : Prop :=
  SafetyLawAuthorises s ∨ s.publicPowers = true ∨ s.otherLawAuthorises = true

/-- 35/05 čl. 102 st. 1: 'Organi uprave … imaju prema pravnim licima ovlaštenja i obaveze predviđene zakonom …, a
naročito u pogledu vršenja prava nadzora nad zakonitošću rada tih pravnih lica kada su za to ovlašteni zakonom'. Without
such a law the body may not supervise (also čl. 4 st. 2, 'u granicama ovlaštenja', and čl. 5 st. 1, competence 'utvrđuje
se zakonom'). The 'propis gradskog i općinskog vijeća' concerns municipal bodies, not the Ministry. -/
def supervisionNeedsLaw : Norm Work Conduct :=
  { source := administration102
    enacted := 20050628
    scope := fun s => s.legalPerson = true
    deontic := .duty fun s c => c.supervises = true → AuthorisedByLaw s }

/-- A licensed company trains an employer's workers for safe work. That is no public power: an employer may do it with
its own staff (law on safety at work čl. 49 st. 2, 3). `otherLawAuthorises := false` is a fact about the legal order the
module does not prove. -/
def trainingCompany : Work :=
  { legalPerson := true, licensed := true, task := .training, publicPowers := false, otherLawAuthorises := false }

/-- The rulebook lets the Ministry supervise the training; no law does. -/
theorem conflict : GenuineConflict ministrySupervisesAll supervisionNeedsLaw := by
  refine ⟨trainingCompany, ⟨?_, ?_, ⟨true⟩, rfl, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl rfl
  · exact Norm.applies_of_no_exceptions rfl rfl
  · intro h
    have h' : AuthorisedByLaw trainingCompany := h rfl
    simp [AuthorisedByLaw, SafetyLawAuthorises, trainingCompany] at h'
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- For inspections of equipment the law itself authorises the Ministry: nothing collides. -/
theorem no_collision_for_equipment (s : Work) (h : s.task = .equipment) :
    ¬ Collide ministrySupervisesAll supervisionNeedsLaw s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => .inl ⟨ha.1, .inl h⟩

/-- Nor where another law authorises it: the finding rests on there being none. -/
theorem no_collision_if_other_law (s : Work) (h : s.otherLawAuthorises = true) :
    ¬ Collide ministrySupervisesAll supervisionNeedsLaw s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => .inr (.inr h)

end BihLaw.Findings.Bih2017CrossCheck
