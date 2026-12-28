import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2281, cross-check (MH-2689)

Second formalization, written without reading `BihLaw.Findings.Bih2281` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2689 and the texts in
`corpus/fbih/zakon-o-principima-lokalne-samouprave-u-federaciji-bosne-i-hercegovine/` (49/06, 51/09) and
`corpus/fbih/ustav-federacije-bosne-i-hercegovine/`.

**The law.**

* čl. 58 st. 2: "Federacija BiH i kantoni dužni su uskladiti svoje zakone sa ovim zakonom, te izvršiti prijenos poslova
  i nadležnosti, kao i odgovornosti dodijeljenih jedinicama lokalne samouprave ovim zakonom u roku od šest mjeseci od
  dana njegovog stupanja na snagu."
* čl. 8 st. 3: "U vlastite nadležnosti jedinice lokalne samouprave posebno spadaju: … osnivanje, upravljanje,
  finansiranje i unapređenje ustanova osnovnog obrazovanja; …". čl. 3: the units are municipalities and cities.
* čl. 59: "Prijenos poslova i nadležnosti dodijeljenih ovim zakonom … počet će istovremeno s prijenosom sredstava
  potrebnih za njihovo obavljanje." čl. 11 says the same of the means.
* čl. 60 st. 1: the law also applies to Grad Sarajevo and Grad Mostar, "osim onih koje su u suprotnosti sa odredbama
  Ustava Federacije BiH koje su regulirale status Grada Sarajeva i Grada Mostara"; st. 2 leaves the competences of Grad
  Sarajevo and of the municipalities of Kanton Sarajevo to that canton's own rules.

**The Constitution.**

* čl. III.4: "Kantoni imaju sve nadležnosti koje nisu izričito povjerene federalnoj vlasti. Posebno su nadležni za: …
  b) utvrđivanje obrazovne politike, uključujući donošenje propisa o obrazovanju i osiguranje obrazovanja;"
* čl. V.2 st. 1: "Svaki kanton može prenijeti svoje ovlaštenje na općinu i grad na svojoj teritoriji ili na federalnu
  vlast."
* čl. V.2 st. 2: "Svaki kanton može na općinu i grad na svojoj teritoriji prenijeti ovlaštenja u vezi sa obrazovanjem,
  kulturom, turizmom, lokalnim poslovanjem i humanitarnom djelatnošću te radiom i televizijom, a dužan je to učiniti ako
  u pogledu nacionalnog sastava većinsko stanovništvo te općine, odnosno grada nije većinsko stanovništvo u kantonu kao
  cjelini."

**The model.** The situation is one canton and one unit on its territory, and one power, at the law's entry into force.
The conduct is whether and when the canton transfers the power to the unit, and whether the means go with it.

**Readings.**

* 'može …, a dužan je to učiniti ako …' leaves the canton free to keep the power where the condition is not met: a duty
  written for one case only would say nothing if a transfer could be due in all. An inference from the paragraph's own
  contrast; `no_collision_if_only_empowered` shows what follows if 'može' only empowers.
* 'izvršiti prijenos' is an order to the canton to act. If the law itself had already moved the power, nothing would be
  left to transfer; the canton's competence rests on the Constitution (čl. III.4 b), and čl. V.2 knows no transfer by a
  federal law. `no_collision_if_already_moved` shows the other reading.
-/

namespace BihLaw.Findings.Bih2281CrossCheck

open BihLaw

/-- The matters of the powers in question. -/
inductive Matter where
  /-- founding, running, financing and improving primary schools (čl. 8 st. 3; education, čl. III.4 b, V.2 st. 2) -/
  | primarySchools
  /-- another power about education, culture, tourism, local business, charity, radio and television (V.2 st. 2) -/
  | otherListed
  /-- any other cantonal power -/
  | other
  deriving Repr, DecidableEq

/-- The unit of local self-government (law čl. 3, 60). -/
inductive LocalUnit where
  | municipality
  | city
  /-- Grad Sarajevo, or a municipality of Kanton Sarajevo (čl. 60) -/
  | sarajevo
  /-- Grad Mostar (čl. 60) -/
  | mostar
  deriving Repr, DecidableEq

/-- The people that is the majority of a population. -/
inductive People where
  | bosniaks
  | croats
  | serbs
  | others
  deriving Repr, DecidableEq

structure Situation where
  matter : Matter
  localUnit : LocalUnit
  /-- the power is the canton's ('svoje ovlaštenje') and not yet transferred -/
  cantonHolds : Bool
  majorityInUnit : People
  majorityInCanton : People
  deriving Repr

structure Conduct where
  /-- months from the law's entry into force to the transfer to the unit; `none`: the canton keeps the power -/
  transferredAfter : Option Nat
  /-- the means needed go with it (čl. 11, 59) -/
  withMeans : Bool
  deriving Repr

def zakonSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def ustavSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- čl. 58 st. 2 with čl. 8 st. 3, 11 and 59. Conditions: the matter is one čl. 8 st. 3 gives to the units (here primary
schools) and the canton still holds it, so that there is something to transfer. Exception: čl. 60, taken at its widest
(all of Sarajevo and Mostar). Content: the transfer within six months, with the means. In force since 7. 9. 2006. -/
def zakon58 : Norm Situation Conduct :=
  { source := zakonSrc "čl. 58 st. 2 with čl. 8 st. 3"
    enacted := 20060907
    scope := fun s => s.matter = .primarySchools ∧ s.cantonHolds = true
    exceptions := [{ source := zakonSrc "čl. 60"
                     holds := fun s => s.localUnit = .sarajevo ∨ s.localUnit = .mostar }]
    deontic := .duty fun _ c => (∃ m, c.transferredAfter = some m ∧ m ≤ 6) ∧ c.withMeans = true }

/-- čl. V.2 st. 2, second half: the one case in which the canton must transfer. -/
def mustTransfer (s : Situation) : Prop :=
  s.matter ≠ .other ∧ s.majorityInUnit ≠ s.majorityInCanton

def mustTransferException : Exception Situation :=
  { source := ustavSrc "čl. V.2 st. 2", holds := mustTransfer }

/-- čl. V.2 st. 2 with čl. III.4 b: the canton may transfer a power of its own in the listed matters to a municipality
or city on its territory, and so may also keep it, except in the case of the paragraph's second half. -/
def ustavV2st2 : Norm Situation Conduct :=
  { source := ustavSrc "čl. V.2 st. 2 with čl. III.4 b"
    scope := fun s => s.matter ≠ .other ∧ s.cantonHolds = true
    exceptions := [mustTransferException]
    deontic := .permission fun _ _ => True }

/-- čl. V.2 st. 1: the same choice for every cantonal power, with the same exception from st. 2. -/
def ustavV2st1 : Norm Situation Conduct :=
  { source := ustavSrc "čl. V.2 st. 1"
    scope := fun s => s.cantonHolds = true
    exceptions := [mustTransferException]
    deontic := .permission fun _ _ => True }

/-- A municipality outside Sarajevo and Mostar whose majority people is also the canton's. -/
def witness : Situation :=
  { matter := .primarySchools, localUnit := .municipality, cantonHolds := true
    majorityInUnit := .bosniaks, majorityInCanton := .bosniaks }

/-- The canton keeps its power over primary schools. -/
def keeps : Conduct := { transferredAfter := none, withMeans := false }

theorem zakon_applies : zakon58.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp [zakon58] at he
  subst he
  simp [witness]

theorem not_must : ¬ mustTransfer witness := fun h => h.2 rfl

theorem keeps_unlawful :
    ¬ ((∃ m, keeps.transferredAfter = some m ∧ m ≤ 6) ∧ keeps.withMeans = true) := by
  simp [keeps]

/-- A canton holds the power to found, run and finance primary schools, and the majority people of a municipality on its
territory (outside Sarajevo and Mostar) is also the majority people of the canton. čl. 58 st. 2 of the law orders the
canton to transfer the power to the municipality within six months; čl. V.2 st. 2 of the Constitution leaves that to the
canton. The canton that keeps the power uses the Constitution's choice and breaks the law. A law against the
Constitution of the same legal order, neither yielding: genuine. -/
theorem conflict : GenuineConflict ustavV2st2 zakon58 := by
  refine ⟨witness, ⟨⟨⟨by decide, rfl⟩, ?_⟩, zakon_applies, keeps, trivial, keeps_unlawful⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  simp [ustavV2st2] at he
  subst he
  exact not_must

/-- The same with čl. V.2 st. 1. -/
theorem conflict_st1 : GenuineConflict ustavV2st1 zakon58 := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, zakon_applies, keeps, trivial, keeps_unlawful⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  simp [ustavV2st1] at he
  subst he
  exact not_must

/-- *Lex superior*: the Constitution is the norm to apply; that does not cure the law. -/
theorem constitution_prevails : PrevailsBy .superior ustavV2st2 zakon58 :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- Where the unit's majority people is not the canton's, the Constitution itself orders the transfer: no collision. -/
theorem no_collision_other_majority (s : Situation) (h : mustTransfer s) : ¬ Collide ustavV2st2 zakon58 s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

/-- Sarajevo and Mostar, taken out by čl. 60 at its widest. -/
theorem no_collision_sarajevo_mostar (s : Situation) (h : s.localUnit = .sarajevo ∨ s.localUnit = .mostar) :
    ¬ Collide ustavV2st2 zakon58 s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- If the law itself had moved the power, so that the canton no longer holds it, neither norm would speak. -/
theorem no_collision_if_already_moved (s : Situation) (h : s.cantonHolds = false) :
    ¬ Collide ustavV2st2 zakon58 s := by
  intro hc
  have := hc.1.1.2
  rw [h] at this
  cases this

/-- The reading not taken: 'može' only empowers the canton to transfer and says nothing of keeping the power. -/
def onlyEmpowers : Norm Situation Conduct :=
  { ustavV2st2 with
    deontic := .permission fun _ c => (∃ m, c.transferredAfter = some m ∧ m ≤ 6) ∧ c.withMeans = true }

theorem no_collision_if_only_empowered : ¬ GenuineConflict onlyEmpowers zakon58 := by
  intro ⟨_, ⟨_, _, c, hp, hn⟩, _⟩
  exact hn hp

end BihLaw.Findings.Bih2281CrossCheck
