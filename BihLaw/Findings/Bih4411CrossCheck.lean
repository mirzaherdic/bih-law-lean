import BihLaw.Defeasible

/-!
# BIH-4411, cross-check (MH-3972)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o socijalnoj skrbi of Kanton 10 (5/98, 6/23), čl. 1–105, 231–243;
Zakon o osnovama socijalne zaštite … of the Federation (36/99 with its amendments), čl. 1–53, 97–109.

**Claim.** Notice before a discharge: at least three months (cantonal čl. 96) against at most two months (federal čl. 44).

## Readings

* 'Najviše dva mjeseca prije otpuštanja' is read as written: the notice is given when two months or less remain.
* *The conditions.* Federal čl. 44 has 'ili' between the change in the resident and the missing conditions, cantonal
  čl. 96 has 'i'. The witness meets both.
* *One notice.* `conflict` takes the notice as one act with one date. If each law only asks that some notice fall in its
  own period, a notice at three months repeated at two honours both (`no_collision_two_notices`).
* *A limit of the burden.* If 'najviše' only says how early the institution can be required to give notice, an earlier
  notice under the cantonal law breaks nothing (`no_collision_burden`). So too if the word stands for 'najmanje'.
  Federal čl. 44 gives the purpose of the notice, another placement, which an earlier notice serves better.
  No clause chooses between these readings.
* Federal čl. 8 and 49 st. 1 leave the closer regulation and the work of institutions to the cantons, but do not say
  that a canton may move a period the law itself fixes.
-/

namespace BihLaw.Findings.Bih4411CrossCheck

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article }

def fed (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom",
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article }

/-- A resident whose stay is to end. -/
structure Otpust where
  /-- The centre for social work placed the resident in a social care institution (federal čl. 42; cantonal čl. 93). -/
  smjestioCentar : Bool
  /-- Further stay has become impossible. -/
  boravakNemoguc : Bool
  /-- 'promjena u … psihofizičkim osobinama' -/
  promjenaOsobina : Bool
  /-- 'nepostojanja uvjeta za odgovarajući tretman' -/
  nemaUvjeta : Bool

/-- How long before the discharge the centre is told: whole months and the days beyond them. -/
structure Obavijest where
  mjeseci : Nat
  dana : Nat

def Obavijest.najmanjeTri (o : Obavijest) : Prop := 3 ≤ o.mjeseci
def Obavijest.najviseDva (o : Obavijest) : Prop := o.mjeseci < 2 ∨ (o.mjeseci = 2 ∧ o.dana = 0)

def uvjetiK10 (s : Otpust) : Prop :=
  s.smjestioCentar = true ∧ s.boravakNemoguc = true ∧ s.promjenaOsobina = true ∧ s.nemaUvjeta = true

def uvjetiFed (s : Otpust) : Prop :=
  s.smjestioCentar = true ∧ s.boravakNemoguc = true ∧ (s.promjenaOsobina = true ∨ s.nemaUvjeta = true)

/-- Cantonal čl. 96: "Ako je daljni korisnikov boravak u ustanovi postao nemoguć, zbog promjena u psihofizičkim
osobinama i ne postojanju uvijeta za odgovarajući tretman, ustanova je obvezna, najmanje 3 mjeseca prije otpuštanja
korisnika, obavijestiti Centar za socijalnu skrb koji je donio odluku o smještaju, …" -/
def najmanjeTriMjeseca : Norm Otpust Obavijest :=
  { source := k10 "čl. 96", scope := uvjetiK10, deontic := .duty fun _ o => o.najmanjeTri }

/-- Federal čl. 44: "Ako je dalji boravak lica smještenog u ustanovu postao nemoguć zbog promjena u njegovim
psihofizičkim osobinama ili zbog nepostojanja uvjeta za odgovarajući tretman, ustanova je dužna, najviše dva mjeseca
prije otpuštanja tog lica, obavijestiti centar za socijalni rad koji je donio odluku o njegovom smještaju, …" -/
def najviseDvaMjeseca : Norm Otpust Obavijest :=
  { source := fed "čl. 44", scope := uvjetiFed, deontic := .duty fun _ o => o.najviseDva }

def witness : Otpust :=
  { smjestioCentar := true, boravakNemoguc := true, promjenaOsobina := true, nemaUvjeta := true }

/-- A resident placed by the centre has changed so much that the home can no longer treat them, and it lacks the
conditions: both articles govern. One notice cannot come three months or more before the discharge and two months or
less before it. The laws are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict najmanjeTriMjeseca najviseDvaMjeseca := by
  refine ⟨witness, ⟨⟨by simp [najmanjeTriMjeseca, uvjetiK10, witness], by simp [najmanjeTriMjeseca]⟩,
    ⟨by simp [najviseDvaMjeseca, uvjetiFed, witness], by simp [najviseDvaMjeseca]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [najmanjeTriMjeseca, najviseDvaMjeseca, k10, fed]) (fun h => h) (fun h => h)⟩
  intro o ⟨h1, h2⟩
  simp only [Obavijest.najmanjeTri, Obavijest.najviseDva] at h1 h2
  omega

/-- The same duties over all notices the institution gives, each asking only for some notice in its period. -/
def k10Niz : Norm Otpust (List Obavijest) :=
  { source := k10 "čl. 96", scope := uvjetiK10, deontic := .duty fun _ l => ∃ o ∈ l, o.najmanjeTri }

def fedNiz : Norm Otpust (List Obavijest) :=
  { source := fed "čl. 44", scope := uvjetiFed, deontic := .duty fun _ l => ∃ o ∈ l, o.najviseDva }

/-- Read so, a notice at three months and again at two honours both. -/
theorem no_collision_two_notices (s : Otpust) : ¬ Collide k10Niz fedNiz s := by
  intro ⟨_, _, h⟩
  exact h [⟨3, 0⟩, ⟨2, 0⟩]
    ⟨⟨⟨3, 0⟩, by simp, by simp [Obavijest.najmanjeTri]⟩, ⟨⟨2, 0⟩, by simp, by simp [Obavijest.najviseDva]⟩⟩

/-- Federal čl. 44 if it only bounds what can be asked: notice at two months or any earlier time complies. -/
def fedTeret : Norm Otpust Obavijest :=
  { najviseDvaMjeseca with deontic := .duty fun _ o => 2 ≤ o.mjeseci }

theorem no_collision_burden (s : Otpust) : ¬ Collide najmanjeTriMjeseca fedTeret s := by
  intro ⟨_, _, h⟩
  exact h ⟨3, 0⟩ ⟨by simp [Obavijest.najmanjeTri], by simp⟩

end BihLaw.Findings.Bih4411CrossCheck
