import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0788: founding a private secondary school: 'domaće pravne i fizičke osobe' (Zapadnohercegovački kanton Zakon o odgoju i obrazovanju u srednjoj školi čl. 21 st. 2) vs 'domaće i strane fizičke i pravne osobe' (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 30)

Formalized in MH-799.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 30: 'Privatnu
školu mogu osnovati domaće i strane fizičke i pravne osobe, u skladu s principima i standardima utvrđenim ovim zakonom i
ostalim uslovima i kriterijima utvrđenim u propisima u oblasti obrazovanja.' čl. 1 st. 16 and čl. 59 st. 3 bind the
cantons.

Zakon o odgoju i obrazovanju u srednjoj školi (Narodne novine Županije Zapadnohercegovačke 20/17, 11/24), čl. 21 st. 1:
'Srednju školu mogu osnovati Skupština Županije i općinska/gradska vijeća uz prethodnu suglasnost Vlade.' st. 2: 'Pored
slučajeva iz stavka (1) ovog članka srednju školu mogu osnovati i domaće pravne i fizičke osobe uz prethodno pribavljenu
suglasnost Ministarstva.' čl. 24 st. 1: a privately owned secondary school is one 'koja je osnovana i radi u skladu s
odredbama ovog Zakona'.

**The reading the conflict rests on.** čl. 21 says who may found a secondary school. `Reading.closed`: the article lists
all the founders, so a person it does not name may not found one (used a contrario). `Reading.open_`: it only names some
founders and is silent on foreign persons. The conflict is proved on the first (`conflict`); on the second there is none
(`no_collision_open`). The first is taken because
* st. 2 adds a group to st. 1 ('Pored slučajeva iz stavka (1) … i'), which a list of examples would not need, and the
  word 'domaće' would have no effect if foreign persons could found a school as well;
* the canton's other laws write 'domaća i strana' where they admit both: Zakon o visokom obrazovanju (10/09) čl. 15
  st. 1, Zakon o zdravstvenoj zaštiti (3/13, 21/17, 23/20, 19/22) čl. 48 st. 1 and 5, Zakon o ljekarničkoj djelatnosti
  (6/21) čl. 11;
* the founder needs the Ministry's prior consent (st. 2, 3, 6), which can be given only to a founder the law admits.

Modelling choices.
* Situation: a person or body that wants to found a secondary school in the canton, with the kind of school.
* Conduct: whether the school is founded by that person (`Bool`).
* `meetsConditions`: every condition other than being domestic (the framework law's principles and standards, the
  socio-economic justification, premises, staff and funds of čl. 21 st. 3–8, čl. 22). čl. 30's 'ostalim uslovima i
  kriterijima' is read as conditions on how a school is founded, not as leave to exclude the foreign founders the same
  sentence names.
* Vocational schools: the canton's Zakon o srednjem strukovnom obrazovanju i obuci (2/25) čl. 12 st. 1 has its own
  list of founders (the Assembly and the municipal/city councils) and precedence (čl. 54 st. 2), so they are an
  `Exception` of čl. 21 here, and the witness founds a gymnasium.
* Whether the State may bind the cantons in education is not decided; no clause of either act orders the norms.
-/

namespace BihLaw.Findings.Bih0788

/-- Who wants to found the school. -/
inductive Founder where
  /-- The cantonal Assembly or a municipal/city council (čl. 21 st. 1). -/
  | publicBody
  /-- A domestic natural or legal person. -/
  | domesticPerson
  /-- A foreign natural or legal person. -/
  | foreignPerson
  deriving Repr, DecidableEq

/-- A person or body that wants to found a secondary school in Županija Zapadnohercegovačka. -/
structure Founding where
  founder : Founder
  /-- An institution of vocational education and training (ŽZH 2/25 čl. 3 st. 1 tač. b). -/
  vocational : Bool
  /-- Every condition other than being domestic is met. -/
  meetsConditions : Bool
  deriving Repr

