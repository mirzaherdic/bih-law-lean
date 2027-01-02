import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-4402: a demobilised veteran is exempted from building-land fees (Kanton Sarajevo) vs nobody may be exempted (FBiH building-land law)

Formalized in MH-3756.

Kanton Sarajevo, Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine (KSV; 31/22, 8/24, 13/25):
* čl. 32: 'Lica iz člana 1. ovog zakona i djeca šehida i poginulih branioca oslobađaju se obaveze plaćanja naknade za pogodnosti i naknade za
  uređenje građevinskog zemljišta za izgradnju poslovnog prostora netto građevinske površine do 100 m2.' (čl. 31 st. 1 frees them of the first fee for
  a family house of up to 200 m2.)
* čl. 4 st. 1 (a year in the armed forces, no case of čl. 36 of the federal veterans' law), st. 2 (ten unbroken years of residence for čl. 31 and 32);
  čl. 6 st. 2: 'Prava iz stava (1) ovog člana ostvaruju se u skladu sa raspoloživim budžetskim sredstvima.'

FBiH Zakon o građevinskom zemljištu (ZGZ; 67/05, 94/18):
* čl. 63 st. 6: 'Niko se ne može osloboditi obaveze plaćanja naknade utvrđene ovim zakonom, osim u slučajevima predviđenim čl. 90. i 91. ovog
  zakona, te se ovim stavljaju van snage sve odluke, uredbe i drugi propisi koje su u suprotnosti sa ovim zakonom.'
* čl. 71: 'Naknadu za uređenje gradskog građevinskog zemljišta plaćaju investitori građevine koja se gradi na tom zemljištu …'; čl. 72 st. 2: no such fee
  from a user who develops the land; čl. 64 st. 1 item 2: the rent is part of the fee for allotted town building land.

**Čl. 33 of KSV, weighed first.** It has the Ministry and the municipalities bear 'dio troškova za nastale obaveze iz čl. 31. i 32.', as their budgets
allow. If čl. 32 meant no more than that (`Meaning.costsBorne`), the fee would be paid, by another, and nothing would collide
(`no_collision_if_costs_borne`). That reading is not taken:
* čl. 31 and 32, their headings and čl. 6 st. 1 items m and n say 'oslobađanje obaveze plaćanja'; čl. 33 and 34 say 'snosi troškove' where they mean it;
* čl. 33 does not cover what čl. 32 frees: the rent it names is that of housing (st. 1 item a, st. 3), not that of business premises, and of the
  development fee it covers a part (st. 4). For the rest nobody pays in the veteran's place.
Against it: an exemption would leave no 'obaveze' of which a part could be borne. The text does not say how the two fit, so this is a reading.

**Which fee.** The theorem is about the development fee, owed by any investor on town building land (čl. 71), so it does not depend on whether land is
still allotted after the law on real rights turned rights of use into ownership. `conflict_rent` is the same for the rent on allotted land.

**Holders of war honours.** The federal law on them (70/05) čl. 3 st. 1 item 12 gives them this exemption: written as an exception of the ban, so that the
theorem does not rest on them; the witness has no honour.

**The clause that puts contrary acts out of force** speaks of those found in force; a law of 2022 is not reached.

**Priority.** Two legal orders; the federal law is the higher one, which names the norm to apply without settling the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih4402

open BihLaw

inductive Fee where
  /-- 'naknada za uređenje građevinskog zemljišta' -/
  | development
  /-- 'naknada za pogodnosti', renta -/
  | rent
  deriving DecidableEq, Repr

/-- An investor who builds business premises in a municipality of the canton, and one of the two fees. -/
structure Case where
  date : Date
  fee : Fee
  /-- a person of KSV čl. 1, or a child of a killed fighter -/
  listedPerson : Bool
  /-- a year in the armed forces where čl. 4 st. 1 asks for it, and no case of čl. 36 of the federal veterans' law -/
  serviceCondition : Bool
  /-- full unbroken years of registered residence in the canton up to 1 January of the year of the claim (čl. 4 st. 2) -/
  yearsResident : Nat
  /-- budget funds are available (čl. 6 st. 2) -/
  fundsAvailable : Bool
  /-- net building area of the business premises, in m2 -/
  area : Nat
  /-- the land is 'gradsko građevinsko zemljište' -/
  townLand : Bool
  /-- it was allotted for use by the municipality (ZGZ čl. 64) -/
  allotted : Bool
  /-- the user develops the whole of the land (ZGZ čl. 72 st. 2) -/
  developsLand : Bool
  /-- a case of ZGZ čl. 90 or 91 -/
  revision : Bool
  /-- a holder of a war honour or a member of the family under the federal law 70/05 -/
  honour : Bool
  deriving Repr

/-- What the municipal service does about the fee. -/
inductive Decision where
  /-- the investor is freed of the duty to pay -/
  | exempt
  /-- the fee stays due and a public budget pays it, or a part of it -/
  | paidByBudget
  | charge
  deriving DecidableEq, Repr

inductive Meaning where
  | exemption
  | costsBorne
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine",
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

def honoursSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 3 st. 1 tač. 12" }

/-- KSV čl. 32 with čl. 4 st. 1, 2 and čl. 6 st. 2 (quoted above). Conditions encoded: the person, the service, ten years of residence, funds, business
premises of up to 100 m2, the law in force (12. 8. 2022, the eighth day after publication, čl. 83). -/
def exemption (m : Meaning) : Norm Case Decision :=
  { source := cantonSrc "čl. 32"
    enacted := 20220812
    scope := fun s => s.date ≥ ⟨2022, 8, 12⟩ ∧ s.listedPerson = true ∧ s.serviceCondition = true ∧ 10 ≤ s.yearsResident ∧
      s.fundsAvailable = true ∧ s.area ≤ 100
    deontic := .permission fun _ d =>
      match m with
      | .exemption => d = .exempt
      | .costsBorne => d = .paidByBudget }

/-- ZGZ čl. 63 st. 6 with čl. 64 and 71 (quoted above). Conditions encoded: town building land and a fee the law sets there: the development fee, or the
rent where the land was allotted. Exceptions: čl. 90 and 91; čl. 72 st. 2; the federal law on war honours. Compliant: the debtor is not exempted. -/
def nobodyExempt : Norm Case Decision :=
  { source := fedSrc "čl. 63 st. 6"
    scope := fun s => s.date ≥ ⟨2005, 11, 30⟩ ∧ s.townLand = true ∧ (s.fee = .rent → s.allotted = true)
    exceptions :=
      [ { source := fedSrc "čl. 90, 91", holds := fun s => s.revision = true },
        { source := fedSrc "čl. 72 st. 2", holds := fun s => s.fee = .development ∧ s.developsLand = true },
        { source := honoursSrc, holds := fun s => s.honour = true } ]
    deontic := .duty fun _ d => d ≠ .exempt }

/-- May 2026: a demobilised veteran without an honour, twelve years resident in the canton, builds business premises of 80 m2. -/
def witness (f : Fee) : Case :=
  { date := ⟨2026, 5, 4⟩, fee := f, listedPerson := true, serviceCondition := true, yearsResident := 12, fundsAvailable := true, area := 80,
    townLand := true, allotted := true, developsLand := false, revision := false, honour := false }

theorem canton_applies (m : Meaning) (f : Fee) : (exemption m).applies (witness f) :=
  Norm.applies_of_no_exceptions rfl ⟨by show (⟨2022, 8, 12⟩ : Date) ≤ ⟨2026, 5, 4⟩; decide, rfl, rfl, by show 10 ≤ 12; decide, rfl,
    by show 80 ≤ 100; decide⟩

theorem federal_applies (f : Fee) : nobodyExempt.applies (witness f) := by
  refine ⟨⟨by show (⟨2005, 11, 30⟩ : Date) ≤ ⟨2026, 5, 4⟩; decide, rfl, fun _ => rfl⟩, ?_⟩
  intro e h
  simp only [nobodyExempt, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

theorem unsettled (m : Meaning) : ¬ Settled (exemption m) nobodyExempt ∧ ¬ Settled nobodyExempt (exemption m) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

theorem conflict_for (f : Fee) : GenuineConflictAt (exemption .exemption) nobodyExempt (witness f) :=
  ⟨⟨canton_applies _ f, federal_applies f, .exempt, rfl, fun h => h rfl⟩, unsettled _⟩

/-- The witness in words: a demobilised veteran without a war honour, twelve years resident in Sarajevo, builds business premises of 80 m2 on town
building land. Čl. 32 frees the veteran of the development fee; the federal law, which has every investor pay it, lets nobody be freed. -/
theorem conflict : GenuineConflict (exemption .exemption) nobodyExempt := ⟨witness .development, conflict_for _⟩

/-- The same for the rent, where the land was allotted by the municipality. -/
theorem conflict_rent : GenuineConflict (exemption .exemption) nobodyExempt := ⟨witness .rent, conflict_for _⟩

/-- Control, the reading not taken: if čl. 32 only meant that a public budget bears the cost (čl. 33), nobody is freed of the fee. -/
theorem no_collision_if_costs_borne (s : Case) : ¬ Collide (exemption .costsBorne) nobodyExempt s := by
  intro ⟨_, _, d, hd, hn⟩
  have hd' : d = .paidByBudget := hd
  subst hd'
  exact hn (fun h => Decision.noConfusion h)

/-- Control: for a holder of a war honour the federal law itself makes the exemption, and nothing collides. -/
theorem no_collision_for_honours (m : Meaning) (s : Case) (h : s.honour = true) : ¬ Collide (exemption m) nobodyExempt s :=
  not_collide_of_defeated_right ⟨_, List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)), h⟩

end BihLaw.Findings.Bih4402
