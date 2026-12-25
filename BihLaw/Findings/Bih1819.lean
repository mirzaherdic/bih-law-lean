import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1819: leadership of the Assembly of Hercegovačko-neretvanski kanton: a president and one deputy president (Ustav HNK čl. 30 st. 1) vs a chair and two deputies, one from each constituent people's club (Ustav Federacije BiH čl. V.7 st. 3 to 5)

Formalized in MH-1330.

Ustav Hercegovačko-neretvanskog kantona, čl. 30:
* st. 1: 'Skupština Kantona ima predsjednika i zamjenika predsjednika, koji se biraju između poslanika Skupštine.'
* st. 2: 'Predsjednik i zamjenik predsjednika Skupštine ne mogu biti iz istog konstitutivnog naroda.'

Ustav Federacije Bosne i Hercegovine, čl. V.7:
* st. 2: 'Klub delegata konstitutivnog naroda formira se uz uslov da postoji najmanje jedan delegat tog konstitutivnog naroda u
  zakonodavnom organu kantona.'
* st. 3: 'Svaki klub delegata predlaže jednog kandidata iz reda svojih članova za izbor na mjesto predsjedavajućeg ili zamjenika
  predsjedavajućeg, koje potvrđuje zakonodavni organ kantona.'
* st. 4: '… Ako jedan konstitutivni narod nije zastupljen u zakonodavnom organu, jedno od mjesta zamjenika predsjedavajućeg ostaje
  upražnjeno.'
* st. 5: 'Tri kandidata koja potvrdi skupština kantona odlučuju između sebe ko će biti predsjedavajući.'

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette. Čl. 30 was not
before the Constitutional Court of the Federation in U-48/17 (56/18).

Modelling choices.
* Situation: how many deputies of each constituent people the Assembly has. Conduct: who holds the office of president (chair) and
  who those of deputy president. 'Predsjednik' and 'predsjedavajući' are the same office.
* **'Zamjenika predsjednika' is one deputy.** Čl. 30 st. 1 sets up the offices, in the singular; st. 2 bars only 'predsjednik i zamjenik
  predsjednika' from being of one people, which has no rule for a third holder, and čl. 53 names 'predsjednik i zamjenik predsjednika Skupštine' in the
  singular too, beside 'ministri i njihovi zamjenici'. Read as a least number, both can be met (`no_collision_if_at_least_one`).
* **One office for each club.** St. 3 and 5 give the candidate of every club the chair or the place of a deputy; st. 4 leaves a place empty
  only where a people has no deputies. The norm asks for no more than that each club has an office holder.
* With clubs of two peoples only, nothing collides (`no_collision_with_two_clubs`): the witness has all three.
* Two legal orders, neither text yields (`unsettled_of_order_ne`). 'Ustavi kantona moraju biti u skladu sa ovim ustavom' (čl. V.4) is `outranks`:
  it names the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih1819

/-- The people an office holder is from. -/
inductive People where
  | bosniak
  | croat
  | serb
  /-- Not of a constituent people ('ostali'). -/
  | other
  deriving Repr, DecidableEq

/-- An Assembly by the number of its deputies from each constituent people. -/
structure Assembly where
  bosniaks : Nat
  croats : Nat
  serbs : Nat
  deriving Repr, DecidableEq

/-- Čl. V.7 st. 2: a people has a club when it has at least one deputy. -/
def Assembly.HasClub (a : Assembly) : People → Prop
  | .bosniak => 1 ≤ a.bosniaks
  | .croat => 1 ≤ a.croats
  | .serb => 1 ≤ a.serbs
  | .other => False

/-- The offices of the Assembly, by the people of the holder. -/
structure Leadership where
  president : People
  deputies : List People
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Čl. 30 st. 2: president and deputy are not of the same constituent people. -/
def NotSamePeople (l : Leadership) : Prop :=
  ∀ d ∈ l.deputies, d = l.president → d = .other

