import BihLaw.Defeasible

/-!
# BIH-2066, cross-check (MH-1824)

Second formalization, written without reading `BihLaw.Findings.Bih2066` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1824 and the text in `corpus/`.

FBiH Zakon o građevinskom zemljištu:

* Čl. 43: "Na neizgrađenom građevinskom zemljištu koje koriste privredno društvo i druga pravna lica, shodno se primjenjuju
  čl. 21., 24., 25. i 42. ovog zakona."
* Čl. 25 st. 1: the holder of undeveloped town building land in state ownership may offer it to the municipality before a
  taking-over ruling. St. 2: "Ukoliko općinsko vijeće ne prihvati ponudu iz prethodnog stava, raniji vlasnik može prenijeti
  pravo korištenja na treća lica ali ne po nižoj cijeni od one koja je ponuđena općini."
* Čl. 18 st. 1: "Privredno društvo i drugo pravno lice može prenijeti neizgrađeno gradsko građevinsko zemljište radi privođenja
  trajnoj namjeni predviđenoj odgovarajućim planom …, samo na općinu." St. 2: "bez naknade ili uz naknadu samo do visine
  vrijednosti ulaganja u zemljište koje se prenosi."
* Čl. 85 st. 1 t. 1 fines the company that "kao korisnik neizgrađenog gradskog građevinskog zemljišta prenese korištenje tog
  zemljišta na drugo lice protivno odredbi člana 18. st. 1. i 2.": čl. 18 is about passing on the use, as čl. 25 is.

**Readings.** Čl. 25 st. 2 adds a condition čl. 18 does not have: the municipality declined. Whether it is the *special* rule
turns on the words 'radi privođenja trajnoj namjeni' of čl. 18:

* as a condition (a rule for transfers with that purpose), the conditions cross, and the conflict is genuine (`conflict`);
* as a description of what every transfer of such land serves (its planned use is what town building land is for, čl. 2 and 3,
  and čl. 85 repeats the ban without the purpose), čl. 25 st. 2 with čl. 43 is strictly narrower and prevails
  (`settled_if_purpose_no_condition`).

No clause of the act orders the two articles or names the purpose as a limit.
-/

namespace BihLaw.Findings.Bih2066CrossCheck

open BihLaw

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)"
    article }

/-- A holder about to pass on town building land in state ownership. -/
structure Situation where
  /-- 'privredno društvo i drugo pravno lice' that uses the land (čl. 18, 43, 85) -/
  companyUser : Bool
  /-- 'neizgrađeno' -/
  undeveloped : Bool
  /-- offered to the municipality before a taking-over ruling (čl. 25 st. 1) -/
  offered : Bool
  /-- 'općinsko vijeće ne prihvati ponudu' (čl. 25 st. 2) -/
  declined : Bool
  /-- 'radi privođenja trajnoj namjeni' (čl. 18 st. 1) -/
  forPlannedUse : Bool
  /-- the price offered to the municipality, KM -/
  offeredPrice : Nat
  /-- the value of the investments in the land, KM -/
  investments : Nat
  deriving DecidableEq, Repr

inductive Recipient where
  | municipality | thirdPerson
  deriving DecidableEq, Repr

structure Conduct where
  recipient : Recipient
  /-- KM, 0 for a transfer without compensation -/
  price : Nat
  deriving DecidableEq, Repr

/-- Čl. 25 st. 2 with čl. 43: a company's undeveloped land, offered and declined. It may go to a third person, not for less than
the price offered to the municipality. -/
def toThirdPersons : Norm Situation Conduct where
  source := zakon "čl. 25 st. 2; čl. 43 st. 1"
  enacted := 20051130
  scope s := s.companyUser = true ∧ s.undeveloped = true ∧ s.offered = true ∧ s.declined = true
  deontic := .permission fun s c => c.recipient = .thirdPerson ∧ s.offeredPrice ≤ c.price

/-- Čl. 18 st. 1 and 2: a company transfers undeveloped land for its planned use. Only to the municipality, free or for at most
the investments. -/
def onlyToMunicipality : Norm Situation Conduct where
  source := zakon "čl. 18 st. 1 i 2; čl. 85 st. 1 t. 1"
  enacted := 20051130
  scope s := s.companyUser = true ∧ s.undeveloped = true ∧ s.forPlannedUse = true
  deontic := .duty fun s c => c.recipient = .municipality ∧ c.price ≤ s.investments

/-- Offered at 10.000 KM, the value of the investments, and declined; to be built on as planned. -/
def witness : Situation := ⟨true, true, true, true, true, 10000, 10000⟩

/-- A company offers its undeveloped land to the municipality for what it invested; the council declines; the company passes
the land for the same price to a third person who will build as planned. Čl. 25 with 43 allows it, čl. 18 forbids it. With the
purpose as a condition of čl. 18 the conditions cross: a transfer not offered first falls under čl. 18 only, one without that
purpose under čl. 25 only. -/
theorem conflict : GenuineConflict toThirdPersons onlyToMunicipality := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨.thirdPerson, 10000⟩, ⟨rfl, Nat.le_refl _⟩, ?_⟩, ?_⟩
  · intro h
    cases h.1
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · refine not_moreSpecific_of (t := ⟨true, true, true, true, false, 0, 0⟩) ⟨rfl, rfl, rfl, rfl⟩ ?_
      intro h
      cases h.2.2
    · refine not_moreSpecific_of (t := ⟨true, true, false, false, true, 0, 0⟩) ⟨rfl, rfl, rfl⟩ ?_
      intro h
      cases h.2.2.1

/-- Čl. 18 with the purpose read as no condition. -/
def onlyToMunicipalityAll : Norm Situation Conduct :=
  { onlyToMunicipality with scope := fun s => s.companyUser = true ∧ s.undeveloped = true }

/-- On that reading čl. 25 st. 2 with čl. 43, for land the municipality declined, is the special rule and prevails. -/
theorem settled_if_purpose_no_condition : Settled toThirdPersons onlyToMunicipalityAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, ⟨true, true, false, false, true, 0, 0⟩, ⟨rfl, rfl⟩, fun h => by cases h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2066CrossCheck
