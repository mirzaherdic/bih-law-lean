import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0458: the management board of a health institution owned by Županija Posavska: one member from the institution's health workers (ŽP Zakon o zdravstvenoj zaštiti čl. 40 st. 2, as replaced by 13/19) vs two members from the professional staff (FBiH Zakon o zdravstvenoj zaštiti čl. 64 st. 4)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti
(Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). Formalized in MH-588.

Amendment history of the cantonal text (`scripts/corpus/amendments/canton-posavski-zakon-o-zdravstvenoj-zastiti.json`).
* 6/03: the board of an institution 'u nadležnosti' of the Županija or a municipality.
* 1/13 čl. 1 replaced čl. 40 st. 2 by the federal formula: for an institution 'u vlasništvu Županije' five members,
  'osnivača - tri člana, od kojih jedan mora biti u ime Ministarstva …', 'stručnih djelatnika zdravstvenih ustanova - dva
  člana, od kojih jedan mora biti iz reda zdravstvenih djelatnika'. 1/13 čl. 9 inserted čl. 133b: 'U roku od 90 dana od
  dana stupanja na snagu ovog zakona provest će se svi oglasi za imenovanje Upravnih vijeća koja su imenovana prije
  stupanja na snagu ovog Zakona, a čiji su sastavi u suprotnosti sa odredbama ovoga Zakona.'
* 13/19 čl. 11 (issue of 4 December 2019, in force on the eighth day after publication, 13/19 čl. 21: 12 December 2019)
  replaced st. 2 again by the text read here: 'Upravno vijeće zdravstvene ustanove u nadležnosti Županije, odnosno
  Općine ima 3 - 5 članova i čine ga predstavnici: osnivača 1 - 3 (jedan do tri) člana, zdravstvenih djelatnika ustanove
  1 (jedan) član, Županijskog ministarstva 1 (jedan) član.'
* 7/26 čl. 14 (issue of 5 June 2026, in force 13 June 2026) only adds 'Grada,'.
So the cantonal rule claimed here has governed boards of the Županija's institutions since 12 December 2019. The federal
čl. 64 st. 4 is the text of 46/10 (in force on the eighth day after its publication of 2 August 2010, čl. 249).

Why neither *lex posterior* nor an express clause settles it.
* The two norms belong to two legal orders (the Federation and the canton), so *lex specialis* and *lex posterior*
  do not order them (`unsettled_of_order_ne`), and within the cantonal act the provisions of one act are never ordered by
  *lex posterior* (`docs/method.md`). Čl. 133b is a transitional clause of 1/13 ordering re-appointment of boards whose
  composition departed from the 1/13 text ('ovog Zakona': the amending law); it says nothing on which of the two laws
  prevails and, read in the current consolidation, it would order re-appointment of boards departing from the cantonal
  text, i.e. it points to the cantonal rule. It is not a clause either norm yields to.
* No clause of čl. 40 defers to federal law on composition: st. 3 'imenuje i razrješava … sukladno važećim propisima
  Federacije Bosne i Hercegovine' concerns appointment and dismissal, st. 5 'Način izbora, opoziva i mandat članova vrši
  se sukladno zakonu' the manner of selection, recall and mandate. The federal čl. 64 has no proviso for cantonal law on
  composition: st. 9 leaves to the cantonal government only 'Bliže kriterijume za imenovanje', and st. 17's 'ako ovim
  zakonom nije drugačije određeno' concerns selection, recall and mandate. So `yields` stays unset on both.
* Both laws govern the board of a canton-owned institution: the federal law's scope is all health care in the Federation
  (čl. 1) and st. 4 names institutions 'u svojini kantona', appointed by the cantonal government (st. 7). Health is a
  competence shared by the Federation and the cantons (FBiH Constitution čl. III.2 tač. b), in which 'Federalna vlast ima
  pravo utvrđivati politiku i donositi zakone' (čl. III.3 st. 3) and the cantons 'provoditi zakone' (st. 4). No priority
  clause of the Constitution is encoded (`outranks` stays unset); whether the cantonal text is void or to be harmonised
  is left open, and the collision of the two texts stands either way.

