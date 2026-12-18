import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0309, cross-check (MH-579)

Second formalization, written without reading `BihLaw.Findings.Bih0309` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26), čl. 158:

* st. 1: "Sredstva za rad škole koju osniva Republika obezbjeđuju se iz: 1) budžeta Republike, 2) budžeta
  jedinice lokalne samouprave … na čijem području se škola nalazi, 3) drugih izvora."
* st. 2: "Iz budžeta Republike obezbjeđuju se: 1) sredstva za rashode za bruto plate zaposlenih, dio naknada iz
  radnog odnosa koje se finansiraju iz budžeta Republike, … 3) sredstva za rashode za stručne usluge – stručno
  usavršavanje direktora, nastavnika, stručnih saradnika, sekretara i računovođa, … 5) dio izdataka za
  proizvedenu stalnu imovinu."
* st. 3: "Iz budžeta jedinice lokalne samouprave obezbjeđuju se: … 2) sredstva za rashode po osnovu korišćenja
  robe i usluga, … 4) dio izdataka za proizvedenu stalnu imovinu."
* st. 6: "Sredstva za finansiranje privatne škole obezbjeđuje osnivač."
* st. 7: "Ministar donosi Pravilnik o normativima i standardima za finansiranje srednjih škola."

*Reading.* St. 2 tač. 3 assigns the whole of the professional development of the five groups to the
Republic's budget: where st. 2 and 3 mean a part they say "dio" (st. 2 tač. 1, 5; st. 3 tač. 4), and tač. 3
does not. St. 3 tač. 2 ("robe i usluga") is general; professional development is named in st. 2 tač. 3, so
within the law it is the Republic's. The norm applies to a school the Republic founded (st. 1), not to a
private school (st. 6).

**Bylaw.** Правилник о нормативима и стандардима за финансирање средњих школа (Službeni glasnik Republike
Srpske 109/23, 5/24 (Исправка)), adopted under čl. 158 st. 7:

* čl. 2 st. 2: "Из буџета Републике финансирају се јавне школе чији је оснивач Република и које су уписане у
  мрежу школа."
* čl. 4 st. 2 tač. 3: "У буџету Републике обезбјеђују се финансијска средства за намјене које су утврђене
  Законом и то: … 3) дио расхода за стручно усавршавање запослених (програми стручног усавршавања директора,
  наставника и стручних сарадника у складу са Законом)".
* čl. 32 st. 1 tač. 2: "У буџету јединице локалне самоуправе обезбјеђују се финансијска средства за намјене
  које су утврђене Законом и то: … 2) Расходи по основу коришћења робе и услуга (… стручно усавршавање
  директора, наставника, стручних сарадника, секретара и рачуновође, …)".

*Reading.* For a secretary or an accountant the Republic's budget gives nothing (čl. 4 st. 2 tač. 3 names only
directors, teachers and associates) and the local unit's budget pays (čl. 32 st. 1 tač. 2). For directors,
teachers and associates the Republic gives a part ("дио") and the local unit the rest. Both are duties on the
budgets ("обезбјеђују се").

**Conduct.** Which budget provides the funds for a given employee's professional development.
-/

namespace BihLaw.Findings.Bih0309CrossCheck

open BihLaw

inductive Role where
  | director
  | teacher
  | associate
  | secretary
  | accountant
  | other
  deriving Repr, DecidableEq

/-- The funding of the professional development of one employee of a secondary school. -/
structure Situation where
  /-- a secondary school founded by the Republic (law čl. 158 st. 1; Pravilnik čl. 2 st. 2) -/
  foundedByRepublic : Bool
  /-- a public school entered in the network of schools (Pravilnik čl. 2 st. 2) -/
  publicInNetwork : Bool
  /-- a private school (law čl. 158 st. 6) -/
  privateSchool : Bool
  /-- the expense is professional development ('stručno usavršavanje') -/
  professionalDevelopment : Bool
  /-- the employee's post -/
  role : Role
  deriving Repr, DecidableEq

/-- Who provides the funds. -/
inductive Payer where
  /-- the budget of the Republic, in full -/
  | republic
  /-- the budget of the local self-government unit, in full -/
  | localUnit
  /-- a part from the Republic, the rest from the local unit -/
  | shared
  | other
  deriving Repr, DecidableEq

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о нормативима и стандардима за финансирање средњих школа",
    gazette := "Službeni glasnik Republike Srpske 109/23, 5/24 (Исправка)", article }

