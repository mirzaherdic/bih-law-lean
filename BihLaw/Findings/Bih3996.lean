import BihLaw.Defeasible

/-!
# BIH-3996: pay compensation of a mother who works half time because of a child with severe developmental difficulties, Kanton Sarajevo

* FBiH, Zakon o radu (ZR; 26/16 to 39/24), čl. 69 st. 1: 'Jedan od roditelja djeteta sa težim smetnjama u razvoju (teže hendikepiranog djeteta) ima pravo da radi polovinu
  punog radnog vremena, u slučaju da se radi o samohranom roditelju ili da su oba roditelja zaposlena, pod uvjetom da dijete nije smješteno u ustanovu socijalno -
  zdravstvenog zbrinjavanja, na osnovu nalaza nadležne zdravstvene ustanove.' St. 2: 'Roditelju, koji koristi pravo iz stava 1. ovog člana, pripada pravo na naknadu plaće,
  u skladu sa zakonom.' No age of the child is named. Čl. 63 and 64 give half time until the child is one, two or three.
* Kanton Sarajevo, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KS; 38/14 to 13/25), čl. 153 st. 1: 'Ženi - majci koja u skladu sa
  propisima o radu ima pravo na rad sa polovinom punog radnog vremena, naknada plaće za polovinu radnog vremena kada ne radi, utvrđuje se u iznosu od 30% prosječne plaće.'
  St. 3: she has it 'najduže do navršene treće godine djeteta'.

**Readings taken.**

* KS čl. 153 st. 1 covers every half-time right of the labour rules, so also ZR čl. 69: it names no article and no reason. And st. 3 would limit nothing if only ZR čl. 63 and 64
  were meant, since those end by the third birthday themselves (but for a longer time the canton may set under čl. 63).
* 'U skladu sa zakonom' (ZR čl. 69 st. 2) leaves amount, payer and procedure to another law, not whether the parent has the compensation at all once the child is three.
* The compensation is the one the canton pays: for an employee outside the public service no other law names a payer.

No words decide any of the three. Each other reading removes the collision: `no_collision_if_newborn_only`, `no_collision_if_law_may_limit`, `no_collision_if_other_payer`.

**Priority.** Two legal orders, and neither norm gives way to the other unless 'u skladu sa zakonom' is such a clause (the second control).
-/

namespace BihLaw.Findings.Bih3996

open BihLaw

/-- An employed parent in Kanton Sarajevo and the child. -/
structure Parent where
  isMother : Bool
  /-- completed years of the child -/
  childYears : Nat
  /-- severe developmental difficulties, found by the competent health institution -/
  severeDifficulties : Bool
  /-- a single parent, or both parents are employed -/
  singleOrBothEmployed : Bool
  /-- the child is placed in an institution of social and health care -/
  childInInstitution : Bool
  /-- has the half-time right of ZR čl. 63 or 64 -/
  newbornHalfTime : Bool
  /-- works half time -/
  worksHalfTime : Bool
  /-- a citizen of BiH (KS čl. 6) with a year's residence in the canton (KS čl. 7 st. 1); added after the cross-check (MH-3938) -/
  citizenAndResident : Bool

/-- Who pays compensation for the half not worked. -/
structure Payment where
  byCanton : Bool
  byOther : Bool

def labourLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- The conditions of ZR čl. 69 st. 1. -/
def Right69 (s : Parent) : Prop :=
  s.severeDifficulties = true ∧ s.singleOrBothEmployed = true ∧ s.childInInstitution = false

/-- ZR čl. 69 st. 2: a parent who uses the right of st. 1 is entitled to the compensation, here from the canton. -/
def compensation : Norm Parent Payment :=
  { source := labourLaw "čl. 69 st. 1, 2", scope := fun s => Right69 s ∧ s.worksHalfTime = true
    deontic := .permission fun _ p => p.byCanton = true }

/-- KS čl. 153 st. 3 with st. 1: for a mother with a half-time right `halfTime`, working so, no compensation from the third birthday on. -/
def limitWith (halfTime : Parent → Prop) : Norm Parent Payment :=
  { source := cantonal "čl. 153 st. 1, 3", scope := fun s => s.isMother = true ∧ halfTime s ∧ s.worksHalfTime = true ∧ s.citizenAndResident = true
    deontic := .duty fun s p => 3 ≤ s.childYears → p.byCanton = false }

/-- The reading taken: every half-time right of the labour rules. -/
def limit : Norm Parent Payment := limitWith fun s => s.newbornHalfTime = true ∨ Right69 s

/-- A single mother of a child of six with severe developmental difficulties who lives at home; she works half time at a private company in Sarajevo. -/
def mother : Parent :=
  { isMother := true, childYears := 6, severeDifficulties := true, singleOrBothEmployed := true, childInInstitution := false
    newbornHalfTime := false, worksHalfTime := true, citizenAndResident := true }

/-- The labour law gives her the compensation while she works half time under čl. 69; the cantonal law, which covers her because she has a half-time right under the labour rules, ended it
when the child turned three. -/
theorem conflict : GenuineConflict compensation limit :=
  ⟨mother,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, rfl, rfl⟩, rfl, rfl⟩,
      ⟨true, false⟩, rfl, fun h => Bool.noConfusion (h (by decide))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If KS čl. 153 meant only the half-time work of ZR čl. 63 and 64, it would not reach a parent who has the right of čl. 69 alone. Then the canton has no rule for her: a right not
carried out, no conflict. -/
theorem no_collision_if_newborn_only (s : Parent) (h : s.newbornHalfTime = false) :
    ¬ Collide compensation (limitWith fun s => s.newbornHalfTime = true) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

/-- ZR čl. 69 st. 2 where 'u skladu sa zakonom' lets the other law end the compensation: the cantonal limit is then an exception of the right. -/
def compensationAsLawAllows : Norm Parent Payment :=
  { compensation with exceptions := [{ source := labourLaw "čl. 69 st. 2", holds := fun s => limit.applies s ∧ 3 ≤ s.childYears }] }

theorem no_collision_if_law_may_limit (s : Parent) : ¬ Collide compensationAsLawAllows limit s := by
  intro ⟨ha, hb, p, _, hn⟩
  exact hn fun hy => absurd ⟨hb, hy⟩ (ha.2 _ (List.mem_singleton.mpr rfl))

/-- ZR čl. 69 st. 2 as a duty that the parent be compensated by someone. -/
def compensatedBySomeone : Norm Parent Payment :=
  { compensation with deontic := .duty fun _ p => p.byCanton = true ∨ p.byOther = true }

/-- If another payer may give the compensation (the employer), both can be kept. -/
theorem no_collision_if_other_payer (s : Parent) : ¬ Collide compensatedBySomeone limit s :=
  fun h => h.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun _ => rfl⟩

/-- Before the third birthday nothing collides on any reading. -/
theorem no_collision_before_three (s : Parent) (h : s.childYears < 3) : ¬ Collide compensation limit s := by
  intro ⟨_, _, p, _, hn⟩
  exact hn fun hy => absurd hy (Nat.not_le.2 h)

end BihLaw.Findings.Bih3996
