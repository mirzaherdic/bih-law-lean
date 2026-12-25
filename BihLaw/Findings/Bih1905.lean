import BihLaw.Defeasible

/-!
# BIH-1905 (rejected): number of a child born abroad: authority of a place with an effective link where no parent ever had a residence in BiH (state number law čl. 10 st. 1) vs of the parents' place of birth where the last residence is not known (rulebook 39/02 čl. 2 st. 3)

Formalized in MH-1393. State Zakon o jedinstvenom matičnom broju (Službeni glasnik BiH 32/01 to 84/15); rulebook 39/02 with 2/09, read in the Agency's copies.

* Law čl. 10 st. 1, last sentence: 'Ako ni jedan od roditelja nije nikada imao prebivalište u BiH, lice upisuje nadležni organ u mjestu u BiH sa kojim jedan ili
  oba roditelja mogu uspostaviti efektivnu vezu.' The sentences before it give the authority of the parents' last residence, or of the only one.
* Rulebook čl. 2 st. 3: 'JMB dodjeljuje nadležni organ po mjestu posljednjeg prebivališta u Bosni i Hercegovini oba ili jednog roditelja, a ukoliko isto nije
  poznato, nadležni organ po mjestu rođenja roditelja, nakon upisa djeteta u matičnu knjigu rođenih.'

**Why it is rejected: the two have no common case.** 'Isto' is the last residence. A residence that 'nije poznato' is one that existed and cannot be found; the
law speaks of parents who never had one. The two cases differ in fact, and the same ministry's instruction 30/16 (čl. 3 st. 2 and 3) keeps them apart in one article:
'nije nikada imao prebivalište' in st. 2, 'Ako nije moguće utvrditi posljednje prebivalište' in st. 3. The law has no rule for the unknown residence, so the rulebook's
fallback fills a real gap and does not repeat or change the law's last sentence. Under this reading nothing collides (`not_genuine`).

**The reading not taken.** If 'nije poznato' also covered parents who never had a residence, the rulebook would name the place of birth where the law lets the parents
establish a link elsewhere, and that would be a conflict (`conflict_if_never_counts_as_unknown`), though not where the place of birth is itself the link
(`no_collision_if_birthplace_linked`). It is not taken: the words do not say it, and a bylaw that can be read in line with its law is so read.
-/

namespace BihLaw.Findings.Bih1905

open BihLaw

/-- A child of citizens, born abroad. Places are numbers. -/
structure Child where
  /-- a parent at some time had a residence in BiH -/
  everResident : Bool
  /-- the last residence can be established -/
  residenceKnown : Bool
  /-- a parent's place of birth in BiH -/
  parentBornIn : Nat
  /-- places with which a parent can establish an effective link -/
  links : List Nat
  deriving Repr

def law : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju",
    gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article := "čl. 10 st. 1" }

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o obrascima, načinu određivanja, izdavanja, poništavanja i zamjene jedinstvenog matičnog broja, evidencijama i načinu upisivanja jedinstvenog matičnog broja u matične knjige",
    gazette := "Službeni glasnik BiH 39/02, 2/09", article := "čl. 2 st. 3" }

/-- Law čl. 10 st. 1, last sentence. Condition: neither parent ever had a residence in BiH. The conduct is the place whose authority assigns the number. -/
def linkedPlace : Norm Child Nat :=
  { source := law
    enacted := 20020328
    scope := fun k => k.everResident = false
    deontic := .duty fun k p => p ∈ k.links }

/-- Rulebook čl. 2 st. 3, the fallback. Condition: the last residence, which existed, is not known. -/
def parentsBirthplace : Norm Child Nat :=
  { source := rulebook
    enacted := 20021224
    scope := fun k => k.everResident = true ∧ k.residenceKnown = false
    deontic := .duty fun k p => p = k.parentBornIn }

/-- **The rejection**: no child falls under both rules. -/
theorem no_common_case (k : Child) : ¬ (linkedPlace.applies k ∧ parentsBirthplace.applies k) :=
  fun ⟨h1, h2⟩ => Bool.noConfusion (h1.1.symm.trans h2.1.1)

theorem not_genuine : ¬ GenuineConflict linkedPlace parentsBirthplace :=
  fun ⟨k, hc, _⟩ => no_common_case k ⟨hc.1, hc.2.1⟩

/-- Neither rule is empty. -/
theorem both_have_cases : (∃ k, linkedPlace.applies k) ∧ ∃ k, parentsBirthplace.applies k :=
  ⟨⟨⟨false, false, 1, [2]⟩, Norm.applies_of_no_exceptions rfl rfl⟩,
    ⟨⟨true, false, 1, [2]⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩⟩⟩

/-! ## The reading not taken -/

/-- 'Nije poznato' read as 'there is none to be named'. -/
def broadFallback : Norm Child Nat :=
  { parentsBirthplace with scope := fun k => ¬ (k.everResident = true ∧ k.residenceKnown = true) }

/-- A parent born in Bihać (1), the family's only link in Mostar (2). -/
theorem conflict_if_never_counts_as_unknown : GenuineConflict linkedPlace broadFallback := by
  refine ⟨⟨false, false, 1, [2]⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun h => Bool.noConfusion h.1), ?_⟩,
    unsettled_of_rank_ne (by simp [linkedPlace, broadFallback, parentsBirthplace, law, rulebook]) (fun h => h) (fun h => h)⟩
  intro p ⟨h1, h2⟩
  have h1' : p ∈ [2] := h1
  have h2' : p = 1 := h2
  subst h2'
  exact absurd h1' (by decide)

theorem no_collision_if_birthplace_linked (k : Child) (h : k.parentBornIn ∈ k.links) :
    ¬ Collide linkedPlace broadFallback k :=
  fun hc => hc.2.2 k.parentBornIn ⟨h, rfl⟩

end BihLaw.Findings.Bih1905
