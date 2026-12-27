import BihLaw.Defeasible

/-!
# BIH-3718, second formalization (MH-2542)

Written from the claim and the articles alone. Zakon o radu u Kantonu Sarajevo čl. 2 st. 1 (first dash) has the contract with a trainee with
secondary education concluded for three months where the work is less complex; the federal Zakon o radu čl. 32 st. 3 has a contract with a
trainee concluded for a fixed term, "a najduže godinu dana".

Two questions decide the finding, and the texts leave both open:

* **Does čl. 32 st. 3 allow every term up to a year?** Read as a permission of the parties, it allows six months and the canton forbids them.
  Read as a ceiling only, three months meet both laws: `no_collision_if_only_a_ceiling`.
* **What does "ako Zakonom nije drugačije određeno" in čl. 2 st. 1 of the cantonal law refer to?** The cantonal law itself gives way to a law
  that provides otherwise. The federal labour law is a law, so on the plain words, if it does allow other terms, the cantonal rule yields to
  it and the pair is settled: `settled_if_clause_reaches_federal_labour_law`. Against this: čl. 1 names that law "Federalni zakon", and čl. 2
  does not use the name; and a clause that gave way to the general ceiling would leave the first dash nothing to say. On that reading (other
  laws only, such as those on single professions) the conflict is genuine: `conflict_if_clause_means_other_laws`.

So `GenuineConflict` holds only on one reading of each. Without a text that decides, this module does not support certification.

The federal clause "ako zakonom nije drugačije određeno" (čl. 32 st. 3) is read as not reaching a cantonal law: the federal law says "propis
kantona" where it means one (čl. 33, the next article, has "zakonom, propisom kantona ili pravilnikom o radu"). An inference; the other
reading is `settled_if_only_federal_clause_reaches_the_other_law`.
-/

namespace BihLaw.Findings.Bih3718CrossCheck

inductive Education where
  | secondary
  | higher
  deriving Repr, DecidableEq

/-- An employer concludes a contract of employment with a trainee. -/
structure Situation where
  /-- The employment is in Kanton Sarajevo. -/
  inKantonSarajevo : Bool
  /-- The person is a trainee as federal čl. 32 st. 2 defines it. -/
  trainee : Bool
  education : Education
  /-- Less complex work for which the practical knowledge can be gained in a shorter time (cantonal čl. 2 st. 1, first dash). -/
  lessComplexWork : Bool
  /-- A law on a single profession sets another length of traineeship. -/
  specialLawSetsTerm : Bool
  deriving Repr, DecidableEq

def cantonArt (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o radu u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 19/00", article }

def fedArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Both laws give way to a law that sets another term: cantonal čl. 2 st. 1 "ako Zakonom nije drugačije određeno", federal čl. 32 st. 3 "ako
zakonom nije drugačije određeno". Undisputed for a law on a single profession. -/
def specialLaw (source : Source) : Exception Situation := { source, holds := fun s => s.specialLawSetsTerm = true }

/-- Cantonal law čl. 2 st. 1: "Ugovor o radu sa pripravnikom poslodavac zaključuje, ako Zakonom nije drugačije određeno, na vrijeme od: - tri
mjeseca za pripravnike sa SSS, odnosno III i IV stepenom stručne spreme, a radi se o manje složenim poslovima za koje se praktična znanja mogu
steći u kraćem roku". Čl. 15 st. 1 tač. 1 fines the employer who agrees a longer traineeship "od zakonom predviđenog (član 2.)". The conduct is
the term in months. The clause is not applied here to the federal labour law. -/
def threeMonths : Norm Situation Nat :=
  { source := cantonArt "čl. 2 st. 1"
    scope := fun s => s.inKantonSarajevo = true ∧ s.trainee = true ∧ s.education = .secondary ∧ s.lessComplexWork = true
    exceptions := [specialLaw (cantonArt "čl. 2 st. 1")]
    deontic := .duty fun _ months => months = 3 }

/-- The same rule with the clause applied to the federal law too. -/
def threeMonthsYielding : Norm Situation Nat :=
  { threeMonths with yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law }

/-- Federal law čl. 32 st. 3: "Ugovor o radu sa pripravnikom zaključuje se na određeno vrijeme, a najduže godinu dana, ako zakonom nije
drugačije određeno." Read as leaving the term up to a year to the parties. -/
def upToAYear : Norm Situation Nat :=
  { source := fedArt "čl. 32 st. 3"
    scope := fun s => s.trainee = true
    exceptions := [specialLaw (fedArt "čl. 32 st. 3")]
    deontic := .permission fun _ months => 0 < months ∧ months ≤ 12 }

/-- A trainee with secondary education is taken on in Sarajevo for less complex work; no law on the profession sets a term. -/
def witness : Situation :=
  { inKantonSarajevo := true, trainee := true, education := .secondary, lessComplexWork := true, specialLawSetsTerm := false }

theorem collide : Collide threeMonths upToAYear witness :=
  ⟨⟨by simp [threeMonths, witness], by simp [threeMonths, specialLaw, witness]⟩,
    ⟨by simp [upToAYear, witness], by simp [upToAYear, specialLaw, witness]⟩, 6, by decide, by decide⟩

/-- On the reading that the cantonal clause means laws other than the federal labour law, and that čl. 32 st. 3 allows every term up to a year:
six months are allowed by the Federation and forbidden, under a fine, by the canton. -/
theorem conflict_if_clause_means_other_laws : GenuineConflict threeMonths upToAYear :=
  ⟨witness, collide, unsettled_of_order_ne (by simp [threeMonths, upToAYear, cantonArt, fedArt]) (fun h => h) (fun h => h)⟩

/-- On the plain words of the cantonal clause the canton's own rule gives way to the federal one. -/
theorem settled_if_clause_reaches_federal_labour_law : Settled upToAYear threeMonthsYielding := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β <;>
    simp [PrevailsBy, SameOrder, StateConstitutionOver, threeMonthsYielding, threeMonths, upToAYear, cantonArt, fedArt] at hp

/-- So on that reading there is no genuine conflict in any situation. -/
theorem not_genuine_if_clause_reaches_federal_labour_law : ¬ GenuineConflict threeMonthsYielding upToAYear :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_if_clause_reaches_federal_labour_law) h

/-- If čl. 32 st. 3 is a ceiling and allows nothing by itself, three months meet both laws everywhere. -/
theorem no_collision_if_only_a_ceiling (s : Situation) :
    ¬ Collide threeMonths { upToAYear with deontic := .duty fun _ months => 0 < months ∧ months ≤ 12 } s :=
  fun h => h.2.2 3 ⟨rfl, (by decide : 0 < 3 ∧ 3 ≤ 12)⟩

/-- If only the federal clause reached the law of the other order, the canton's rule would prevail. -/
theorem settled_if_only_federal_clause_reaches_the_other_law :
    Settled threeMonths { upToAYear with yields := fun src => src.jurisdiction = .canton "Sarajevo" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β <;> simp [PrevailsBy, SameOrder, StateConstitutionOver, threeMonths, upToAYear, cantonArt, fedArt] at hp

end BihLaw.Findings.Bih3718CrossCheck
