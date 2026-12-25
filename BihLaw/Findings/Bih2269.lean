import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2269: carrying out the disciplinary dismissal of an employee (namještenik) in Unsko-sanski kanton while an appeal is pending: USK čl. 53 st. 2, 84 st. 1 vs FBiH Zakon o namještenicima čl. 71 st. 4

Formalized in MH-1688.

The reverse of BIH-1360, in the same two provisions.

USK Zakon o državnoj službi:
* čl. 53 st. 1: employment ends 'o čemu rukovodilac organa državne službe donosi rješenje'; st. 2: an appeal within 15 days of its receipt;
  'U slučaju prestanka radnog odnosa žalba odlaže izvršenje rješenja, izuzev u slučajevima iz člana 52. tačka b), c), d), j) i lj).'
* čl. 52 tač. k: 'na osnovu izrečene disciplinske mjere prestanka radnog odnosa u državnoj službi': not among the exceptions.
* čl. 60 st. 5: an appeal within 15 days against the decision of the Disciplinary Commission.
* čl. 84 st. 1: the provisions on civil servants on 'prestanak radnog odnosa, disciplinsku odgovornost' (among others) 'primjenjuju se i na
  namještenike …, ako ovim Zakonom nije drugačije propisano'. The part on employees (čl. 67 to 84) has no other rule on this appeal.

FBiH Zakon o namještenicima (ZN), čl. 70 and 71 as 103/21 words them:
* čl. 71 st. 1, 2: the head issues a decision on the end of employment 'iz bilo kog razloga navedenog u članu 70.'; st. 3: an appeal
  within 15 days; st. 4: 'Izjavljena žalba odlaže izvršenje rješenja, osim u slučajevima iz člana 70. stav (1) tačke 4), 9) i 10).'
* čl. 70 st. 1 tač. 10: 'na osnovu izrečene disciplinske kazne prestanka radnog odnosa u organu državne službe – na dan kada rješenje o
  disciplinskoj kazni postane konačno'; tač. 9: 'ako je osuđen za krivično djelo i zbog izdržavanja kazne zatvora mora biti odsutan sa
  rada duže od tri mjeseca'.
* čl. 59 st. 3: the penalty is final once the second-instance commission has decided; čl. 60 st. 1: the head 'izvršava konačna rješenja
  donesena u disciplinskom postupku'.

Is there a separate appeal against the head's decision once the penalty is final, or is čl. 60 st. 5 the only remedy? A separate one.
* Čl. 53 st. 1 asks for the head's decision whatever the ground, and st. 2 gives the appeal against it to 'državni službenik iz stava (1)'.
  Neither leaves out tač. k. Tač. k makes the penalty the basis of the end ('na osnovu'), not the end itself.
* Čl. 90 lists the Board's appeals apart: st. 1 'o svim žalbama koje se izjave na rješenja rukovodioca', but for light breaches only; st. 2
  those against the decisions of the Disciplinary Commission.
* Tač. j (prison) and lj (a ban on the occupation) rest on a final act of another body too, open to its own remedies. St. 2 still names both
  among its exceptions. Were such an act enough to take the head's decision out of the delay, both exceptions would be idle
  (`other_reading_idle`).
What the Board can still examine in the second appeal is narrower (whether there is a final penalty); that does not change its effect.

If the appeal against the penalty were the only remedy, the cantonal delay would not reach the head's decision and nothing would collide
(`no_collision_if_sole_remedy`): the finding rests on the reading above.

Two appeals are kept apart. While the appeal against the penalty itself is pending, the penalty is not final, the ground of ZN tač. 10 is
not there yet and the two laws agree (`no_collision_before_final`). The pair concerns the later appeal, against the head's decision.

ZN binds the canton by its own čl. 1 as long as the Constitutional Court of FBiH has not found ZN itself unconstitutional (settled in
MH-937 and MH-1008; corpus/notes/fbih--labour-and-civil-service.md). The reasons of U-27/09 (34/10) would fit ZN; if the Court applied
them to it, this pair would fall.

Modelling choices.
* Bodies of the canton itself only: for cities, municipalities and other services USK čl. 93 applies the law 'ako posebnim zakonom nije
  drugačije propisano'.
