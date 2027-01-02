import BihLaw.Defeasible

/-!
# BIH-4326, cross-check (MH-3951)

Second formalization, written from the claim and the two laws in `corpus/` without reading `BihLaw.Findings.Bih4326` or the finding's
explanation (`docs/method/cross-check.md`).

* Two bars: cantonal čl. 25 st. 2 (real property beyond the need) and st. 4 (property sold or given away).
* The gift (`conflict`) is the clean case: the person has nothing left, and the bar runs by arithmetic.
* The owner (`conflict_owner`) rests on the Centre's assessment, an open term, and on the need of federal čl. 11 st. 2, which a saleable
  house may be said to remove: `no_collision_if_not_in_need`. Group 6 (čl. 15) has no right if another ground gives a living, so
  the witness is in group 7, old persons without family care (čl. 16), who have no such condition.
* Cantonal čl. 25 st. 3: a house or flat of at most 40 m² for one person and 5 m² more for each further member is no obstacle.
* Federal čl. 19 st. 2 leaves the canton "uvjeti i postupak za sticanje tih prava … ukoliko to nije uređeno ovim zakonom". Čl. 22 regulates the
  conditions, "pod sljedećim uvjetima", so the canton cannot add another that takes the right away; čl. 12 st. 2 and 27 st. 2 let it widen
  the circle or ease the conditions. An inference; `settled_if_conditions_delegated` is the other reading.
* "Materijalna pomoć" in cantonal čl. 25 is the whole of čl. 20 (the article opens with the condition of čl. 21 b for the permanent allowance).
  Federal čl. 22 gives the permanent and the other material aid under the same three conditions.
* Cantonal čl. 145 st. 1 sends to the federal law only what the cantonal law does not regulate, so the bar does not give way.
* The laws are of two legal orders: dates do not matter and `enacted` is left out. Conduct: whether the aid is granted.
-/

namespace BihLaw.Findings.Bih4326CrossCheck

open BihLaw

/-- The groups of beneficiaries of federal čl. 12 that matter here (cantonal čl. 11 has the same ones). -/
inductive Group where
  /-- čl. 12 item 6 with čl. 15: an adult without the means of support, unable to work, who "ne može osigurati sredstva za život po
  nekom drugom osnovu" -/
  | withoutMeans
  /-- čl. 12 item 7 with čl. 16: older than 65 (a woman: 60), without relatives who can support them; no word on other means -/
  | oldWithoutFamilyCare
  /-- any other group of čl. 12 -/
  | other
  deriving DecidableEq

/-- A person who asks for the aid. Amounts in KM. -/
structure Applicant where
  group : Group
  /-- 'stanje socijalne potrebe … koje se ne mogu otkloniti bez pomoći drugog lica' (federal čl. 11 st. 2, 12 st. 1) -/
  inNeed : Bool
  /-- can secure the means of living 'po nekom drugom osnovu' (federal čl. 15) -/
  otherMeans : Bool
  /-- 'nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad' (federal čl. 22 item 1, 23; cantonal čl. 21 a, 22) -/
  unableToWork : Bool
  /-- 'nemaju dovoljno prihoda za izdržavanje' (federal čl. 22 item 2; cantonal čl. 21 b, 25 st. 1: at most 10 % of the average pay a member) -/
  incomeTooLow : Bool
  /-- a family member bound by law to support them who is able to (federal čl. 22 item 3; cantonal čl. 21 c) -/
  supportedByFamily : Bool
  /-- convicted of an offence of federal čl. 7 st. 1, cantonal čl. 6 st. 1 -/
  barredByConviction : Bool
  /-- has or can have the same right under other rules (federal čl. 7 st. 2, cantonal čl. 6 st. 2) -/
  sameRightElsewhere : Bool
  /-- citizen of BiH (federal čl. 7 st. 4) -/
  citizen : Bool
  /-- residence ('prebivalište') in a municipality of the canton (federal čl. 22 st. 2, cantonal čl. 145 st. 2) -/
  resident : Bool
  members : Nat
  /-- owner or possessor of real property ('vlasnik, odnosno posjednik nekretnina') -/
  ownsProperty : Bool
  /-- size of the dwelling in m², if the property is only a house or flat they have -/
  dwelling : Option Nat
  /-- value of property they gave away, or price of property they sold; 0 if neither -/
  disposedValue : Nat
  /-- months since then, and the aid a month -/
  monthsSince : Nat
  monthlyAid : Nat