/-- Ustav HNK čl. 30 st. 1, 2 (quoted above). Conditions encoded: none, every Assembly. Compliant: a president and one deputy, not of the
same constituent people. -/
def oneDeputy : Norm Assembly Leadership :=
  { source := cantonal "čl. 30 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ l => l.deputies.length = 1 ∧ NotSamePeople l }

/-- Ustav FBiH čl. V.7 st. 3 to 5 with st. 2 (quoted above). Conditions encoded: none, every cantonal legislature. Compliant: each people
with a club holds the chair or the place of a deputy. -/
def officeForEachClub : Norm Assembly Leadership :=
  { source := federal "čl. V.7 st. 3, 5"
    scope := fun _ => True
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .duty fun a l => ∀ p, a.HasClub p → p = l.president ∨ p ∈ l.deputies }

/-- With deputies of all three peoples, three candidates need offices and čl. 30 has two. -/
theorem collide_three_clubs (a : Assembly) (hb : 1 ≤ a.bosniaks) (hc : 1 ≤ a.croats) (hs : 1 ≤ a.serbs) :
    Collide oneDeputy officeForEachClub a := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro ⟨p, ds⟩ ⟨⟨hlen, _⟩, hall⟩
  obtain ⟨d, rfl⟩ := List.length_eq_one.1 hlen
  have h1 := hall .bosniak hb
  have h2 := hall .croat hc
  have h3 := hall .serb hs
  simp only [List.mem_singleton] at h1 h2 h3
  cases p <;> cases d <;> simp_all

theorem unsettled : ¬ Settled oneDeputy officeForEachClub ∧ ¬ Settled officeForEachClub oneDeputy :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Witness (illustrative numbers): 30 deputies, 14 Croat, 13 Bosniak and 3 Serb. -/
def witness : Assembly := { bosniaks := 13, croats := 14, serbs := 3 }

/-- The Assembly has clubs of all three peoples. The federal Constitution gives the candidate of each an office, a chair and two deputies;
the cantonal one has a president and one deputy, so one people is left out. -/
theorem conflict : GenuineConflict oneDeputy officeForEachClub :=
  ⟨witness, collide_three_clubs witness (by decide) (by decide) (by decide), unsettled⟩

/-- The federal norm is the one to apply (čl. V.4). -/
theorem federal_prevails : PrevailsBy .superior officeForEachClub oneDeputy :=
  ⟨.inr (.inr ⟨⟨_, rfl⟩, rfl⟩), fun h => h⟩

/-- Control: with no Serb deputies a Croat and a Bosniak in the two offices meet both texts (čl. V.7 st. 4 leaves a place empty). -/
theorem no_collision_with_two_clubs (a : Assembly) (h : a.serbs = 0) : ¬ Collide oneDeputy officeForEachClub a := by
  intro ⟨_, _, hc⟩
  refine hc ⟨.croat, [.bosniak]⟩ ⟨⟨rfl, ?_⟩, ?_⟩
  · intro d hd he
    simp only [List.mem_singleton] at hd
    subst hd
    cases he
  · intro p hp
    cases p with
    | bosniak => exact .inr (List.mem_singleton.2 rfl)
    | croat => exact .inl rfl
    | serb => exact absurd hp (by simp [Assembly.HasClub, h])
    | other => exact hp.elim

/-- Čl. 30 st. 1 read as asking for at least one deputy president. -/
def atLeastOneDeputy : Norm Assembly Leadership :=
  { oneDeputy with deontic := .duty fun _ l => 1 ≤ l.deputies.length ∧ NotSamePeople l }

/-- Control: on that reading a president and two deputies from the three peoples meet both. -/
theorem no_collision_if_at_least_one (a : Assembly) : ¬ Collide atLeastOneDeputy officeForEachClub a := by
  intro ⟨_, _, hc⟩
  refine hc ⟨.croat, [.bosniak, .serb]⟩ ⟨⟨by decide, ?_⟩, ?_⟩
  · intro d hd he
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> cases he
  · intro p hp
    cases p with
    | bosniak => exact .inr (by simp)
    | croat => exact .inl rfl
    | serb => exact .inr (by simp)
    | other => exact hp.elim

end BihLaw.Findings.Bih1819
