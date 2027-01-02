import BihLaw.Defeasible

/-!
# BIH-4354: the age of a widow or widower for the family benefit, Srednjobosanski kanton

Formalized in MH-3773.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23), applied from 1. 1. 2024 (čl. 58).
* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).

* FZ čl. 31: 'Pravo na porodičnu invalidninu ostvaruju članovi porodice osobe koja je poginula ili nestala u okolnostima iz člana 10. stav (1) tačka a)
  ovog zakona, pod uslovom da je u momentu pogibije ili nestanka bila civil.' Čl. 33 a): the spouse. Čl. 34 a): 'udovica - kad navrši 50 godina života
  ili udovac - kad navrši 60 godina života, a i prije navršenih 50 godina, odnosno 60 godina života, ako su nesposobni za privređivanje'.
* FZ čl. 12 st. 1, 2 (citizens, six months of residence in the Federation), čl. 6 st. 1, 13 st. 1, 14 st. 1 (who has no rights). The time limit of čl. 20
  is for the status on the ground of one's own damage, not for the family.
* SZ čl. 111 st. 1: the family has the benefit 'uz uvjete propisane ovim zakonom'. Čl. 112 st. 1 tač. 1: 'udovica kad navrši 55 godina života ili udovac
  kad navrši 65 godina života, a i prije navršenih 55 godina, odnosno 65 godina života ako su nesposobni za privređivanje'. St. 3: 'bez obzira na uvjete
  iz stava 1. tačke 1.' for a spouse who shares the benefit with a child. St. 4: 'Izuzetno', the spouse of an invalid who had the care supplement until
  death, after five years of common life, without work or pension.

**The reading taken.** 'Pravo … utvrđeno ovim zakonom' in SZ is the benefit both laws name, on the canton's conditions. For it: SZ čl. 1 'bliže'
regulates 'osnovna prava civilnih žrtava rata i članova njihovih porodica', so rights that exist; čl. 104 gives persons recognised under the rules
applied in the Federation their rights 'u obimu i pod uvjetima propisanim ovim zakonom'; the benefits have the same names and grounds, and the centre
decides on them (čl. 130; FZ čl. 12 st. 6, 38). FZ čl. 4 lets a canton widen the rights, not narrow them, and čl. 56 orders it to align its rules.
Against it: FZ čl. 11 st. 2 says that these benefits 'ostvaruju se po ovom zakonu', so SZ may be read as speaking only of a benefit of the canton's
own; and SZ čl. 122 st. 1 denies its rights to whoever has them 'prema drugim propisima'. If FZ were such an 'other' rule, SZ would leave its
beneficiaries to FZ; but FZ čl. 6 st. 1 says the same, so each law would send them to the other, and both clauses are read as meaning rules on other
persons (veterans, insured persons). No clause excludes the other reading: it is the control `no_collision_if_only_cantonal_rights`.

**Priority.** Two legal orders and no clause by which one yields. The federal law is the one to apply; that does not settle the pair.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced this provision. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4354

inductive Spouse where
  | widow
  | widower
  deriving DecidableEq, Repr

/-- A surviving spouse, not remarried, who claims the family benefit ('porodična invalidnina'). -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH (FZ čl. 12 st. 1; SZ čl. 106 st. 1) -/
  citizen : Bool
  /-- residence ('prebivalište') in a municipality of the canton at the request (SZ čl. 106 st. 1, 165) -/
  residentInCanton : Bool
  /-- full months of residence in the Federation before the request (FZ čl. 12 st. 2) -/
  monthsInFederation : Nat
  spouse : Spouse
  /-- completed years of age -/
  age : Nat
  /-- unfit to earn ('nesposobni za privređivanje') -/
  unfitToEarn : Bool
  /-- shares the benefit with a child who has it (FZ čl. 34 c; SZ čl. 112 st. 3) -/
  sharesWithChild : Bool
  /-- the spouse was a civilian killed or missing in the circumstances of FZ čl. 10 st. 1 a) and SZ čl. 103 st. 1 and 3 -/
  spouseKilledAsCivilian : Bool
  /-- the case of SZ čl. 112 st. 4: an invalid with the care supplement until death, and its other conditions -/
  spouseOfCareBeneficiary : Bool
  /-- finally convicted of a crime named in FZ čl. 13 st. 1 -/
  convictedOfListedCrime : Bool
  /-- serving a prison sentence of six months or more (FZ čl. 14 st. 1) -/
  servingSentence : Bool
  /-- uses or can use the same right under other rules (FZ čl. 6 st. 1), without the choice of st. 2 -/
  sameRightElsewhere : Bool

