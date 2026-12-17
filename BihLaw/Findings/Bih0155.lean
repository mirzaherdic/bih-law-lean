import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0155 (rejected): 'other' medical devices for children: prescribed by the doctor in the family medicine team only (Pravilnik o medicinskim sredstvima čl. 22 st. 2) vs the chosen paediatrician too (čl. 33 st. 1 tač. 1, čl. 34 st. 2)

Правилник о условима и поступку за обезбјеђивање медицинских средстава (RS; Službeni glasnik Republike Srpske 14/25,
20/25 (ispravka), 28/26; 14/25 with 28/26 applied, not an official consolidated text; čl. 22, 24, 33, 34 unchanged by
28/26). Formalized in MH-448.

čl. 22 st. 1 lists the 'other' devices (gastrointestinal, urogenital and incontinence, respiratory, diabetes,
aesthetic, others); st. 2: 'Медицинска средства из става 1. овог члана осигураном лицу прописује овлашћени доктор у
тиму породичне медицине на основу приједлога специјалиста одговарајуће гране медицине, а у складу са медицинским
индикацијама из Листе.'

čl. 33 st. 1: 'Предлагање и прописивање набавке/поправке медицинског средства наведеног у Листи обавља овлашћени
доктор медицине или доктор стоматологије уговорне здравствене установе, и то: 1) изабрани доктор медицине у тиму
породичне медицине или изабрани доктор медицине специјалиста педијатрије, на основу приједлога доктора медицине
специјалисте одговарајуће гране медицине, …'. čl. 34, written for the gastrointestinal and urogenital devices and
the incontinence sets (st. 1), has the first prescription of a device 'за чије је прописивање овлашћен изабрани
доктор медицине код ког је осигурано лице регистровано у тиму породичне медицине или изабрани доктор медицине
специјалиста педијатрије' made on a specialist's proposal (st. 2), and for a permanent need lets 'изабрани доктор
медицине … у тиму породичне медицине или изабрани доктор медицине специјалиста педијатрије' ask for a new proposal
at the next prescription within 12 months (st. 4). čl. 24 st. 3 has adult nappies prescribed to a child 'уз потврду
изабраног доктора у тиму породичне медицине, односно изабраног доктора медицине специјалисте педијатрије'.

A child reaches primary care through the paediatric team with which it is registered, a team apart from the family
medicine team (ZZO čl. 29 st. 1; Zakon o zdravstvenoj zaštiti čl. 58 st. 2–3).

Two readings of čl. 22 st. 2.
* Literally (`Reading.familyTeamOnly`), only the doctor of a family medicine team prescribes these devices. A child
  registered with a paediatrician then gets them from a doctor it is not registered with, and the paediatrician
  whom čl. 33 st. 1 tač. 1 authorises may not prescribe them (`literal_collides`). It does so in every case čl. 34
  writes for the paediatrician: of the devices prescribed by the chosen doctor on a specialist's proposal, those of
  čl. 34 st. 1 are all devices of čl. 22 st. 1 tač. 1–2, so the paediatrician's part of čl. 34 st. 2 and 4 would
  collide wherever it governs (`literal_empties_st34`).
* In the act's system (`Reading.chosenPrimaryDoctor`), čl. 22 st. 2 says at which level these devices are
  prescribed (by the chosen primary-care doctor, on a specialist's proposal, as against the devices of čl. 9–20 that
  a specialist prescribes directly), and names that doctor by the family medicine team; čl. 33 st. 1 tač. 1, čl. 34
  and čl. 24 st. 3 name the chosen primary-care doctors in full. Read so, the provisions never collide (`compatible`).

The literal reading would leave čl. 34's paediatrician without effect and the children registered with paediatric
teams without a prescriber of their own; the second reading is the act's. The finding is rejected. (BIH-0150 read
the ZZO's naming of the registered doctor by the family medicine team the same way.)

Modelling choices.
* Situation: an insured person needing a listed device: the primary-care team with which the person is registered
  (family medicine or paediatric) and the device's group. The specialist's proposal, required by both provisions
  alike, is taken as given.
* Conduct: who prescribes the device: the doctor of the family medicine team, the paediatrician, or a specialist.
* čl. 22 st. 2 is a duty (who prescribes); čl. 33 st. 1 tač. 1 and čl. 34 are permissions of the chosen doctor.
  čl. 34's permission for the paediatrician is the presupposition of st. 2 and 4 ('за чије је прописивање
  овлашћен …', 'може код наредног прописивања'), read as such.
-/

namespace BihLaw.Findings.Bih0155

/-- The primary-care team with which the insured person is registered (ZZO čl. 29 st. 1). -/
inductive Team where
  | familyMedicine
  | paediatric
  deriving Repr, DecidableEq

/-- The device's group. -/
inductive Group where
  /-- čl. 22 st. 1 tač. 1: 'гастроинтестинална медицинска средства'. -/
  | gastrointestinal
  /-- čl. 22 st. 1 tač. 2: 'медицинска средства за урогенитални систем и инконтиненцију'. -/
  | urogenital
  /-- čl. 22 st. 1 tač. 3–6: respiratory, diabetes, aesthetic and other devices. -/
  | otherOfArticle22
  /-- A device of another kind (čl. 7 tač. 1–6: orthopaedic, optical, hearing, voice, dental, typhlotechnical). -/
  | notArticle22
  deriving Repr, DecidableEq

/-- An insured person needing a listed device, a specialist having proposed it. -/
structure Need where
  team : Team
  group : Group
  deriving Repr