/-- FBiH Zakon o osnovama socijalne zaštite. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

/-- Zakon o socijalnoj zaštiti of Zeničko-dobojski kanton. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)"
    article := article }

/-- The person belongs to a group of čl. 12 and is in need; group 6 also asks that no other ground give them a living. -/
def Applicant.inGroup (p : Applicant) : Prop :=
  p.inNeed = true ∧ (p.group = .withoutMeans → p.otherMeans = false)

/-- The bars of federal čl. 7. -/
def federalBars : List (Exception Applicant) :=
  [⟨federal "čl. 7 st. 1", fun p => p.barredByConviction = true⟩,
   ⟨federal "čl. 7 st. 2", fun p => p.sameRightElsewhere = true⟩,
   ⟨federal "čl. 7 st. 4", fun p => p.citizen = false⟩]

/-- Federal čl. 22: "Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima: 1) da su nesposobni
za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje, 3) da nemaju članova porodice koji su
po zakonu obavezni da ih izdržavaju ili ako ih imaju, da ta lica nisu u mogućnosti da izvršavaju obavezu izdržavanja." The beneficiary
belongs to a group of čl. 12. -/
def right : Norm Applicant Bool :=
  { source := federal "čl. 22 st. 1"
    scope := fun p => p.inGroup ∧ p.unableToWork = true ∧ p.incomeTooLow = true ∧ p.supportedByFamily = false ∧ p.resident = true
    exceptions := federalBars
    deontic := .permission fun _ granted => granted = true }

