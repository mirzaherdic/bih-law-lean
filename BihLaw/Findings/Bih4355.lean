import BihLaw.Defeasible

/-!
# BIH-4355: a stepparent of a killed civilian, Srednjobosanski kanton

Formalized in MH-3773.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23), applied from 1. 1. 2024 (čl. 58).
* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).

* FZ čl. 31: the benefit belongs to the family of a civilian killed or missing in the circumstances of čl. 10 st. 1 a). Čl. 33 d): 'očuh i maćeha'.
  Čl. 34 g): 'očuh i maćeha, koji su sa civilnom žrtvom rata živjeli u zajedničkom domaćinstvu najmanje tri godine prije njene smrti ili nestanka, imaju
  pravo na porodičnu invalidninu, ukoliko nema osoba iz tačke f) ovog člana' (f: 'roditelji i usvojioci').
* FZ čl. 12 st. 1, 2 (citizens, six months of residence in the Federation), čl. 6 st. 1, 13 st. 1, 14 st. 1 (who has no rights). The time limit of čl. 20
  is for the status on the ground of one's own damage, not for the family.
* SZ čl. 111 st. 1: the family has the benefit 'uz uvjete propisane ovim zakonom'. Čl. 113 st. 2: 'Očuh, maćeha i usvojitelj koji su izdržavali lice od
  kojeg izvode pravo ili ih je to lice izdržavalo najmanje pet godina prije smrti, imaju pravo na porodičnu invalidninu i ako su članovi uže porodice
  ostvarili to pravo.' No other article of SZ gives the stepparent the benefit.

**'Najmanje pet godina'** may belong to both limbs or only to the second ('ili ih je to lice izdržavalo'). The witness supported nobody and was supported
for four years, so has no right either way: `conflict` takes the first, `conflict_second_limb_only` the second. On the second, a stepparent who supported
the victim for any time has the right, and there nothing collides (`no_collision_if_support_of_any_length`). Common household (čl. 6 st. 3: 'ekonomska
zajednica') is not support: čl. 113 does not name it, and two earners in one household support neither the other.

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

namespace BihLaw.Findings.Bih4355

/-- A stepparent of a killed civilian who claims the family benefit ('porodična invalidnina'). -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH (FZ čl. 12 st. 1; SZ čl. 106 st. 1) -/
  citizen : Bool
  /-- residence ('prebivalište') in a municipality of the canton at the request (SZ čl. 106 st. 1, 165) -/
  residentInCanton : Bool
  /-- full months of residence in the Federation before the request (FZ čl. 12 st. 2) -/
  monthsInFederation : Nat
  /-- the stepchild was a civilian killed or missing in the circumstances of FZ čl. 10 st. 1 a) and SZ čl. 103 st. 1 and 3 -/
  stepchildKilledAsCivilian : Bool
  /-- there is a parent or adopter of the victim (FZ čl. 34 f) -/
  parentOrAdopter : Bool
  /-- full years in one household with the victim before the death -/
  yearsInHousehold : Nat
  /-- the applicant supported the victim ('izdržavali'), for whatever time -/
  supportedVictim : Bool
  /-- full years of that support before the death -/
  yearsSupportingVictim : Nat
  /-- full years in which the victim supported the applicant, before the death -/
  yearsSupportedByVictim : Nat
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

