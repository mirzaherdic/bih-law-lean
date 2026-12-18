import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0309: who pays professional development of directors, teachers, associates, secretaries and accountants: the budget of the local self-government unit (RS Pravilnik o normativima i standardima za finansiranje srednjih škola čl. 32 st. 1 tač. 2; čl. 4 st. 2 tač. 3) vs the budget of the Republic (Zakon o srednjem obrazovanju i vaspitanju čl. 158 st. 2 tač. 3)

Formalized in MH-573, on a stated reading of the law's lists (one expense is carried by the one budget the law
assigns it to); the other reading is proved to remove the collision.

Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26; the
amendments applied in corpus, not an official consolidated text; čl. 158 as replaced by 55/23), čl. 158:
* st. 1: 'Sredstva za rad škole koju osniva Republika obezbjeđuju se iz: 1) budžeta Republike, 2) budžeta jedinice
  lokalne samouprave ili više jedinica lokalne samouprave zajedno na čijem području se škola nalazi, 3) drugih
  izvora.'
* st. 2: 'Iz budžeta Republike obezbjeđuju se: … 3) sredstva za rashode za stručne usluge – stručno usavršavanje
  direktora, nastavnika, stručnih saradnika, sekretara i računovođa, …'.
* st. 3: 'Iz budžeta jedinice lokalne samouprave obezbjeđuju se: … 2) sredstva za rashode po osnovu korišćenja robe i
  usluga, …'.
* st. 7: 'Ministar donosi Pravilnik o normativima i standardima za finansiranje srednjih škola.'

Правилник о нормативима и стандардима за финансирање средњих школа (Službeni glasnik Republike Srpske 109/23,
5/24 (Исправка); the Ministry's unsigned copy; in force 1 January 2024; the Ispravka touches only čl. 11):
* čl. 2 st. 1: funds from the Republic's budget, the unit's budget and other sources 'у складу са Законом … и овим
  правилником'; st. 2: the Republic's budget finances public schools it founded that are in the school network.
* čl. 4 st. 2: 'У буџету Републике обезбјеђују се финансијска средства за намјене које су утврђене Законом и то: …
  3) дио расхода за стручно усавршавање запослених (програми стручног усавршавања директора, наставника и стручних
  сарадника у складу са Законом), …'.
* čl. 32 st. 1: 'У буџету јединице локалне самоуправе обезбјеђују се финансијска средства за намјене које су утврђене
  Законом и то: … 2) Расходи по основу коришћења робе и услуга (… стручно усавршавање директора, наставника, стручних
  сарадника, секретара и рачуновође, …)'.

Modelling choices.
* Situation: an expense for the professional development of an employee of a public secondary school founded by the
  Republic and in the school network (law čl. 158 st. 1; rulebook čl. 2 st. 2: the situation type), and which of the
  five kinds of employee it is (both provisions name all five).
* Conduct: which budgets carry the expense (`republic`, `unit`).
* The rulebook: čl. 32 st. 1 tač. 2 puts the expense in the unit's budget ('обезбјеђују се': a duty). Its čl. 4 st. 2
  tač. 3 gives the Republic 'дио' for directors, teachers and professional associates only; it is not needed for the
  collision on the stated reading and is not encoded (for a secretary it adds nothing).
* The law: čl. 158 st. 2 tač. 3 puts the expense in the Republic's budget. The reading (`Reading`), the finding's main
  doubt:
  - `.oneBudget` (the reading the conflict rests on): st. 2 and st. 3 are two lists that assign each expense to one
    budget; an expense st. 2 assigns to the Republic is not the unit's. Training is named expressly in st. 2 tač. 3
    and is the special item against the general 'roba i usluge' of st. 3 tač. 2, so the law itself puts it on the
    Republic only. Read so, the law is honoured only if the Republic carries the expense and the unit does not.
  - `.coFunding`: st. 1 lists several sources for the work of one school; st. 2 obliges the Republic to provide for the
    expense without forbidding the unit to contribute. `no_collision_coFunding` proves there is then no collision
    anywhere: both budgets can contribute.