/-- The two readings of čl. 21. -/
inductive Reading where
  /-- The article names all who may found a secondary school. -/
  | closed
  /-- The article names some founders and is silent on the others. -/
  | open_
  deriving Repr, DecidableEq

/-- The founders čl. 21 st. 1 and 2 name. -/
def Founder.Named : Founder → Prop
  | .publicBody => True
  | .domesticPerson => True
  | .foreignPerson => False

/-- Framework čl. 30: 'Privatnu školu mogu osnovati domaće i strane fizičke i pravne osobe, u skladu s principima i
standardima utvrđenim ovim zakonom i ostalim uslovima i kriterijima utvrđenim u propisima u oblasti obrazovanja.'

Conditions encoded: a natural or legal person, domestic or foreign (not a public body: a private school); the
conditions are met. Allowed: founding the school. -/
def frameworkFounders : Norm Founding Bool :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 18/03", article := "čl. 30" }
    scope := fun s => s.founder ≠ .publicBody ∧ s.meetsConditions = true
    deontic := .permission fun _ founded => founded = true }

/-- ŽZH 2/25 čl. 12 st. 1: 'Ustanovu za srednje strukovno obrazovanje i obuku mogu osnovati Skupština Županije
Zapadnohercegovačke i općinska/gradska vijeća uz prethodnu suglasnost Vlade.' čl. 54 st. 2: in those institutions the
vocational law applies where the two collide. -/
def vocationalFounders : Exception Founding :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article := "čl. 12 st. 1" }
    holds := fun s => s.vocational = true }

/-- ŽZH čl. 21 st. 1 and 2: 'Srednju školu mogu osnovati Skupština Županije i općinska/gradska vijeća …'; 'Pored
slučajeva iz stavka (1) ovog članka srednju školu mogu osnovati i domaće pravne i fizičke osobe …'.

Conditions encoded: the founding of any secondary school, vocational institutions excepted. Compliant, on the closed
reading: a school is founded only by a founder the article names; on the open one: anything. -/
def cantonalFounders (r : Reading) : Norm Founding Bool :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o odgoju i obrazovanju u srednjoj školi",
        gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article := "čl. 21 st. 1 i 2" }
    scope := fun _ => True
    exceptions := [vocationalFounders]
    deontic := .duty fun s founded => founded = true → r = .closed → s.founder.Named }

/-- Witness: a company registered in Zagreb that meets every other condition wants to found a private gymnasium in
Ljubuški. -/
def witness : Founding := { founder := .foreignPerson, vocational := false, meetsConditions := true }

theorem cantonal_applies (r : Reading) : (cantonalFounders r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [cantonalFounders, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

/-- The foreign company is a 'strana pravna osoba' that may found a private school under framework čl. 30. It is
neither a public founder nor a domestic person, so under čl. 21 of the cantonal law, read as the list of all founders, it
may not found a secondary school. The permission allows what the cantonal rule forbids. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkFounders (cantonalFounders .closed) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Founder.noConfusion, rfl⟩, cantonal_applies .closed,
      ⟨true, rfl, fun h => h rfl rfl⟩⟩,
    unsettled_of_order_ne (by show Jurisdiction.state ≠ .canton "Zapadnohercegovački"; decide)
      (fun h => h) (fun h => h)⟩

/-- The conflict rests on the closed reading: read as silent on foreign founders, čl. 21 forbids nothing. -/
theorem no_collision_open (s : Founding) : ¬ Collide frameworkFounders (cantonalFounders .open_) s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn (fun _ h => Reading.noConfusion h)

/-- Control: a domestic founder may found the school under both laws. -/
theorem no_collision_domestic (r : Reading) (s : Founding) (h : s.founder = .domesticPerson) :
    ¬ Collide frameworkFounders (cantonalFounders r) s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn (fun _ _ => by rw [h]; exact trivial)

end BihLaw.Findings.Bih0788
