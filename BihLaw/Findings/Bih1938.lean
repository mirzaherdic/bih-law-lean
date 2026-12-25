import BihLaw.Defeasible

/-!
# BIH-1938 (rejected): child born abroad of parents with the citizenship of Republika Srpska resident in the Federation: acquisition by consent (FBiH Zakon o državljanstvu čl. 26 st. 1) vs the list of proofs applied to births after 5. 5. 2016 (rulebook 85/16 čl. 21 st. 2)

Formalized in MH-1401. FBiH citizenship law ("law", 34/16); rulebook (85/16, 38/22, 26/25).

* Law čl. 26 st. 1: 'Dijete rođeno u inozemstvu, čiji roditelji u trenutku rođenja djeteta imaju državljanstvo Republike Srpske i prebivalište na teritoriji Federacije,
  stiče državljanstvo Federacije ukoliko su roditelji djeteta sa tim saglasni.' No date of birth.
* Rulebook čl. 21 st. 1: the party 'dužna je uz zahtjev … priložiti sljedeće dokaze'. St. 2: 'Odredba stava (1) ovog člana primjenjuje se za djecu koja su rođena u
  inozemstvu nakon stupanja na snagu Zakona (5. 5. 2016. godine).'

**Why nothing collides.** St. 2 limits 'odredba stava (1) ovog člana', the duty to enclose the listed papers. It does not say that čl. 26 of the law covers only those
children, and it refuses nobody.

* Where the same rulebook means to confine the law it says so: čl. 54 st. 2 'Odredba člana 31. Zakona … odnosi se na lice koje …' (BIH-1937).
* The provisions on the request and the decision carry no date: čl. 10 st. 2, 43, 74 st. 1 tač. b, 77 and 78. By čl. 77 st. 3 the request is decided 'u skladu s odredbama
  Zakona kojima su regulisana ta pitanja'; by čl. 78 st. 1 it is refused only if 'nisu ispunjeni propisani uvjeti', and st. 2 takes those from čl. 26 of the law.
* Čl. 77 st. 2 and čl. 78 st. 2 refer to the proofs of čl. 21. For an earlier birth that article lists none, and the facts are proved under the Zakon o upravnom
  postupku (rulebook čl. 6, law čl. 35).

So for a birth before that date the rulebook's list does not govern, and after it the list asks for proof of what the law asks for, the consent included
(`not_genuine`). A second ground, not needed here: the law may itself reach only births after its entry into force, and then nothing would be left to compare.

**What the rejection rests on.** Were st. 2 read as closing čl. 26 to children born earlier, there would be a conflict (`conflict_if_closed`). Its words do not say so.
-/

namespace BihLaw.Findings.Bih1938

open BihLaw

/-- A request for the citizenship of a child born abroad. -/
structure Child where
  bornAbroad : Bool
  /-- at the birth both parents had the citizenship of Republika Srpska and a residence in the Federation -/
  parentsRsResidentFbih : Bool
  parentsConsent : Bool
  /-- born after 5. 5. 2016 -/
  bornAfterLaw : Bool
  deriving DecidableEq, Repr

/-- What happens with the request. -/
structure Outcome where
  /-- the proofs of rulebook čl. 21 st. 1 tač. a are enclosed: birth abroad, parents' citizenship and residence, consent -/
  listedProofs : Bool
  acquired : Bool
  deriving DecidableEq, Repr

def law : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := "čl. 26 st. 1" }

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 21 st. 2" }

/-- The conditions of law čl. 26 st. 1. -/
def Entitled (c : Child) : Prop :=
  c.bornAbroad = true ∧ c.parentsRsResidentFbih = true ∧ c.parentsConsent = true

/-- Law čl. 26 st. 1 (quoted above): the child acquires the citizenship. -/
def consentGives : Norm Child Outcome :=
  { source := law
    enacted := 20160505
    scope := Entitled
    deontic := .duty fun _ o => o.acquired = true }

/-- Rulebook čl. 21 st. 1 tač. a with st. 2 (quoted above): for births after 5. 5. 2016 the listed proofs are enclosed. -/
def encloseList : Norm Child Outcome :=
  { source := rulebook
    enacted := 20161029
    scope := fun c => c.bornAbroad = true ∧ c.parentsRsResidentFbih = true ∧ c.bornAfterLaw = true
    deontic := .duty fun _ o => o.listedProofs = true }

/-- **The rejection**: in every situation both can be honoured. -/
theorem not_genuine : ¬ GenuineConflict consentGives encloseList :=
  fun ⟨_, hg⟩ => hg.1.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩

/-- Born in Graz in 2014, both parents agree. -/
def earlier : Child := ⟨true, true, true, false⟩

/-- The candidate's child: the law's rule governs, the rulebook's list does not. -/
theorem list_silent_on_earlier_births : consentGives.applies earlier ∧ ¬ encloseList.applies earlier :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.2⟩

/-- Čl. 21 st. 2 on the reading not taken: a child born earlier does not acquire the citizenship. -/
def closedToEarlier : Norm Child Outcome :=
  { source := rulebook
    enacted := 20161029
    scope := fun c => c.bornAbroad = true ∧ c.parentsRsResidentFbih = true ∧ c.bornAfterLaw = false
    deontic := .duty fun _ o => o.acquired = false }

theorem conflict_if_closed : GenuineConflict consentGives closedToEarlier := by
  refine ⟨earlier, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [consentGives, closedToEarlier, law, rulebook]) (fun h => h) (fun h => h)⟩
  intro o ⟨h1, h2⟩
  have h1' : o.acquired = true := h1
  have h2' : o.acquired = false := h2
  rw [h1'] at h2'
  exact Bool.noConfusion h2'

end BihLaw.Findings.Bih1938