* The norms bind the budget-holders (the Ministry, which calculates the Republic's funds, rulebook čl. 3 st. 2, and
  the unit); the conduct is what their budgets carry, not any single act of payment.
* Bylaw against its law: different ranks, no deferring clause (`unsettled_of_rank_ne`); *lex superior* names the law
  but does not settle. The rulebook says it provides 'за намјене које су утврђене Законом', which is no clause yielding
  to the law where they differ.
-/

namespace BihLaw.Findings.Bih0309

/-- The kinds of employee whose professional development both provisions name. -/
inductive Employee where
  | director
  | teacher
  | associate
  | secretary
  | accountant
  deriving Repr, DecidableEq

/-- An expense for the professional development of an employee of a public secondary school founded by the Republic
and in the school network. -/
structure Expense where
  employee : Employee
  deriving Repr

/-- Which budgets carry the expense. -/
structure Funding where
  republic : Bool
  unit : Bool
  deriving Repr

/-- How the lists of law čl. 158 st. 2 and st. 3 are read. -/
inductive Reading where
  /-- Each expense is carried by the one budget the law assigns it to. -/
  | oneBudget
  /-- The assigned budget must provide for it; another may contribute. -/
  | coFunding
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
    article := article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о нормативима и стандардима за финансирање средњих школа",
    gazette := "Službeni glasnik Republike Srpske 109/23, 5/24 (Исправка)",
    article := article }

/-- Law čl. 158 st. 2 tač. 3 ('Iz budžeta Republike obezbjeđuju se: … sredstva za rashode za stručne usluge – stručno
usavršavanje direktora, nastavnika, stručnih saradnika, sekretara i računovođa'), with st. 1 and st. 3.

Conditions encoded: a professional-development expense of any of the five kinds of employee of a school the Republic
founded (the situation type). Compliant: the Republic's budget carries it, and on `.oneBudget` the unit's does not. -/
def law (r : Reading) : Norm Expense Funding :=
  ({ source := lawSource "čl. 158 st. 2 tač. 3"
     applies := fun _ => True
     compliant := fun _ f => f.republic = true ∧ (r = .oneBudget → f.unit = false) } :
    Duty Expense Funding).toNorm

/-- Rulebook čl. 32 st. 1 tač. 2 ('У буџету јединице локалне самоуправе обезбјеђују се … Расходи по основу коришћења
робе и услуга (… стручно усавршавање директора, наставника, стручних сарадника, секретара и рачуновође …)').

Conditions encoded: a professional-development expense of any of the five kinds of employee (the situation type).
Compliant: the unit's budget carries it. -/
def rulebook : Norm Expense Funding :=
  ({ source := rulebookSource "čl. 32 st. 1 tač. 2"
     applies := fun _ => True
     compliant := fun _ f => f.unit = true } : Duty Expense Funding).toNorm

/-- Witness: the secretary of a public secondary school founded by the Republic attends a paid training on public
procurement in 2024. -/
def witness : Expense := { employee := .secretary }

/-- The witness in words: the rulebook puts the cost of the secretary's training in the unit's budget (and its
čl. 4 st. 2 tač. 3 gives the Republic no part for secretaries); the law puts it in the Republic's budget, and on the
`.oneBudget` reading not in the unit's. No allocation honours both. Bylaw against its law, no deferring clause:
genuine. -/
theorem conflict : GenuineConflict rulebook (law .oneBudget) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun f ⟨h1, _, h2⟩ => by
      have h3 := h2 rfl
      rw [h1] at h3
      exact Bool.noConfusion h3⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.coFunding` reading there is no collision in any situation: both budgets contributing meets both norms. -/
theorem no_collision_coFunding (e : Expense) : ¬ Collide rulebook (law .coFunding) e := by
  intro ⟨_, _, h⟩
  exact h { republic := true, unit := true } ⟨rfl, rfl, fun h => Reading.noConfusion h⟩

end BihLaw.Findings.Bih0309
