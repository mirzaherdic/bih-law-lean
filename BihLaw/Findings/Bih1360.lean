import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1360: carrying out the end of employment of an employee (namještenik) in Unsko-sanski kanton for loss of citizenship while an appeal is pending: USK čl. 53 st. 2, 84 st. 1 vs FBiH Zakon o namještenicima čl. 71 st. 4

Formalized in MH-1323.

USK Zakon o državnoj službi:
* čl. 53 st. 1: the head issues the decision; st. 2: an appeal within 15 days of its receipt; 'U slučaju prestanka radnog odnosa žalba
  odlaže izvršenje rješenja, izuzev u slučajevima iz člana 52. tačka b), c), d), j) i lj).'
* čl. 52 tač. d: 'gubitkom državljanstva Bosne i Hercegovine'; tač. c: the end of the period of a fixed-term employment.
* čl. 84 st. 1: the provisions on civil servants on 'prestanak radnog odnosa' (among others) 'primjenjuju se i na namještenike …, ako ovim
  Zakonom nije drugačije propisano'. The part on employees (čl. 67 to 84) has no other rule on this appeal.

FBiH Zakon o namještenicima (ZN):
* čl. 71 st. 1: a decision is issued on the end of employment 'iz bilo kog razloga navedenog u članu 70.'; st. 3: an appeal within 15 days;
  st. 4: 'Izjavljena žalba odlaže izvršenje rješenja, osim u slučajevima iz člana 70. stav (1) tačke 4), 9) i 10).'
* čl. 70 st. 1 tač. 5: 'gubitkom državljanstva Bosne i Hercegovine – na dan pravomoćnosti rješenja o gubitku tog državljanstva'.

Does the day fixed in tač. 5 take the head's decision out of čl. 71 st. 4? No.
* St. 1 requires a decision for every ground of čl. 70, and st. 4 holds back every such decision but three.
* Tač. 9 fixes its own day too ('na dan stupanja na izvršenje kazne zatvora'), and tač. 10 as well; st. 4 excepts them by name. Were a fixed
  day enough, both exceptions would be idle (`other_reading_idle`).
* Two matters are kept apart: the day from which employment counts as ended, and what the head does on the decision meanwhile (taking the
  employee off the post and the pay list). St. 4 governs the second. The first may still date back to tač. 5's day if the appeal fails.
The other reading is proved as a control (`no_collision_other_reading`).

ZN binds the canton by its own čl. 1 as long as the Constitutional Court of FBiH has not found ZN itself unconstitutional (settled in
MH-937 and MH-1008; corpus/notes/fbih--labour-and-civil-service.md). The reasons of U-27/09 (34/10) would fit ZN; if the Court applied
them to it, this pair would fall.

Modelling choices.
* Bodies of the canton itself only: for cities, municipalities and other services USK čl. 93 applies the law 'ako posebnim zakonom nije
  drugačije propisano'.
* 'Izuzev' in USK čl. 53 st. 2 lets the head carry the decision out; it is a permission. Read as a duty it collides too (`collide_as_duty`).
* The excepted cases are the scope of the cantonal permission, since they are what it governs. Tač. lj (a ban on the occupation) is left out:
  ZN čl. 70 has no such ground.
* For loss of citizenship the federal norm is taken only once the decision on the loss is legally final, as tač. 5 requires.
* Priority: two legal orders, and neither text gives way to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1360

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The ground on which employment ends: ZN čl. 70 st. 1 (USK čl. 52). -/
inductive Ground where
  /-- tač. 3 (tač. c) -/
  | fixedTermExpiry
  /-- tač. 4 (tač. b) -/
  | ageAndService
  /-- tač. 5 (tač. d) -/
  | lossOfCitizenship
  /-- tač. 8 (tač. i) -/
  | twoNegativeRatings
  /-- tač. 9 (tač. j) -/
  | prison
  /-- tač. 10 (tač. k) -/
  | disciplinary
  deriving DecidableEq, Repr