/-- FZ čl. 34 g) with čl. 12, 31, 33 d), 38 and 58 (quoted or named above). Conditions: a request since 1. 1. 2024, a citizen, six months of residence in
the Federation and residence in the canton, the stepparent of a civilian killed or missing in the war, three years in one household, no parent or
adopter. Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def stepparentsBenefit : Norm Applicant Act :=
  { source := federal "čl. 34 tač. g"
    enacted := 20230817
    scope := fun s => 20240101 ≤ s.requested ∧ s.citizen = true ∧ s.residentInCanton = true ∧ 6 ≤ s.monthsInFederation ∧
      s.stepchildKilledAsCivilian = true ∧ 3 ≤ s.yearsInHousehold ∧ s.parentOrAdopter = false
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- SZ čl. 113 st. 2, the five years in both limbs. -/
def fiveYearsBoth (s : Applicant) : Prop :=
  (s.supportedVictim = true ∧ 5 ≤ s.yearsSupportingVictim) ∨ 5 ≤ s.yearsSupportedByVictim

/-- SZ čl. 113 st. 2, the five years only for a stepparent whom the victim supported. -/
def fiveYearsSecond (s : Applicant) : Prop :=
  s.supportedVictim = true ∨ 5 ≤ s.yearsSupportedByVictim

/-- SZ čl. 113 st. 2 with čl. 111 (quoted above), for a claim the article reaches (`reach`). Compliant: a stepparent exercises the benefit only with the
`support` the article asks. -/
def supportNeededFor (support reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 113 st. 2"
    scope := reach
    deontic := .duty fun s a => a = .exercise → support s }

/-- The reading taken: the article reaches the family benefit of civilian victims, and the five years belong to both limbs. -/
def supportNeeded : Norm Applicant Act := supportNeededFor fiveYearsBoth fun _ => True

/-- A resident of Travnik who lived for four years in one household with a grown stepson, who supported them in that time and was killed by a shell in
1993; the stepson's parents are dead. The claim is of May 2025. -/
def witness : Applicant :=
  { requested := 20250512, citizen := true, residentInCanton := true, monthsInFederation := 500, stepchildKilledAsCivilian := true,
    parentOrAdopter := false, yearsInHousehold := 4, supportedVictim := false, yearsSupportingVictim := 0, yearsSupportedByVictim := 4,
    convictedOfListedCrime := false, servingSentence := false, sameRightElsewhere := false }

theorem stepparentsBenefit_applies : stepparentsBenefit.applies witness :=
  ⟨⟨by decide, rfl, rfl, by decide, rfl, by decide, rfl⟩, by
      intro e h
      simp only [stepparentsBenefit, List.mem_cons, List.not_mem_nil, or_false] at h
      rcases h with h | h | h <;> subst h <;> simp [witness]⟩

/-- Four years in one household and no parent: a right under FZ čl. 34 g). Four years of support by the victim and none of the victim: no right under SZ
čl. 113 st. 2. -/
theorem conflict : GenuineConflict stepparentsBenefit supportNeeded :=
  ⟨witness, ⟨stepparentsBenefit_applies, Norm.applies_of_no_exceptions rfl trivial, .exercise, rfl, fun h => by
      rcases h rfl with h | h
      · cases h.1
      · exact absurd h (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same witness when the five years belong only to the second limb. -/
theorem conflict_second_limb_only :
    GenuineConflictAt stepparentsBenefit (supportNeededFor fiveYearsSecond fun _ => True) witness :=
  ⟨⟨stepparentsBenefit_applies, Norm.applies_of_no_exceptions rfl trivial, .exercise, rfl, fun h => by
      rcases h rfl with h | h
      · cases h
      · exact absurd h (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: on that second reading a stepparent who supported the victim for any time has the right under both laws. -/
theorem no_collision_if_support_of_any_length (s : Applicant) (h : s.supportedVictim = true) :
    ¬ Collide stepparentsBenefit (supportNeededFor fiveYearsSecond fun _ => True) s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inl h

/-- Control, the reading not taken: if SZ spoke only of a benefit of the canton's own, it would not reach this claim. -/
theorem no_collision_if_only_cantonal_rights (s : Applicant) : ¬ Collide stepparentsBenefit (supportNeededFor fiveYearsBoth fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1

/-- Control: after five years of support by the victim nothing collides. -/
theorem no_collision_after_five_years (s : Applicant) (h : 5 ≤ s.yearsSupportedByVictim) : ¬ Collide stepparentsBenefit supportNeeded s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr h

end BihLaw.Findings.Bih4355
