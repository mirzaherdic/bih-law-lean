import BihLaw.Defeasible

/-!
# BIH-4327, cross-check (MH-3951)

Second formalization, written from the claim and the two laws in `corpus/` without reading `BihLaw.Findings.Bih4327` or the finding's
explanation (`docs/method/cross-check.md`).

* Cantonal čl. 25 st. 5 refuses the aid for what a member of the household owns or has registered, whatever it brings in. Income from it
  counts anyway under čl. 24 st. 1 a. The witness has an old car and no income, so they have no other living in the sense of federal čl. 15.
* The car used as an orthopaedic or other aid is the bar's own exception ("osim ako im automobil služi kao ortopetsko ili drugo pomagalo, što
  dokazuju Nalazom i mišljenjem Instituta"); it asks for proof by the Institute's finding. It reaches the limb on cars only.
* Federal čl. 19 st. 2 leaves the canton "uvjeti i postupak za sticanje tih prava … ukoliko to nije uređeno ovim zakonom". Čl. 22 regulates the
  conditions, "pod sljedećim uvjetima", so the canton cannot add another that takes the right away; čl. 12 st. 2 and 27 st. 2 let it widen
  the circle or ease the conditions. An inference; `settled_if_conditions_delegated` is the other reading.
* "Materijalna pomoć" in cantonal čl. 25 is the whole of čl. 20 (the article opens with the condition of čl. 21 b for the permanent allowance).
  Federal čl. 22 gives the permanent and the other material aid under the same three conditions.
* Cantonal čl. 145 st. 1 sends to the federal law only what the cantonal law does not regulate, so the bar does not give way.
* The laws are of two legal orders: dates do not matter and `enacted` is left out. Conduct: whether the aid is granted.
-/

namespace BihLaw.Findings.Bih4327CrossCheck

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

/-- A person, with their household, who asks for the aid. -/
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
  /-- a member owns a company or an independent business ('preduzeća ili samostalne radnje') -/
  ownsBusiness : Bool
  /-- a member has a registered secondary activity ('registrovanu dopunsku djelatnost') -/
  secondaryActivity : Bool
  /-- a member owns or possesses a car -/
  hasCar : Bool
  /-- the car serves as an orthopaedic or other aid, shown by the finding of the Institute -/
  carIsProvenAid : Bool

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

/-- Cantonal čl. 25 st. 5: "Prava na materijalnu pomoć ne mogu ostvariti domaćinstva u kojima je jedan od članova vlasnik preduzeća ili
samostalne radnje ili ima registrovanu dopunsku djelatnost, odnosno domaćinstva u kojima su jedan ili više članova vlasnici ili posjednici
automobila, osim ako …". The exception is of the limb on cars, so it is written there. -/
def bar : Norm Applicant Bool :=
  { source := cantonal "čl. 25 st. 5"
    scope := fun p => (p.ownsBusiness = true ∨ p.secondaryActivity = true ∨ (p.hasCar = true ∧ p.carIsProvenAid = false)) ∧ p.resident = true
    deontic := .duty fun _ granted => granted = false }

/-- 70 years old, without income, other means or relatives, who meets every federal condition; only the last four facts vary. -/
def person (business secondary car aid : Bool) : Applicant :=
  ⟨.oldWithoutFamilyCare, true, false, true, true, false, false, false, true, true, business, secondary, car, aid⟩

theorem right_applies (a b c d : Bool) : right.applies (person a b c d) :=
  ⟨⟨⟨rfl, fun _ => rfl⟩, rfl, rfl, rfl, rfl⟩, no_bar rfl rfl rfl⟩

theorem genuine_at (a b c d : Bool) (h : a = true ∨ b = true ∨ (c = true ∧ d = false)) : GenuineConflictAt right bar (person a b c d) :=
  ⟨⟨right_applies a b c d, Norm.applies_of_no_exceptions rfl ⟨h, rfl⟩, true, rfl, fun h => nomatch h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The person owns an old car that is no aid. They meet the three federal conditions; the cantonal law refuses the aid for the car. -/
theorem conflict : GenuineConflict right bar := ⟨person false false true false, genuine_at _ _ _ _ (Or.inr (Or.inr ⟨rfl, rfl⟩))⟩

/-- The same for a company or business without income, and for a registered secondary activity. -/
theorem conflict_business : GenuineConflict right bar := ⟨person true false false false, genuine_at _ _ _ _ (Or.inl rfl)⟩

theorem conflict_secondary_activity : GenuineConflict right bar :=
  ⟨person false true false false, genuine_at _ _ _ _ (Or.inr (Or.inl rfl))⟩

/-! ## Controls -/

/-- A household with a car alone that is a proven aid is not barred. -/
theorem no_collision_if_aid (p : Applicant) (hb : p.ownsBusiness = false) (hs : p.secondaryActivity = false)
    (ha : p.carIsProvenAid = true) : ¬ Collide right bar p := by
  intro hc
  rcases hc.2.1.1.1 with h | h | h
  · exact nomatch hb.symm.trans h
  · exact nomatch hs.symm.trans h
  · exact nomatch ha.symm.trans h.2

/-- If the business or car gives a living in the sense of čl. 15, a person of group 6 has no federal right. -/
theorem no_collision_if_other_means (p : Applicant) (hg : p.group = .withoutMeans) (h : p.otherMeans = true) : ¬ Collide right bar p :=
  fun hc => nomatch h.symm.trans (hc.1.1.1.2 hg)

/-- The federal right if čl. 19 st. 2 let the canton add conditions. -/
def rightDelegating : Norm Applicant Bool :=
  { right with yields := fun src => src = bar.source }

theorem settled_if_conditions_delegated : Settled bar rightDelegating := by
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

end BihLaw.Findings.Bih4327CrossCheck