/-- The bars of federal čl. 7 do not touch a citizen who has neither the conviction nor the right elsewhere. -/
theorem no_bar {p : Applicant} (h1 : p.barredByConviction = false) (h2 : p.sameRightElsewhere = false) (h3 : p.citizen = true) :
    ∀ e ∈ federalBars, ¬ e.holds p := by
  intro e he h
  simp only [federalBars, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact nomatch h1.symm.trans h
  · exact nomatch h2.symm.trans h
  · exact nomatch h3.symm.trans h

/-- The Centre's assessment of cantonal čl. 25 st. 2. -/
def beyondNeed : OpenTerm Applicant :=
  { term := "svojom veličinom prelazi potrebu domaćinstva, odnosno čijom bi se prodajom ili davanjem u zakup mogla ostvariti sredstva potrebna za izdržavanje, te bi se po osnovu te imovine izdržavanje moglo obezbjediti ugovorom o doživotnom izdržavanju"
    source := cantonal "čl. 25 st. 2"
    decidedBy := "Centar za socijalni rad, odnosno nadležna općinska/gradska služba za upravu"
    why := "the article says it is assessed in each case; st. 3 only fixes a size that is no obstacle" }

/-- Cantonal čl. 25 st. 2: "Pravo na materijalnu pomoć … ne može ostvariti lice koje je vlasnik, odnosno posjednik nekretnina … koja svojom
veličinom prelazi potrebu domaćinstva, odnosno …, što u svakom konkretnom slučaju procjenjuje Centar za socijalni rad". St. 3 is its exception. -/
def ownerBar : Norm Applicant Bool :=
  { source := cantonal "čl. 25 st. 2"
    scope := fun p => p.ownsProperty = true ∧ beyondNeed.Holds p ∧ p.resident = true
    exceptions := [⟨cantonal "čl. 25 st. 3", fun p => ∃ m, p.dwelling = some m ∧ m ≤ 40 + 5 * (p.members - 1)⟩]
    deontic := .duty fun _ granted => granted = false }

/-- Cantonal čl. 25 st. 4: "Lica ili domaćinstva koja su ostvarila sredstva prodajom imovine ili su svoju imovinu darovala, nemaju pravo na
materijalnu pomoć za vremenski period u kojem iznos pomoći odgovora visini cijene postignute prodajom, odnosno darovanjem imovine": until the
aid of the months gone by would reach the value. -/
def giftBar : Norm Applicant Bool :=
  { source := cantonal "čl. 25 st. 4"
    scope := fun p => p.monthsSince * p.monthlyAid < p.disposedValue ∧ p.resident = true
    deontic := .duty fun _ granted => granted = false }

/-- 70 years old, alone, no income, no relatives; gave away a field worth 20.000 KM a year ago; the aid would be 250 KM a month. -/
def donor : Applicant :=
  ⟨.oldWithoutFamilyCare, true, false, true, true, false, false, false, true, true, 1, false, none, 20000, 12, 250⟩

theorem right_applies_donor : right.applies donor :=
  ⟨⟨⟨rfl, fun _ => rfl⟩, rfl, rfl, rfl, rfl⟩, no_bar rfl rfl rfl⟩

/-- The donor meets the three federal conditions and no bar of čl. 7, and can find no living elsewhere. The cantonal law refuses the aid: in
twelve months it would have been 3.000 KM, less than the 20.000 KM given away. Neither law gives way. -/
theorem conflict : GenuineConflict right giftBar :=
  ⟨donor, ⟨right_applies_donor, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, true, rfl, fun h => nomatch h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- 70 years old, alone, no income, no relatives, owner of a house of 120 m² and nothing else. It could give a
living (`otherMeans`), which the group of old persons does not exclude. -/
def owner : Applicant :=
  ⟨.oldWithoutFamilyCare, true, true, true, true, false, false, false, true, true, 1, true, some 120, 0, 0, 250⟩

/-- The owner, if the Centre finds the house beyond the need: refused by the canton, entitled by čl. 22. -/
theorem conflict_owner (h : beyondNeed.Holds owner) : GenuineConflict right ownerBar := by
  refine ⟨owner, ⟨⟨⟨⟨rfl, fun e => nomatch e⟩, rfl, rfl, rfl, rfl⟩, no_bar rfl rfl rfl⟩, ⟨⟨rfl, h, rfl⟩, ?_⟩, true, rfl, fun h => nomatch h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he hs
  cases List.mem_singleton.1 he
  obtain ⟨m, hm, hle⟩ := hs
  have h120 : 120 = m := Option.some.inj hm
  have hle' : m ≤ 40 := hle
  omega

/-! ## Controls -/

/-- If property that can be sold or let means there is no need (federal čl. 11 st. 2), the owner has no federal right and nothing collides. -/
theorem no_collision_if_not_in_need (p : Applicant) (h : p.inNeed = false) : ¬ Collide right ownerBar p :=
  fun hc => nomatch h.symm.trans hc.1.1.1.1

/-- The same in group 6 for whoever has other means (čl. 15). -/
theorem no_collision_if_other_means (p : Applicant) (hg : p.group = .withoutMeans) (h : p.otherMeans = true) :
    ¬ Collide right ownerBar p :=
  fun hc => nomatch h.symm.trans (hc.1.1.1.2 hg)

/-- Once the aid of the months gone by reaches the value, st. 4 no longer bars it. -/
theorem no_collision_after_period (p : Applicant) (h : p.disposedValue ≤ p.monthsSince * p.monthlyAid) : ¬ Collide right giftBar p :=
  fun hc => Nat.not_lt.2 h hc.2.1.1.1

/-- The federal right if čl. 19 st. 2 let the canton add conditions. -/
def rightDelegating : Norm Applicant Bool :=
  { right with yields := fun src => src = giftBar.source }

theorem settled_if_conditions_delegated : Settled giftBar rightDelegating := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from hp.1)
  | posterior => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from hp.1)
  | superior =>
    rcases hp.1 with ⟨ho, _⟩ | ⟨hs, _⟩ | ho
    · exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from ho)
    · exact nomatch hs
    · exact ho
  | express =>
    rcases hp with hy | ho
    · exact hy
    · exact ho.1

end BihLaw.Findings.Bih4326CrossCheck