inductive Act where
  /-- the right is exercised: claimed and recognised on this request -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- The age of FZ čl. 34 a). -/
def federalAge : Spouse → Nat
  | .widow => 50
  | .widower => 60

/-- The age of SZ čl. 112 st. 1 tač. 1. -/
def cantonalAge : Spouse → Nat
  | .widow => 55
  | .widower => 65

/-- FZ čl. 34 a) with čl. 12, 31, 33 a), 38 and 58 (quoted or named above). Conditions: a request since 1. 1. 2024, a citizen, six months of residence in
the Federation and residence in the canton, the spouse of a civilian killed or missing in the war, and the age of 50 or 60 or unfitness to earn.
Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def familyBenefit : Norm Applicant Act :=
  { source := federal "čl. 34 tač. a"
    enacted := 20230817
    scope := fun s => 20240101 ≤ s.requested ∧ s.citizen = true ∧ s.residentInCanton = true ∧ 6 ≤ s.monthsInFederation ∧
      s.spouseKilledAsCivilian = true ∧ (federalAge s.spouse ≤ s.age ∨ s.unfitToEarn = true)
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- SZ čl. 112 st. 1 tač. 1 and st. 3 with čl. 111 (quoted above), for a claim the article reaches (`reach`). Compliant: the benefit is exercised only from
55 or 65, or by a spouse unfit to earn, or together with a child. Exception: st. 4. -/
def laterAgeFor (reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 112 st. 1 tač. 1"
    scope := reach
    exceptions := [ { source := cantonal "čl. 112 st. 4", holds := fun s => s.spouseOfCareBeneficiary = true } ]
    deontic := .duty fun s a => a = .exercise → cantonalAge s.spouse ≤ s.age ∨ s.unfitToEarn = true ∨ s.sharesWithChild = true }

/-- The reading taken: the article reaches the family benefit of civilian victims. -/
def laterAge : Norm Applicant Act := laterAgeFor fun _ => True

/-- The surviving spouse of a civilian killed by a shell in 1993, a resident of Travnik, fit to earn, whose children are grown; the claim is of May 2025. -/
def witness (p : Spouse) (age : Nat) : Applicant :=
  { requested := 20250512, citizen := true, residentInCanton := true, monthsInFederation := 500, spouse := p, age := age, unfitToEarn := false,
    sharesWithChild := false, spouseKilledAsCivilian := true, spouseOfCareBeneficiary := false, convictedOfListedCrime := false, servingSentence := false, sameRightElsewhere := false }

/-- At every age between the two limits the federal law gives the benefit and the canton's does not. -/
theorem conflict_at (p : Spouse) (age : Nat) (hf : federalAge p ≤ age) (hc : age < cantonalAge p) :
    GenuineConflictAt familyBenefit laterAge (witness p age) :=
  ⟨⟨⟨⟨by simp [witness], rfl, rfl, by simp [witness], rfl, Or.inl hf⟩, by
      intro e h
      simp only [familyBenefit, List.mem_cons, List.not_mem_nil, or_false] at h
      rcases h with h | h | h <;> subst h <;> simp [witness]⟩,
      ⟨trivial, by
        intro e h
        simp only [laterAge, laterAgeFor, List.mem_cons, List.not_mem_nil, or_false] at h
        subst h; simp [witness]⟩,
      .exercise, rfl, fun h => by
        rcases h rfl with h | h | h
        · exact Nat.not_le_of_lt hc h
        · cases h
        · cases h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness is a widow of 52: she has the benefit under FZ čl. 34 a), and under SZ čl. 112 only from 55. -/
theorem conflict : GenuineConflict familyBenefit laterAge :=
  ⟨witness .widow 52, conflict_at .widow 52 (by decide) (by decide)⟩

/-- The same for a widower of 62. -/
theorem conflict_widower : GenuineConflictAt familyBenefit laterAge (witness .widower 62) :=
  conflict_at .widower 62 (by decide) (by decide)

/-- Control, the reading not taken: if SZ spoke only of a benefit of the canton's own, it would not reach this claim. -/
theorem no_collision_if_only_cantonal_rights (s : Applicant) : ¬ Collide familyBenefit (laterAgeFor fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1

/-- Control: from 55 or 65 on nothing collides. -/
theorem no_collision_from_cantonal_age (s : Applicant) (h : cantonalAge s.spouse ≤ s.age) : ¬ Collide familyBenefit laterAge s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inl h

/-- Control: a spouse unfit to earn has the benefit at any age under both laws. -/
theorem no_collision_if_unfit (s : Applicant) (h : s.unfitToEarn = true) : ¬ Collide familyBenefit laterAge s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr (Or.inl h)

end BihLaw.Findings.Bih4354