* The day from which employment counts as ended (ZN tač. 10: the day the penalty is final) is another matter than what the head does on the
  decision meanwhile (taking the employee off the post and the pay list); the conduct here is the second, as in BIH-1360.
* 'Osim u slučajevima' in ZN čl. 71 st. 4 lets the head carry the decision out; it is a permission. Read as a duty (ZN čl. 60 st. 1 points
  that way for a disciplinary penalty) it collides too (`collide_as_duty`).
* The excepted cases are the scope of the federal permission, since they are what it governs.
* The appeal is one and the same; which body decides it is a different question and leaves the delay as it is.
* Priority: two legal orders, and neither text gives way to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2269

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
  /-- ZN tač. 4 (USK tač. b) -/
  | ageAndService
  /-- ZN tač. 8 (tač. i) -/
  | twoNegativeRatings
  /-- ZN tač. 9 (tač. j) -/
  | prison
  /-- ZN tač. 10 (tač. k) -/
  | disciplinary
  /-- Not in ZN (tač. lj): a security measure banning the occupation -/
  | occupationBan
  deriving DecidableEq, Repr

/-- A decision of the head ending an employment. -/
structure Ending where
  /-- An administration body of the canton itself (USK čl. 1, ZN čl. 1). -/
  body : Bool
  /-- 'namještenik' -/
  employee : Bool
  ground : Ground
  /-- Disciplinary dismissal only: the decision imposing the penalty is final (ZN čl. 70 st. 1 tač. 10, 59 st. 3). -/
  penaltyFinal : Bool
  /-- Prison only: the sentence has begun after a final conviction. -/
  sentenceBegun : Bool
  /-- Prison only: absence from work the sentence makes necessary, in days. -/
  absenceDays : Nat
  /-- Days from the receipt of the head's decision to the appeal against it. -/
  appealDay : Nat
  /-- That appeal is not decided yet. -/
  pending : Bool
  deriving DecidableEq, Repr

/-- Whether the head carries the decision out while the appeal is pending. -/
structure Execution where
  carriedOut : Bool
  deriving DecidableEq, Repr

/-- A month, in days. -/
def month : Nat := 30

/-- USK čl. 53 st. 2: 'izuzev u slučajevima iz člana 52. tačka b), c), d), j) i lj)'. Tač. c and d are those of BIH-1360; the grounds
modelled here leave them out. -/
def cantonalExcepted : Exception Ending :=
  { source := uskSource "čl. 53 st. 2"
    holds := fun e => e.ground = .ageAndService ∨ e.ground = .prison ∨ e.ground = .occupationBan }

/-- USK čl. 53 st. 2 through čl. 84 st. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; a decision ending the employment, on any ground but those excepted; an appeal within
15 days, pending. Compliant: the decision is not carried out. -/
def cantonal : Norm Ending Execution :=
  { source := uskSource "čl. 53 st. 2"
    enacted := 20170816
    scope := fun e => e.body = true ∧ e.employee = true ∧  e.appealDay ≤ 15 ∧ e.pending = true
    exceptions := [cantonalExcepted]
    deontic := .duty fun _ x => x.carriedOut = false }

/-- The cases of ZN čl. 70 st. 1 tač. 4, 9 and 10, which čl. 71 st. 4 excepts from the delay. -/
def federalCase (e : Ending) : Prop :=
  e.ground = .ageAndService ∨ (e.ground = .prison ∧ e.sentenceBegun = true ∧ 3 * month < e.absenceDays) ∨
    (e.ground = .disciplinary ∧ e.penaltyFinal = true)

/-- ZN čl. 71 st. 4 with čl. 1, 70 st. 1 and 71 st. 1 and 3 (quoted above).

Conditions encoded: a body of the canton; an employee; one of the three excepted cases with its own conditions; an appeal within 15 days,
pending. Allows: carrying the decision out. In force as worded since 30. 12. 2021 (103/21). -/
def federal : Norm Ending Execution :=
  { source := znSource "čl. 71 st. 4"
    enacted := 20211230
    scope := fun e => e.body = true ∧ e.employee = true ∧ federalCase e ∧ e.appealDay ≤ 15 ∧ e.pending = true
    deontic := .permission fun _ x => x.carriedOut = true }

