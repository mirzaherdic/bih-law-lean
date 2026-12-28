import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2620: a vacant post in an institution of BiH within a year after an employee left as surplus: no other person with the same qualification (KU čl. 15 st. 2) vs the surplus employee of another institution is placed on it (ZoR čl. 87 st. 3)

Formalized in MH-2664.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"):
* čl. 15 st. 1: 'Ako zaposlenom prestane radni odnos zbog prekobrojnosti, ima pravo na otpremninu u skladu sa zakonom.' St. 2: 'Poslodavac ne može u roku od jedne godine od prestanka radnog
  odnosa zaposlenom iz stava (1) ovog člana, zaposliti drugo lice koje ima istu kvalifikaciju, ispunjava posebne uslove ili stepen stručne spreme.'
* čl. 4 st. 1: the employer is the institution that employs the person.
* čl. 8: 'Prijem, raspoređivanje i prestanak rada zaposlenog u institucijama Bosne i Hercegovine vrši se u skladu sa zakonima koji regulišu radnopravni status zaposlenih …'

Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23; unofficial consolidated text; "ZoR"):
* čl. 87 st. 3: 'Ako je Pravilnikom poslodavca ukinuto radno mjesto, zaposlenik, koji je radio na tom radnom mjestu, bez javnog oglasa postavlja se na drugo upražnjeno radno mjesto koje odgovara
  njegovoj stručnoj spremi kod drugog poslodavca na istom nivou.'
* čl. 8 st. 7: a vacant post is filled where possible 'prijemom zaposlenika, koji je odlukom drugog poslodavca stavljen na raspolaganje'.
* čl. 88 st. 1: who is not placed is put at disposal. It says what follows when no post is found, and does not free from the placement where there is one.

Modelling choices.
* Situation: institution A has a vacant post; B, another employer, has an employee whose post its rulebook abolished. The placement reaches A because the post is A's.
* Conduct: where B's employee goes. The law is met by any matching vacancy, so another one elsewhere removes the clash.
* The three alternatives of čl. 15 st. 2 (the same qualification, the special conditions, the degree) are three fields. A year is 365 days, far from the witness.

Priority: an agreement regulates rights 'u skladu sa zakonom i drugim propisima' (ZoR čl. 91 st. 1), so it stands below the law. KU čl. 5 st. 1 and čl. 8 are not read as priority clauses:
čl. 8 orders conformity ('u skladu sa zakonima') as every agreement must have it, and says nothing about a contrary rule of the agreement. The other reading is a control.
-/

namespace BihLaw.Findings.Bih2620

open BihLaw

/-- A vacant post at institution A and an employee of institution B. -/
structure Vacancy where
  /-- an employee of A left as surplus ('zbog prekobrojnosti') -/
  surplusLeft : Bool
  /-- days since that employment ended -/
  daysSince : Nat
  /-- B's employee has the same qualification as the one who left -/
  sameQualification : Bool
  /-- … meets the special conditions -/
  meetsSpecialConditions : Bool
  /-- … has the degree -/
  sameDegree : Bool
  /-- B's rulebook abolished the post the employee worked on -/
  postAbolished : Bool
  /-- A's post is vacant and matches the employee's 'stručna sprema' -/
  matchesPost : Bool
  /-- A is on the same level as B ('na istom nivou') -/
  sameLevel : Bool
  /-- a third employer on that level has a matching vacant post too -/
  otherVacancy : Bool
  deriving DecidableEq, Repr

/-- Where B's employee is placed. -/
inductive Placement where
  | atA
  | atThird
  | nowhere
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o radu u institucijama Bosne i Hercegovine"

def kuSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article }

def zorSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- KU čl. 15 st. 2 (quoted above).

Conditions: an employee of A left as surplus less than a year ago; the other person has the same qualification, meets the special conditions or has the degree. Compliant: A does not employ that person. -/
def agreement : Norm Vacancy Placement :=
  { source := kuSource "čl. 15 st. 2"
    scope := fun v => v.surplusLeft = true ∧ v.daysSince < 365 ∧
      (v.sameQualification = true ∨ v.meetsSpecialConditions = true ∨ v.sameDegree = true)
    deontic := .duty fun _ c => c ≠ .atA }

/-- ZoR čl. 87 st. 3 (quoted above).

Conditions: B's rulebook abolished the employee's post; A, on the same level, has a vacant post that matches the employee's degree. Compliant: the employee is placed on such a post, at A or where else there is one. -/
def law : Norm Vacancy Placement :=
  { source := zorSource "čl. 87 st. 3"
    scope := fun v => v.postAbolished = true ∧ v.matchesPost = true ∧ v.sameLevel = true
    deontic := .duty fun v c => c = .atA ∨ (c = .atThird ∧ v.otherVacancy = true) }

/-- Where both apply and A's is the only matching vacancy, no placement meets both. -/
theorem collide_of_only_vacancy (v : Vacancy) (ha : agreement.scope v) (hl : law.scope v) (h : v.otherVacancy = false) :
    Collide agreement law v := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hl, ?_⟩
  intro c ⟨hn, hc⟩
  rcases hc with hc | ⟨_, hc⟩
  · exact hn hc
  · rw [h] at hc; exact Bool.noConfusion hc

/-- A lawyer left A as surplus 180 days ago; A has a vacant post for a lawyer, the only one, when B abolishes the post of its lawyer. -/
def witness : Vacancy :=
  { surplusLeft := true, daysSince := 180, sameQualification := true, meetsSpecialConditions := true, sameDegree := true,
    postAbolished := true, matchesPost := true, sameLevel := true, otherVacancy := false }

/-- Institution A ended a lawyer's employment as surplus half a year ago and now has the only vacant post for a lawyer when institution B abolishes its lawyer's post: the law places B's lawyer on it, the
agreement forbids A to employ another person with the same qualification. The agreement stands below the law and neither gives way, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_only_vacancy witness ⟨rfl, by decide, Or.inl rfl⟩ ⟨rfl, rfl, rfl⟩ rfl,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: another matching vacancy meets both. -/
theorem no_collision_if_other_vacancy (v : Vacancy) (h : v.otherVacancy = true) : ¬ Collide agreement law v :=
  fun hc => hc.2.2 .atThird ⟨fun e => Placement.noConfusion e, Or.inr ⟨rfl, h⟩⟩

/-- Control, the other reading of 'zaposliti': placing an employee of the institutions of BiH is a transfer and employs nobody, so the ban does not speak of it. -/
def agreementHiringOnly : Norm Vacancy Placement :=
  { agreement with deontic := .duty fun _ _ => True }

theorem no_collision_if_placement_is_transfer (v : Vacancy) : ¬ Collide agreementHiringOnly law v :=
  fun hc => hc.2.2 .atA ⟨trivial, Or.inl rfl⟩

/-- Control, the other reading of KU čl. 8 (or čl. 5 st. 1): the ban gives way to the laws on hiring and placement. -/
def agreementYields : Norm Vacancy Placement :=
  { agreement with yields := fun src => src.act = lawAct }

theorem settled_if_yields : Settled law agreementYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | posterior => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact Rank.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2620
