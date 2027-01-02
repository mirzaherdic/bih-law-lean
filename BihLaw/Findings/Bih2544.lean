import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2544: pay base of ministers and other officials in 2027 after a late budget: the base of 2027 (decision 86/26 čl. 4 st. 3) vs the base of 2024 (pay law čl. 7c)

Formalized in MH-3884. Text of the law: the Parliamentary Assembly's unofficial consolidation to 30/25 with 41/26 applied in `corpus/`.

Decision of the Council of Ministers on the base for 2027 (86/26):
* čl. 2: the base for 2027 is 785,50 KM.
* čl. 4 st. 3: 'ukoliko budžet za narednu fiskalnu godinu ne bude usvojen do 31. decembra tekuće godine, osnovica za obračun plaće utvrđena shodno
  odredbama ove odluke za imenovana lica navedena u članu 7. stav (6) Zakona … primjenjivat će se tek od narednog mjeseca od dana usvajanja budžeta
  institucija BiH i međunarodnih obaveza BiH za 2027. godinu.'

Pay law čl. 7c (20/25): 'Izuzetno od člana 7. ovog zakona, za obračun plaća budžetskih korisnika, i to za radna mjesta: …, ministar i zamjenik ministra,
koristit će se osnovica iz 2024. godine.' No end date, unlike čl. 7a and 7b.

**Čl. 7c is in force beside čl. 7 st. 6**, as read in BIH-2514: 41/26 rewrote čl. 7 st. 4 to 6 and left čl. 7c standing. An inference; read as ended by
the later st. 6, čl. 7c leaves no collision (`no_collision_if_7c_ended`).

**The opening words of čl. 7c do not settle the pair.** Inside the law they take its posts out of čl. 7 (BIH-2514, rejected). Against the decision they say
which base the law wants; a bylaw that orders another for the same posts is contrary to the law, not displaced by it. Written as an exception of the
decision, they leave no collision (`no_collision_if_7c_limits_decision`).

**St. 3 orders the new base to be applied** from the month after the adoption; it does not only delay it. An inference; read as a delay alone, it leaves no
collision (`no_collision_if_delay_only`).
-/

namespace BihLaw.Findings.Bih2544

open BihLaw

/-- The posts of čl. 7 st. 6 of the law, in groups of its own words. -/
inductive Post where
  | presidingHouse | adviserPresidingHouse | presidingCommitteeOrClub | memberOfParliament | memberOfPresidency
  | chairOfCouncil | deputyChairOfCouncil | minister | deputyMinister
  | headOfCabinet | adviserExecutive
  /-- any other post in the institutions -/
  | other
  deriving DecidableEq, Repr

/-- The posts čl. 7 st. 6 lists. -/
def Post.inSt6 : Post → Bool
  | .other => false
  | _ => true

/-- The posts čl. 7c lists: those of st. 6 without the advisers and heads of cabinet. -/
def Post.in7c : Post → Bool
  | .other | .adviserPresidingHouse | .headOfCabinet | .adviserExecutive => false
  | _ => true

/-- The holder is elected, not appointed: 'imenovana lica' in čl. 4 st. 3 may leave these out. -/
def Post.elected : Post → Bool
  | .presidingHouse | .presidingCommitteeOrClub | .memberOfParliament | .memberOfPresidency => true
  | _ => false

/-- One monthly salary. Months are written YYYYMM. -/
structure Salary where
  post : Post
  month : Nat
  /-- the month in which the budget of the salary's year was adopted -/
  budgetAdopted : Nat
  deriving Repr

def Salary.year (s : Salary) : Nat := s.month / 100

/-- The year whose base the institution uses. -/
abbrev BaseYear := Nat

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o visini osnovice za obračun plaće zaposlenim u institucijama Bosne i Hercegovine za 2027. godinu",
    gazette := "Službeni glasnik BiH 86/26", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- Čl. 4 st. 3 with čl. 2. Conditions: a post of čl. 7 st. 6 of the law; a salary of 2027; the budget for 2027 not adopted by 31 December 2026; a month
after that of the adoption. Compliant: the base of 2027. -/
def decision : Norm Salary BaseYear :=
  { source := decisionSource "čl. 4 st. 3, čl. 2"
    enacted := 20261028
    scope := fun s => s.post.inSt6 = true ∧ s.year = 2027 ∧ 202612 < s.budgetAdopted ∧ s.budgetAdopted < s.month
    deontic := .duty fun _ b => b = 2027 }