/-- The five groups of law čl. 158 st. 2 tač. 3 and Pravilnik čl. 32 st. 1 tač. 2. -/
def fiveGroups (r : Role) : Bool :=
  match r with
  | .director | .teacher | .associate | .secretary | .accountant => true
  | .other => false

/-- The three groups of Pravilnik čl. 4 st. 2 tač. 3. -/
def threeGroups (r : Role) : Bool :=
  match r with
  | .director | .teacher | .associate => true
  | _ => false

/-- Law čl. 158 st. 6: the founder funds a private school. -/
def privateException : Exception Situation :=
  { source := zsov "čl. 158 st. 6", holds := fun s => s.privateSchool = true }

/-- Law čl. 158 st. 2 tač. 3 with st. 1: for a school founded by the Republic, the professional development of
directors, teachers, associates, secretaries and accountants is funded from the Republic's budget. Exception:
st. 6. -/
def lawRepublic : Norm Situation Payer :=
  { source := zsov "čl. 158 st. 2 tač. 3",
    scope := fun s => s.foundedByRepublic = true ∧ s.professionalDevelopment = true ∧
      fiveGroups s.role = true,
    exceptions := [privateException],
    deontic := .duty fun _ p => p = .republic }

/-- Pravilnik čl. 32 st. 1 tač. 2 with čl. 4 st. 2 tač. 3 and čl. 2 st. 2: for a public school of the Republic in
the network, the local unit's budget funds the professional development of the five groups; for directors,
teachers and associates the Republic gives a part. -/
def pravilnikLocal : Norm Situation Payer :=
  { source := pravilnik "čl. 32 st. 1 tač. 2; čl. 4 st. 2 tač. 3",
    scope := fun s => s.foundedByRepublic = true ∧ s.publicInNetwork = true ∧
      s.professionalDevelopment = true ∧ fiveGroups s.role = true,
    deontic := .duty fun s p => if threeGroups s.role then p = .shared else p = .localUnit }

/-- The professional development of the secretary of a public RS secondary school founded by the Republic. -/
def witness : Situation :=
  { foundedByRepublic := true, publicInNetwork := true, privateSchool := false,
    professionalDevelopment := true, role := .secretary }

/-- The same for a teacher. -/
def witnessTeacher : Situation := { witness with role := .teacher }

theorem law_applies (s : Situation) (h : lawRepublic.scope s) (hp : s.privateSchool = false) :
    lawRepublic.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [lawRepublic, List.mem_singleton] at he
  subst he
  simp [privateException, hp]

/-- For any of the five groups, the Republic in full (law) is never what the Pravilnik requires. -/
theorem clash (s : Situation) : Deontic.Clash lawRepublic.deontic pravilnikLocal.deontic s := by
  intro p ⟨hl, hp⟩
  have hl' : p = .republic := hl
  subst hl'
  have hp' : if threeGroups s.role = true then Payer.republic = .shared else Payer.republic = .localUnit :=
    hp
  split at hp' <;> exact Payer.noConfusion hp'

/-- A law and its bylaw, neither yielding: no reconciling rule (the law prevails by *lex superior*). -/
theorem unsettled : ¬ Settled lawRepublic pravilnikLocal ∧ ¬ Settled pravilnikLocal lawRepublic :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the professional development of the secretary of a public secondary school the Republic
founded. The law: the Republic's budget (čl. 158 st. 2 tač. 3). The Pravilnik: the local unit's budget
(čl. 32 st. 1 tač. 2), the Republic giving nothing for a secretary (čl. 4 st. 2 tač. 3). Genuine. -/
theorem conflict : GenuineConflict lawRepublic pravilnikLocal :=
  ⟨witness,
    ⟨law_applies witness ⟨rfl, rfl, rfl⟩ rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash witness⟩,
    unsettled⟩

/-- A teacher: the law wants the Republic in full, the Pravilnik only a part from it. -/
theorem conflict_teacher : GenuineConflictAt lawRepublic pravilnikLocal witnessTeacher :=
  ⟨⟨law_applies _ ⟨rfl, rfl, rfl⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      clash _⟩,
    unsettled⟩

/-- Control: a private school is outside the law's norm (čl. 158 st. 6). -/
theorem no_collision_private :
    ¬ Collide lawRepublic pravilnikLocal { witness with privateSchool := true } :=
  not_collide_of_defeated_left ⟨privateException, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0309CrossCheck