Modelling choices.
* Situation: a health institution and its owner (the Federation, the canton, both, a municipality, a city; the cantonal
  law's 'u nadležnosti Županije, Grada, odnosno Općine' is read as the institutions those units own and founded, čl. 34).
  Conduct: the board's composition, counted by whom each member represents.
* Each member represents one group. The cantonal groups are the founder (1–3), the institution's health workers (1) and
  the cantonal ministry (1); the federal ones the founder (3, one of them on behalf of the cantonal ministry) and the
  professional staff of health institutions (2, at least one of them a health worker). Read so, the founder's members
  plus the ministry's are 1+1 to 3+1 under the cantonal law and exactly 3 under the federal one, and the staff's members
  are exactly 1 under the cantonal law and exactly 2 under the federal one. A representative of the institution's
  non-medical professional staff (a lawyer, an economist) is in none of the cantonal groups, and a member cannot sit for
  the founder and for the staff at once. That reading decides the claim: it is stated in `explanation`.
* 'od kojih jedan mora biti …' (federal) is read as 'at least one'; the cantonal '1 (jedan) član' as exactly one.
* Two legal orders, neither yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0458

open BihLaw

/-- Who owns (and founded) the health institution (cantonal law čl. 34, čl. 40 st. 2; federal law čl. 64 st. 2–5). -/
inductive Owner where
  | federation
  | canton
  | cantonAndFederation
  | municipality
  | city
  deriving DecidableEq, Repr

/-- A public health institution whose management board is appointed. -/
structure Institution where
  owner : Owner
  deriving Repr

/-- The board, counted by whom each member represents. -/
structure Board where
  /-- Members representing the founder, other than the one(s) sitting for the cantonal ministry. -/
  founder : Nat
  /-- Members representing (sitting on behalf of) the cantonal ministry of health. -/
  ministry : Nat
  /-- Members representing the institution's professional staff (health workers or others). -/
  staff : Nat
  /-- Of `staff`, those who are health workers. -/
  staffHealth : Nat
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal law čl. 40 st. 2 (13/19, 7/26): "Upravno vijeće zdravstvene ustanove u nadležnosti Županije, Grada, odnosno
Općine ima 3 - 5 članova i čine ga predstavnici: osnivača 1 - 3 (jedan do tri) člana, zdravstvenih djelatnika ustanove 1
(jedan) član, Županijskog ministarstva 1 (jedan) član."

Conditions encoded: an institution owned by the Županija, a city or a municipality. Compliant: one to three founder's
members, one member of the ministry, one member for the staff, a health worker. -/
def cantonalBoard : Norm Institution Board :=
  { source := cantonSrc "čl. 40 st. 2"
    scope := fun i => i.owner = .canton ∨ i.owner = .city ∨ i.owner = .municipality
    deontic := .duty fun _ b =>
      1 ≤ b.founder ∧ b.founder ≤ 3 ∧ b.ministry = 1 ∧ b.staff = 1 ∧ b.staffHealth = 1 }

/-- Federal law čl. 64 st. 4: "Upravni odbor zdravstvene ustanove u svojini kantona ima pet članova i čine ga
predstavnici: • osnivača - tri člana, od kojih jedan mora biti u ime kantonalnog ministarstva, • stručnih radnika
zdravstvenih ustanova - dva člana, od kojih jedan mora biti iz reda zdravstvenih radnika."

Conditions encoded: an institution owned by the canton (alone; joint ownership with the Federation is st. 3). Compliant:
three founder's members, at least one of them for the cantonal ministry; two members for the staff, at least one of
them a health worker. -/
def federalCantonalBoard : Norm Institution Board :=
  { source := fbihSrc "čl. 64 st. 4"
    scope := fun i => i.owner = .canton
    deontic := .duty fun _ b =>
      b.founder + b.ministry = 3 ∧ 1 ≤ b.ministry ∧ b.staff = 2 ∧ 1 ≤ b.staffHealth ∧ b.staffHealth ≤ b.staff }

/-- Federal law čl. 64 st. 5: "Upravni odbor zdravstvene ustanove u svojini opštine ima tri člana i čine ga
predstavnici: • osnivača - jedan član; • stručnih radnika zdravstvene ustanove - jedan član; • kantonalnog ministarstva -
jedan član." (control) -/
def federalMunicipalBoard : Norm Institution Board :=
  { source := fbihSrc "čl. 64 st. 5"
    scope := fun i => i.owner = .municipality
    deontic := .duty fun _ b => b.founder = 1 ∧ b.staff = 1 ∧ b.ministry = 1 ∧ b.staffHealth ≤ b.staff }

/-- Witness: the Županijska bolnica Orašje, founded and owned by the Županija. -/
def witness : Institution := { owner := .canton }

theorem collide_of (i : Institution) (h : i.owner = .canton) :
    Collide cantonalBoard federalCantonalBoard i :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl h), Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨⟨_, _, _, hs, _⟩, ⟨_, _, hs', _⟩⟩ => by omega⟩

theorem collide : Collide cantonalBoard federalCantonalBoard witness := collide_of witness rfl

/-- The witness in words: in 2026 the Vlada Županije Posavske appoints the management board of the Županijska bolnica
Orašje, a health institution the Županija founded and owns. Under the cantonal law čl. 40 st. 2 exactly one member
represents the institution's staff (a health worker), next to one to three members of the founder and one of the
cantonal ministry. Under the federal law čl. 64 st. 4 two members represent the professional staff, next to three of the
founder (one for the cantonal ministry). No board has both one and two staff members. The norms are of two legal orders
and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonalBoard federalCantonalBoard :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for an institution of a municipality the cantonal rule and the federal st. 5 can be met together (founder
1, ministry 1, staff 1, a health worker); nothing collides. -/
theorem municipal_compatible (i : Institution) : ¬ Collide cantonalBoard federalMunicipalBoard i := by
  intro ⟨_, _, h⟩
  exact h ⟨1, 1, 1, 1⟩ ⟨⟨by decide, by decide, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, by decide⟩⟩

/-- Control: an institution owned by the Federation (or jointly with it) is under neither norm of the claim. -/
theorem no_collision_federal (i : Institution) (h : i.owner = .federation ∨ i.owner = .cantonAndFederation) :
    ¬ Collide cantonalBoard federalCantonalBoard i := by
  intro ⟨_, ⟨hf, _⟩, _⟩
  have hf' : i.owner = .canton := hf
  rcases h with h | h <;> rw [hf'] at h <;> exact Owner.noConfusion h

end BihLaw.Findings.Bih0458