theorem cantonal_applies {e : Ending} (h : cantonal.scope e) (hx : ¬ cantonalExcepted.holds e) : cantonal.applies e := by
  refine ⟨h, ?_⟩
  intro x hm
  cases hm with
  | head => exact hx
  | tail _ hm => cases hm

/-- Every timely pending appeal in a case only the federal law excepts collides. -/
theorem collide (e : Ending) (hc : cantonal.scope e) (hx : ¬ cantonalExcepted.holds e) (hf : federal.scope e) :
    Collide cantonal federal e :=
  ⟨cantonal_applies hc hx, Norm.applies_of_no_exceptions rfl hf, ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

/-- Witness: the disciplinary penalty of dismissal is final; the head issues the decision ending the employment; the employee appeals
against it on day 5; the appeal is pending. -/
def witness : Ending :=
  { body := true, employee := true, ground := .disciplinary, penaltyFinal := true, sentenceBegun := false, absenceDays := 0,
    appealDay := 5, pending := true }

/-- In the witness the cantonal law holds the decision back until the Board decides (čl. 52 tač. k is not among its exceptions); ZN lets the head
carry it out at once (čl. 70 st. 1 tač. 10 is among its three). -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness,
    collide witness ⟨rfl, rfl, by decide, rfl⟩ (by simp [cantonalExcepted, witness]) ⟨rfl, rfl, Or.inr (Or.inr ⟨rfl, rfl⟩), by decide, rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of the federal exception: the head must carry the decision out. -/
def federalDuty : Norm Ending Execution :=
  { federal with deontic := .duty fun _ x => x.carriedOut = true }

/-- On that reading the two collide in the same cases. -/
theorem collide_as_duty (e : Ending) (hc : cantonal.scope e) (hx : ¬ cantonalExcepted.holds e) (hf : federal.scope e) :
    Collide cantonal federalDuty e :=
  ⟨cantonal_applies hc hx, Norm.applies_of_no_exceptions rfl hf, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩

/-- Control: for age and for prison the appeal delays under neither law. -/
theorem no_collision_excepted (e : Ending) (h : cantonalExcepted.holds e) : ¬ Collide cantonal federal e :=
  not_collide_of_defeated_left ⟨cantonalExcepted, List.Mem.head _, h⟩

/-- Control: until the penalty is final the federal exception is not there, and nothing collides. -/
theorem no_collision_before_final (e : Ending) (hg : e.ground = .disciplinary) (h : e.penaltyFinal = false) :
    ¬ Collide cantonal federal e := by
  intro hc
  have hs := hc.2.1.1.2.2.1
  simp [federalCase, hg, h] at hs

/-- The rejected reading: the appeal against the penalty is the only remedy, so the delay does not reach the head's decision. -/
def soleRemedy : Exception Ending :=
  { source := uskSource "čl. 60 st. 5"
    holds := fun e => e.ground = .disciplinary }

/-- The cantonal rule on the rejected reading. -/
def cantonalSoleRemedy : Norm Ending Execution :=
  { cantonal with exceptions := [cantonalExcepted, soleRemedy] }

/-- Control: on the rejected reading a disciplinary dismissal does not collide. -/
theorem no_collision_if_sole_remedy (e : Ending) (h : e.ground = .disciplinary) : ¬ Collide cantonalSoleRemedy federal e :=
  not_collide_of_defeated_left ⟨soleRemedy, List.Mem.tail _ (List.Mem.head _), h⟩

/-- The principle behind the rejected reading: a ground another body has settled by a final act leaves no room for a delaying appeal. -/
def settledElsewhere : Exception Ending :=
  { source := uskSource "čl. 60 st. 5"
    holds := fun e => e.ground = .disciplinary ∨ e.ground = .prison ∨ e.ground = .occupationBan }

/-- Why it is rejected: it would leave the exceptions for čl. 52 tač. j and lj, which čl. 53 st. 2 names, without any effect. -/
theorem other_reading_idle (e : Ending) (h : e.ground = .prison ∨ e.ground = .occupationBan) : settledElsewhere.holds e :=
  Or.inr h

end BihLaw.Findings.Bih2269