/-- Who prescribes. -/
inductive Prescriber where
  /-- The doctor of the family medicine team. -/
  | familyTeamDoctor
  /-- The chosen paediatrician ('изабрани доктор медицине специјалиста педијатрије'). -/
  | paediatrician
  | specialist
  deriving Repr, DecidableEq

/-- The chosen primary-care doctor of the team with which the person is registered. -/
def chosen : Team → Prescriber
  | .familyMedicine => .familyTeamDoctor
  | .paediatric => .paediatrician

/-- The readings of čl. 22 st. 2. -/
inductive Reading where
  /-- Only the doctor of a family medicine team. -/
  | familyTeamOnly
  /-- The chosen primary-care doctor, named by the family medicine team. -/
  | chosenPrimaryDoctor
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о условима и поступку за обезбјеђивање медицинских средстава",
    gazette := "Službeni glasnik Republike Srpske 14/25, 20/25 (ispravka), 28/26", article }

/-- The devices of čl. 22 st. 1. -/
def ofArticle22 : Group → Bool
  | .notArticle22 => false
  | _ => true

/-- The devices of čl. 34 st. 1: gastrointestinal, urogenital and incontinence devices and sets. -/
def ofArticle34 : Group → Bool
  | .gastrointestinal | .urogenital => true
  | _ => false

/-- Who čl. 22 st. 2 lets prescribe, on a reading. -/
def st22Prescriber : Reading → Need → Prescriber
  | .familyTeamOnly, _ => .familyTeamDoctor
  | .chosenPrimaryDoctor, n => chosen n.team

/-- čl. 22 st. 2: "Медицинска средства из става 1. овог члана осигураном лицу прописује овлашћени доктор у тиму
породичне медицине на основу приједлога специјалиста одговарајуће гране медицине, а у складу са медицинским
индикацијама из Листе."

Conditions encoded: a device of čl. 22 st. 1. Compliant: it is prescribed by the doctor the reading names. -/
def art22 (r : Reading) : Norm Need Prescriber :=
  { source := src "čl. 22 st. 2"
    scope := fun n => ofArticle22 n.group = true
    deontic := .duty fun n p => p = st22Prescriber r n }

/-- čl. 33 st. 1 tač. 1: "… изабрани доктор медицине у тиму породичне медицине или изабрани доктор медицине
специјалиста педијатрије, на основу приједлога доктора медицине специјалисте одговарајуће гране медицине,".

Conditions encoded: a listed device (every case of the model). Allows: the chosen primary-care doctor of the
person's team prescribes it. -/
def art33 : Norm Need Prescriber :=
  { source := src "čl. 33 st. 1 tač. 1"
    scope := fun _ => True
    deontic := .permission fun n p => p = chosen n.team }

/-- čl. 34 st. 2 and 4, for the devices of st. 1: "Прво прописивање медицинског средства, за чије је прописивање
овлашћен … изабрани доктор медицине специјалиста педијатрије, врши се на основу приједлога …"; "…, а изабрани
доктор медицине … или изабрани доктор медицине специјалиста педијатрије може код наредног прописивања медицинског
средства тражити приједлог …".

Conditions encoded: a gastrointestinal or urogenital device or set (st. 1) for a person registered with a paediatric
team. Allows: the chosen paediatrician prescribes it (the presupposition of st. 2 and 4). -/
def art34Paediatrician : Norm Need Prescriber :=
  { source := src "čl. 34 st. 2, 4"
    scope := fun n => ofArticle34 n.group = true ∧ n.team = .paediatric
    deontic := .permission fun _ p => p = .paediatrician }

/-- A child registered with a paediatric team needs incontinence products. -/
def childNappies : Need := { team := .paediatric, group := .urogenital }

/-- On the literal reading čl. 22 st. 2 and čl. 33 st. 1 tač. 1 collide on the child's nappies. -/
theorem literal_collides : Collide (art22 .familyTeamOnly) art33 childNappies :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    .paediatrician, rfl, fun h => Prescriber.noConfusion h⟩

/-- On the literal reading čl. 34's paediatrician collides with čl. 22 st. 2 wherever čl. 34 governs. -/
theorem literal_empties_st34 (n : Need) (h : art34Paediatrician.applies n) :
    Collide (art22 .familyTeamOnly) art34Paediatrician n := by
  obtain ⟨⟨hg, _⟩, _⟩ := h
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ⟨hg, ?_⟩,
    .paediatrician, rfl, fun h => Prescriber.noConfusion h⟩
  · show ofArticle22 n.group = true
    cases hn : n.group <;> simp_all [ofArticle34, ofArticle22]
  · assumption

/-- On the act's reading čl. 22 st. 2 and čl. 33 st. 1 tač. 1 never collide. -/
theorem compatible (n : Need) : ¬ Collide (art22 .chosenPrimaryDoctor) art33 n := by
  intro ⟨_, _, p, hp, hno⟩
  exact hno hp

/-- Nor do čl. 22 st. 2 and čl. 34. -/
theorem compatible_st34 (n : Need) : ¬ Collide (art22 .chosenPrimaryDoctor) art34Paediatrician n := by
  intro ⟨_, ⟨⟨_, ht⟩, _⟩, p, hp, hno⟩
  apply hno
  show p = chosen n.team
  rw [ht, hp]; rfl

/-- So, on the act's reading, čl. 22 st. 2 and čl. 33 st. 1 tač. 1 are in no genuine conflict in any situation. -/
theorem no_genuine (n : Need) : ¬ GenuineConflictAt (art22 .chosenPrimaryDoctor) art33 n :=
  fun h => compatible n h.1

end BihLaw.Findings.Bih0155
