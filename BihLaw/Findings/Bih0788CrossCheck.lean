import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0788, cross-check (MH-1136)

Second formalization, written without reading `BihLaw.Findings.Bih0788` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1136 and the text in `corpus/`: OZOSO = Okvirni zakon o
osnovnom i srednjem obrazovanju u BiH (18/03), ZSŠ = Zakon o odgoju i obrazovanju u srednjoj školi of
Zapadnohercegovački kanton (20/17, 11/24).

**The state's rule.** OZOSO čl. 30: "Privatnu školu mogu osnovati domaće i strane fizičke i pravne osobe, u skladu s
principima i standardima utvrđenim ovim zakonom i ostalim uslovima i kriterijima utvrđenim u propisima u oblasti
obrazovanja." The canton may add conditions and criteria for founding. Shutting out all foreign persons is not
one of them: it takes away the right the same sentence gives them, and "principi i standardi utvrđeni ovim
zakonom … ne mogu se smanjivati" (čl. 1 st. 17).

**The canton's rule.** ZSŠ čl. 21 st. 1: "Srednju školu mogu osnovati Skupština Županije i općinska/gradska vijeća …" St. 2:
"Pored slučajeva iz stavka (1) ovog članka srednju školu mogu osnovati i domaće pravne i fizičke osobe uz prethodno
pribavljenu suglasnost Ministarstva." It is worded as a permission and read as a closed list. The canton's Zakon o
ustanovama (7/98, 21/12, 2/21) čl. 5 lets "domaća i strana fizička i pravna osoba" found an institution "ako za
obavljanje određene djelatnosti ili za određene ustanove nije zakonom drukčije određeno": čl. 21 st. 2 is the law that
determines otherwise, and 'domaće' would have no effect if foreign persons could found a school anyway.
ZSŠ čl. 1 st. 4 applies the law on institutions only where ZSŠ does not determine otherwise.

**Vocational schools** have a later special law in the canton (2/25, čl. 12 st. 1: the Assembly and the councils). They
are left out of the canton's norm here.
-/

namespace BihLaw.Findings.Bih0788CrossCheck

open BihLaw

/-- Who wants to found the school. -/
inductive Founder where
  /-- "Skupština Županije" -/
  | assembly
  /-- "općinska/gradska vijeća" -/
  | council
  /-- "domaće pravne i fizičke osobe" -/
  | domesticPerson
  /-- "strane fizičke i pravne osobe" -/
  | foreignPerson
  deriving DecidableEq, Repr

/-- Somebody wants to found a secondary school. -/
structure Situation where
  inCanton : Bool
  founder : Founder
  /-- a school of vocational education and training (law 2/25) -/
  vocational : Bool
  /-- "u skladu s principima i standardima utvrđenim ovim zakonom" -/
  principlesMet : Bool
  /-- "ostali uslovi i kriteriji utvrđeni u propisima" on the school itself: the justified study, programme, staff,
  premises, money and deadlines (ZSŠ čl. 21 st. 3–8, čl. 22) -/
  otherConditionsMet : Bool
  /-- "u svrhu promoviranja rasnih, nacionalnih, vjerskih, spolnih i drugih predrasuda" -/
  promotesPrejudice : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | found | refrain
  deriving DecidableEq, Repr

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zss (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- OZOSO čl. 32: "Privatna škola ne može se osnovati u svrhu promoviranja rasnih, nacionalnih, vjerskih, spolnih i drugih
predrasuda". -/
def prejudice : Exception Situation :=
  { source := ozoso "čl. 32", holds := fun s => s.promotesPrejudice = true }

/-- The canton's special law on vocational education: "Ustanovu za srednje strukovno obrazovanje i obuku mogu osnovati …". -/
def vocationalRule : Exception Situation :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law
        act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj"
        gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article := "čl. 12 st. 1" }
    holds := fun s => s.vocational = true }

/-- OZOSO čl. 30 (quoted above), binding the canton by čl. 1 st. 16. Conditions: a private founder, domestic or foreign, the
law's principles and the other conditions met. Exception: čl. 32. The person may found the school. -/
def stateNorm : Norm Situation Conduct :=
  { source := ozoso "čl. 30; čl. 1 st. 16"
    enacted := 20030701
    scope := fun s => (s.founder = .domesticPerson ∨ s.founder = .foreignPerson) ∧ s.principlesMet = true ∧
      s.otherConditionsMet = true
    exceptions := [prejudice]
    deontic := .permission fun _ c => c = .found }

/-- ZSŠ čl. 21 st. 1 and 2 (quoted above). Conditions: a secondary school in the canton. Exception: vocational schools.
Only the listed founders may found it. -/
def cantonNorm : Norm Situation Conduct :=
  { source := zss "čl. 21 st. 1, 2"
    enacted := 20171124
    scope := fun s => s.inCanton = true
    exceptions := [vocationalRule]
    deontic := .duty fun s c =>
      c = .found → s.founder = .assembly ∨ s.founder = .council ∨ s.founder = .domesticPerson }

theorem state_applies {s : Situation} (h : stateNorm.scope s) (hp : s.promotesPrejudice = false) :
    stateNorm.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  have : e = prejudice := by simpa [stateNorm] using he
  subst this
  simp [prejudice, hp]

theorem canton_applies {s : Situation} (h : s.inCanton = true) (hv : s.vocational = false) : cantonNorm.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  have : e = vocationalRule := by simpa [cantonNorm] using he
  subst this
  simp [vocationalRule, hv]

/-- A foreign company wants to found a private gymnasium in the canton and meets every condition on the school. -/
def witness : Situation :=
  { inCanton := true, founder := .foreignPerson, vocational := false, principlesMet := true, otherConditionsMet := true
    promotesPrejudice := false }

/-- The state law lets the foreign company found the gymnasium, the canton's list leaves it out. Two legal orders,
neither norm yields: genuine. -/
theorem conflict : GenuineConflict stateNorm cantonNorm :=
  ⟨witness,
    ⟨state_applies ⟨Or.inr rfl, rfl, rfl⟩ rfl, canton_applies rfl rfl, .found, rfl, by
      intro h
      have := h rfl
      simp [witness] at this⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for any founder but a foreign person the two agree. -/
theorem no_collide_unless_foreign (s : Situation) (h : s.founder ≠ .foreignPerson) :
    ¬ Collide stateNorm cantonNorm s := by
  intro ⟨_, _, c, _, hn⟩
  apply hn
  intro _
  cases hf : s.founder <;> simp_all

end BihLaw.Findings.Bih0788CrossCheck
