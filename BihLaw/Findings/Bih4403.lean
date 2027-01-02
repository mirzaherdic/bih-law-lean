import BihLaw.Defeasible

/-!
# BIH-4403: ten years of residence (Kanton Sarajevo) vs the federal right of holders of war honours to the exemption from building-land fees

Formalized in MH-3756.

FBiH Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (ZPD; 70/05 to 6/26; paragraphs by position):
* čl. 3 st. 1: 'Lica iz člana 2. ovog Zakona imaju pravo na sva prava … kao i pravo na: … 12. oslobađanje od plaćanja naknade za pogodnosti i naknade za
  uređenje građevinskog zemljišta i obaveze naknade za dodijeljeno gradsko-građevinsko zemljište';
* čl. 4: 'Prava iz člana 3. tač. od 1. do 13. ovog Zakona propisat će kantoni prema posljednjem mjestu prebivališta korisnika prava prema ovom Zakonu …';
* exceptions: čl. 5 st. 9 (honours not given under čl. 1 and 2), čl. 17 st. 1 (the cases of čl. 36 and 37 of the veterans' law).

Kanton Sarajevo, Zakon o dopunskim pravima boraca – branitelja BiH (KSV; 31/22, 8/24, 13/25):
* čl. 4 st. 2: 'Jedan od uvjeta ostvarivanja prava po ovom zakonu za lica iz člana 1. ovog zakona je da imaju prijavljeno prebivalište, odnosno boravište
  na području Kantona, najmanje deset godina neprekidno do 01.01. one godine u kojoj se predaje zahtjev … i odnosi se na prava iz čl. 27., 31., 32., …';
* čl. 32: the exemption for business premises of up to 100 m2; čl. 1 and čl. 2 st. 3 name the holders of war honours.

**May the canton add the condition?** Čl. 4 of ZPD has the cantons prescribe the rights, so a condition may be part of prescribing
(`no_collision_if_canton_sets_conditions`). Not taken, on these grounds:
* čl. 3 already gives the right ('imaju pravo na'), and čl. 4 already says whose canton gives it: that of the last residence, with no length of it;
* a canton that refuses newcomers leaves them without the right everywhere, since the former canton is no longer that of the last residence;
* where čl. 3 leaves conditions to other rules it says so (items 1, 5, 6, 8 to 11, 13); item 12 does not.
It is an inference, as in BIH-2125, and weaker than there: čl. 4 has no words like 'ukoliko to nije uređeno ovim zakonom'.

**Only supplementary rights?** KSV čl. 1 st. 3 calls its rights 'dopunska' beside those of ZPD. If čl. 4 st. 2 only closed a further, cantonal right and left
the federal one to be claimed beside it, nothing would collide (`no_collision_if_only_supplementary`). Not taken: KSV has no other provision that
carries out item 12 in the canton, and its čl. 6 st. 1 items m and n and čl. 32 repeat that item.

The ban on exemptions in the building-land law (67/05 čl. 63 st. 6) is BIH-4402's question; ZPD is the later federal law and the one on these persons.

**Priority.** Two legal orders, no clause by which the federal law yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih4403

open BihLaw

/-- A person who builds business premises in the canton and claims the exemption from the fees. -/
structure Applicant where
  /-- a holder of a war honour or a family member of ZPD čl. 2 -/
  holder : Bool
  /-- the honour was not given under ZPD čl. 1 and 2 (čl. 5 st. 9) -/
  honourIrregular : Bool
  /-- a case of čl. 36 or 37 of the federal veterans' law (ZPD čl. 17 st. 1) -/
  barred : Bool
  /-- the last residence is in Kanton Sarajevo (ZPD čl. 4) -/
  lastResidenceHere : Bool
  /-- full unbroken years of registered residence up to 1 January of the year of the claim -/
  yearsResident : Nat
  /-- a building-land fee is owed for the building -/
  owesFee : Bool
  /-- net area of the business premises, in m2 -/
  area : Nat
  deriving Repr

inductive Act where
  /-- the exemption of ZPD čl. 3 st. 1 item 12 is exercised -/
  | federalRight
  /-- a further exemption of the canton's own is exercised -/
  | cantonalRight
  | goWithout
  deriving DecidableEq, Repr

/-- Which rights the condition of KSV čl. 4 st. 2 closes. -/
inductive Reach where
  | everyExemption
  | onlySupplementary
  deriving DecidableEq, Repr

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine",
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

/-- ZPD čl. 3 st. 1 item 12 with čl. 4 (quoted above). Conditions encoded: a person of čl. 2, the last residence in the canton, a fee owed, and `extra`, what
a canton may add on the reading taken. Exceptions: čl. 5 st. 9, čl. 17 st. 1. -/
def rightWith (extra : Applicant → Prop) : Norm Applicant Act :=
  { source := fedSrc "čl. 3 st. 1 tač. 12, čl. 4"
    scope := fun s => (s.holder = true ∧ s.lastResidenceHere = true ∧ s.owesFee = true) ∧ extra s
    exceptions :=
      [ { source := fedSrc "čl. 5 st. 9", holds := fun s => s.honourIrregular = true },
        { source := fedSrc "čl. 17 st. 1", holds := fun s => s.barred = true } ]
    deontic := .permission fun _ a => a = .federalRight }

/-- The reading adopted: the canton adds no condition. -/
def right : Norm Applicant Act := rightWith fun _ => True

/-- KSV čl. 4 st. 2 with čl. 1 and 32 (quoted above). Conditions encoded: a holder of an honour, a fee owed, premises of up to 100 m2. Compliant: the
exemption is exercised only after ten years of residence. -/
def tenYears (r : Reach) : Norm Applicant Act :=
  { source := cantonSrc "čl. 4 st. 2"
    enacted := 20220812
    scope := fun s => s.holder = true ∧ s.owesFee = true ∧ s.area ≤ 100
    deontic := .duty fun s a =>
      match r with
      | .everyExemption => a ≠ .goWithout → 10 ≤ s.yearsResident
      | .onlySupplementary => a = .cantonalRight → 10 ≤ s.yearsResident }

def witness : Applicant :=
  { holder := true, honourIrregular := false, barred := false, lastResidenceHere := true, yearsResident := 3, owesFee := true, area := 80 }

theorem federal_applies : right.applies witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, trivial⟩, ?_⟩
  intro e h
  simp only [right, rightWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h <;> subst h <;> simp [witness]

theorem canton_applies (r : Reach) : (tenYears r).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by show 80 ≤ 100; decide⟩

/-- The witness in words: a holder of a war honour moved from Zenica to Sarajevo three years ago and builds business premises of 80 m2 there. The
federal law gives the exemption in the canton of the last residence; the cantonal law refuses it until ten years have passed. -/
theorem conflict : GenuineConflict right (tenYears .everyExemption) :=
  ⟨witness, ⟨federal_applies, canton_applies _, .federalRight, rfl,
      fun h => absurd (h (fun e => Act.noConfusion e)) (by show ¬ 10 ≤ 3; decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: if prescribing the right (ZPD čl. 4) includes setting this condition, nothing collides. -/
theorem no_collision_if_canton_sets_conditions (r : Reach) (s : Applicant) :
    ¬ Collide (rightWith fun s => 10 ≤ s.yearsResident) (tenYears r) s := by
  intro ⟨ha, _, _, _, hn⟩
  cases r
  · exact hn fun _ => ha.1.2
  · exact hn fun _ => ha.1.2

/-- Control, the reading not taken: if the condition closes only a further cantonal right, the federal one is exercised beside it. -/
theorem no_collision_if_only_supplementary (s : Applicant) : ¬ Collide right (tenYears .onlySupplementary) s := by
  intro ⟨_, _, a, ha, hn⟩
  have ha' : a = .federalRight := ha
  subst ha'
  exact hn fun h => Act.noConfusion h

/-- Control: after ten years nothing collides. -/
theorem no_collision_after_ten_years (r : Reach) (s : Applicant) (h : 10 ≤ s.yearsResident) : ¬ Collide right (tenYears r) s := by
  intro ⟨_, _, _, _, hn⟩
  cases r
  · exact hn fun _ => h
  · exact hn fun _ => h

end BihLaw.Findings.Bih4403
