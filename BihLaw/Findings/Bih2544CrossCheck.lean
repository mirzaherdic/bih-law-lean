import BihLaw.Defeasible

/-!
# BIH-2544, second formalization (MH-3979)

Written from the claim and the articles alone. The Council of Ministers' decision on the pay base for 2027 (785,50 KM, čl. 2) has it applied to the
"imenovana lica navedena u članu 7. stav (6)" of the state pay law from the month after the adoption of a late budget (čl. 4 st. 3). The law's čl. 7c,
inserted by 20/25, has the base of 2024 used for most of those posts.

What the result rests on:

* **The decision orders its own base for the posts of čl. 7 st. 6**, among them every post of čl. 7c. If čl. 4 st. 3 only set a date and left the
  amount to the law, using the base of 2024 would keep both (`no_collision_if_only_date`). An inference: the words are "osnovica … utvrđena
  shodno odredbama ove odluke … primjenjivat će se".
* **'Imenovana lica'** is read for the witness, a minister, whom the law itself classes among 'izabrana i imenovana lica' (čl. 10). Whether members of
  parliament and of the Presidency, who are elected, are meant too does not change the result.
* **'Izuzetno od člana 7. ovog zakona' (čl. 7c)** is an exception inside the law. It orders the law's own articles, not a decision that fixes another
  base; the decision has no clause that gives way to čl. 7c.
* **Čl. 7c has no end date**, unlike čl. 7a and 7b.
* Advisers and chiefs of cabinet stand in čl. 7 st. 6 and not in čl. 7c: nothing collides for them (`no_collision_for_advisers`).
* Whether the budget for 2027 is late is not in the corpus; the norms speak of the case that it is.
-/

namespace BihLaw.Findings.Bih2544CrossCheck

inductive Post where
  /-- Posts both in čl. 7 st. 6 and in čl. 7c, held by appointment: chair and deputy chairs of the Council of Ministers, ministers, deputies. -/
  | councilOrMinister
  /-- Posts in both lists held by election: members of the Presidency and of the Parliamentary Assembly, its chairs. -/
  | elected
  /-- Posts only in čl. 7 st. 6: chiefs of cabinet and advisers. -/
  | cabinetOrAdviser
  | other
  deriving Repr, DecidableEq

/-- The pay of one post for one month. -/
structure Situation where
  /-- Paid from the budget of the institutions of BiH (law čl. 1; čl. 7c 'budžetskih korisnika'). -/
  budgetInstitution : Bool
  post : Post
  year : Nat
  /-- The month worked, 1 to 12. -/
  month : Nat
  /-- The budget of `year` was adopted by 31 December of the year before. -/
  budgetInTime : Bool
  /-- The month of adoption, counted from January of `year`, where the budget is late. -/
  adoptionMonth : Nat
  deriving Repr, DecidableEq

/-- The pay base of a year, in fening: 600,00 KM for 2024 (decision of 4 July 2024, čl. 2) and 785,50 KM for 2027 (decision 86/26, čl. 2). -/
def base2024 : Nat := 60000
def base2027 : Nat := 78550

def payLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

def baseDecision (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o visini osnovice za obračun plaće zaposlenim u institucijama Bosne i Hercegovine za 2027. godinu"
    gazette := "Službeni glasnik BiH 86/26", article }

/-- Čl. 4 st. 3: "… ukoliko budžet za narednu fiskalnu godinu ne bude usvojen do 31. decembra tekuće godine, osnovica za obračun plaće utvrđena
shodno odredbama ove odluke za imenovana lica navedena u članu 7. stav (6) Zakona o plaćama i naknadama u institucijama BiH primjenjivat će se
tek od narednog mjeseca od dana usvajanja budžeta". Čl. 2: 785,50 KM. The conduct is the base used for the month's pay. Made on 28 October
2026. -/
def newBase : Norm Situation Nat :=
  { source := baseDecision "čl. 4 st. 3; čl. 2", enacted := 20261028
    scope := fun s =>
      s.budgetInstitution = true ∧ s.post ≠ .other ∧ s.year = 2027 ∧ s.budgetInTime = false ∧ s.adoptionMonth < s.month
    deontic := .duty fun _ c => c = base2027 }

/-- Čl. 7c: "Izuzetno od člana 7. ovog zakona, za obračun plaća budžetskih korisnika, i to za radna mjesta: … poslanici i delegati …, član
Predsjedništva …, predsjedavajući Vijeća ministara, zamjenik predsjedavajućeg Vijeća ministara, ministar i zamjenik ministra, koristit će se osnovica
iz 2024. godine." Inserted by 20/25 (in force 12 April 2025), applied from the month after the adoption of the budget for 2025, whose law was
published on 21 November 2025; only years from 2026 are modelled. -/
def baseOf2024 : Norm Situation Nat :=
  { source := payLaw "čl. 7c", enacted := 20250412
    scope := fun s => s.budgetInstitution = true ∧ (s.post = .councilOrMinister ∨ s.post = .elected) ∧ 2026 ≤ s.year
    deontic := .duty fun _ c => c = base2024 }

theorem unsettled : ¬ Settled newBase baseOf2024 ∧ ¬ Settled baseOf2024 newBase :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A minister's pay for July 2027, where the budget for 2027 is adopted in May 2027. -/
def witness : Situation :=
  { budgetInstitution := true, post := .councilOrMinister, year := 2027, month := 7, budgetInTime := false, adoptionMonth := 5 }

/-- July comes after the month of adoption, so the decision has the minister's pay counted from 785,50 KM; čl. 7c names ministers
and has it counted from 600,00 KM. One month's pay has one base. -/
theorem conflict : GenuineConflict newBase baseOf2024 := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, unsettled⟩
  · exact ⟨rfl, by decide, rfl, rfl, by decide⟩
  · exact ⟨rfl, Or.inl rfl, by decide⟩
  · rintro c ⟨h1, h2⟩
    have h : base2027 = base2024 := Eq.trans (Eq.symm h1) h2
    exact absurd h (by decide)

/-- Chiefs of cabinet and advisers are not named in čl. 7c. -/
theorem no_collision_for_advisers (s : Situation) (h : s.post = .cabinetOrAdviser) : ¬ Collide newBase baseOf2024 s := by
  rintro ⟨_, ⟨⟨_, hp, _⟩, _⟩, _⟩
  rcases hp with hp | hp <;> rw [h] at hp <;> cases hp

/-- Control: čl. 4 st. 3 read as a date only: before it the base of 2027 is not used, after it the base the law gives the post. -/
def dateOnly : Norm Situation Nat := { newBase with deontic := .duty fun s c => s.month ≤ s.adoptionMonth → c ≠ base2027 }

theorem no_collision_if_only_date (s : Situation) : ¬ Collide dateOnly baseOf2024 s :=
  fun ⟨_, _, h⟩ => h base2024 ⟨fun _ => by decide, rfl⟩

end BihLaw.Findings.Bih2544CrossCheck