/-- A decision of the head ending an employment. -/
structure Ending where
  /-- An administration body of the canton itself (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- 'namještenik' -/
  employee : Bool
  ground : Ground
  /-- The decision on the loss of citizenship is legally final (ZN čl. 70 st. 1 tač. 5: 'pravomoćnost'). -/
  lossFinal : Bool
  /-- Days from the receipt of the head's decision to the appeal. -/
  appealDay : Nat
  /-- The appeal is not decided yet. -/
  pending : Bool
  deriving DecidableEq, Repr

/-- Whether the head carries the decision out while the appeal is pending. -/
structure Execution where
  carriedOut : Bool
  deriving DecidableEq, Repr

/-- The cases of USK čl. 53 st. 2 that ZN čl. 70 has too: čl. 52 tač. b, c, d and j. -/
def cantonalCase (g : Ground) : Prop :=
  g = .ageAndService ∨ g = .fixedTermExpiry ∨ g = .lossOfCitizenship ∨ g = .prison

/-- USK čl. 53 st. 2 through čl. 84 st. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; a decision ending the employment on one of the named grounds; an appeal within 15
days, pending. Allows: carrying the decision out. -/
def cantonal : Norm Ending Execution :=
  { source := uskSource "čl. 53 st. 2"
    enacted := 20170816
    scope := fun e => e.cantonalBody = true ∧ e.employee = true ∧ cantonalCase e.ground ∧ e.appealDay ≤ 15 ∧ e.pending = true
    deontic := .permission fun _ x => x.carriedOut = true }

/-- ZN čl. 71 st. 4: 'osim u slučajevima iz člana 70. stav (1) tačke 4), 9) i 10)'. -/
def excepted : Exception Ending :=
  { source := znSource "čl. 71 st. 4"
    holds := fun e => e.ground = .ageAndService ∨ e.ground = .prison ∨ e.ground = .disciplinary }

/-- ZN čl. 71 st. 4 with čl. 1, 70 st. 1 and 71 st. 1 and 3 (quoted above).

Conditions encoded: a body of the canton; an employee; for loss of citizenship, a legally final decision on it; an appeal within 15 days,
pending; the three excepted grounds. Compliant: the decision is not carried out. -/
def federal : Norm Ending Execution :=
  { source := znSource "čl. 71 st. 4"
    enacted := 20050816
    scope := fun e => e.cantonalBody = true ∧ e.employee = true ∧ (e.ground = .lossOfCitizenship → e.lossFinal = true) ∧
      e.appealDay ≤ 15 ∧ e.pending = true
    exceptions := [excepted]
    deontic := .duty fun _ x => x.carriedOut = false }

theorem federal_applies {e : Ending} (h : federal.scope e) (hx : ¬ excepted.holds e) : federal.applies e := by
  refine ⟨h, ?_⟩
  intro x hm
  cases hm with
  | head => exact hx
  | tail _ hm => cases hm

/-- Every timely pending appeal on a ground the canton excepts and the Federation does not collides: loss of citizenship, and the end of
a fixed term. -/
theorem collide (e : Ending) (hc : cantonal.scope e) (hf : federal.scope e) (hx : ¬ excepted.holds e) :
    Collide cantonal federal e :=
  ⟨Norm.applies_of_no_exceptions rfl hc, federal_applies hf hx, ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

/-- Witness: a legally final decision says the employee has lost the citizenship of BiH; the head ends the employment; the employee appeals
on day 10; the appeal is pending. -/
def witness : Ending :=
  { cantonalBody := true, employee := true, ground := .lossOfCitizenship, lossFinal := true, appealDay := 10, pending := true }

/-- In the witness the cantonal law lets the head carry the decision out at once (čl. 52 tač. d is among its exceptions); ZN holds it back
until the Board decides (čl. 70 st. 1 tač. 5 is not among its three). -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness,
    collide witness ⟨rfl, rfl, Or.inr (Or.inr (Or.inl rfl)), by decide, rfl⟩ ⟨rfl, rfl, fun _ => rfl, by decide, rfl⟩
      (by simp [excepted, witness]),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of the cantonal exception: the head must carry the decision out. -/
def cantonalDuty : Norm Ending Execution :=
  { cantonal with deontic := .duty fun _ x => x.carriedOut = true }

/-- On that reading the two collide in the same cases. -/
theorem collide_as_duty (e : Ending) (hc : cantonal.scope e) (hf : federal.scope e) (hx : ¬ excepted.holds e) :
    Collide cantonalDuty federal e :=
  ⟨Norm.applies_of_no_exceptions rfl hc, federal_applies hf hx, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩

/-- Control: for age and for prison the appeal delays under neither law. -/
theorem no_collision_excepted (e : Ending) (h : excepted.holds e) : ¬ Collide cantonal federal e :=
  not_collide_of_defeated_right ⟨excepted, List.Mem.head _, h⟩

/-- The rejected reading of ZN: a ground whose day čl. 70 st. 1 fixes by a fact outside the head's decision (tač. 3, 5, 9 and 10 of those
modelled) is not held back either. -/
def fixedDay : Exception Ending :=
  { source := znSource "čl. 70 st. 1"
    holds := fun e => e.ground = .fixedTermExpiry ∨ e.ground = .lossOfCitizenship ∨ e.ground = .prison ∨ e.ground = .disciplinary }

/-- ZN on the rejected reading. -/
def federalFixedDay : Norm Ending Execution :=
  { federal with exceptions := [excepted, fixedDay] }

/-- Control: on the rejected reading nothing collides, so the finding rests on the reading above. -/
theorem no_collision_other_reading (e : Ending) (h : e.ground = .lossOfCitizenship) : ¬ Collide cantonal federalFixedDay e :=
  not_collide_of_defeated_right ⟨fixedDay, List.Mem.tail _ (List.Mem.head _), Or.inr (Or.inl h)⟩

/-- Why it is rejected: it would leave the exceptions for tač. 9 and 10, which čl. 71 st. 4 names, without any effect. -/
theorem other_reading_idle (e : Ending) (h : e.ground = .prison ∨ e.ground = .disciplinary) : fixedDay.holds e :=
  Or.inr (Or.inr h)

end BihLaw.Findings.Bih1360