/-- Čl. 7c. Conditions: a post it lists; a salary from December 2025 on (20/25, applied from the month after the 2025 budget, published on 21 November
2025). Compliant: the base of 2024. -/
def law : Norm Salary BaseYear :=
  { source := lawSource "čl. 7c"
    enacted := 20250412
    scope := fun s => s.post.in7c = true ∧ 202512 ≤ s.month
    deontic := .duty fun _ b => b = 2024 }

/-- They collide for every post of čl. 7c in every month of 2027 after the adoption of a late budget. -/
theorem collide_of_listed (s : Salary) (hd : decision.scope s) (hp : s.post.in7c = true) : Collide decision law s := by
  have h3 : 202612 < s.budgetAdopted := hd.2.2.1
  have h4 : s.budgetAdopted < s.month := hd.2.2.2
  have h5 : 202512 ≤ s.month := by omega
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl ⟨hp, h5⟩, ?_⟩
  intro b ⟨h1, h2⟩
  have h1' : b = 2027 := h1
  have h2' : b = 2024 := h2
  exact absurd (h1'.symm.trans h2') (by decide)

/-- A minister's salary for May 2027, with a budget adopted in March 2027 (an assumed month). -/
def witness : Salary := { post := .minister, month := 202705, budgetAdopted := 202703 }

theorem witness_scope : decision.scope witness := ⟨rfl, rfl, by decide, by decide⟩

theorem collide_witness : Collide decision law witness := collide_of_listed witness witness_scope rfl

/-- By the decision the minister's base is that of 2027, 785,50 KM; by čl. 7c it is that of 2024, 600,00 KM (decision 52/24). The post is in both lists,
and the minister is appointed, so the words 'imenovana lica' hold on either reading. A bylaw and its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_witness, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness :=
  (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) collide_witness.2.1 collide_witness.1).2

/-- Control: the advisers and heads of cabinet are not in čl. 7c, and nothing collides for them. -/
theorem no_collision_for_adviser (s : Salary) (h : s.post = .adviserExecutive ∨ s.post = .headOfCabinet ∨ s.post = .adviserPresidingHouse) :
    ¬ Collide decision law s := by
  intro hc
  have hp : s.post.in7c = true := hc.2.1.1.1
  rcases h with h | h | h <;> rw [h] at hp <;> exact Bool.noConfusion hp

/-! ## Controls: the readings not taken -/

/-- 'Imenovana lica' read as the appointed only. -/
def decisionAppointed : Norm Salary BaseYear :=
  { decision with scope := fun s => decision.scope s ∧ s.post.elected = false }

/-- The conflict does not depend on that reading. -/
theorem conflict_if_appointed_only : GenuineConflict decisionAppointed law :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨witness_scope, rfl⟩, collide_witness.2.1, collide_witness.2.2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 7c read as ended by čl. 7 st. 6 (41/26, applied from 1 January 2026) for the posts that paragraph lists. -/
def law7cEnded : Norm Salary BaseYear :=
  { law with exceptions := [{ source := lawSource "čl. 7 st. 6 (41/26), read as ending čl. 7c", holds := fun s => s.post.inSt6 = true ∧ 202601 ≤ s.month }] }

theorem no_collision_if_7c_ended (s : Salary) : ¬ Collide decision law7cEnded s := by
  intro hc
  have h3 : 202612 < s.budgetAdopted := hc.1.1.2.2.1
  have h4 : s.budgetAdopted < s.month := hc.1.1.2.2.2
  have h5 : 202601 ≤ s.month := by omega
  exact hc.2.1.2 _ (List.mem_singleton.2 rfl) ⟨hc.1.1.1, h5⟩

/-- The opening words of čl. 7c read as taking its posts out of the decision too. -/
def decisionLimited : Norm Salary BaseYear :=
  { decision with exceptions := [{ source := lawSource "čl. 7c, 'Izuzetno od člana 7. ovog zakona'", holds := law.scope }] }

theorem no_collision_if_7c_limits_decision (s : Salary) : ¬ Collide decisionLimited law s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- Čl. 4 st. 3 read as a delay alone: no base of 2027 up to the month of the adoption, and no order for the months after it. -/
def decisionDelay : Norm Salary BaseYear :=
  { decision with
    scope := fun s => s.post.inSt6 = true ∧ s.year = 2027 ∧ 202612 < s.budgetAdopted
    deontic := .duty fun s b => b = 2027 → s.budgetAdopted < s.month }

theorem no_collision_if_delay_only (s : Salary) : ¬ Collide decisionDelay law s :=
  fun h => h.2.2 2024 ⟨fun e => absurd e (by decide), rfl⟩

end BihLaw.Findings.Bih2544
