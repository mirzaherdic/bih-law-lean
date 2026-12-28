import BihLaw.Patterns.Numeric

/-!
# BIH-2396, cross-check (MH-2199)

Second formalization, written from the articles before the first one was opened.

* Zakon o veterinarstvu u Bosni i Hercegovini (34/02), čl. 93 st. 2: the responsible person of a legal person is fined
  1.740 to 43.000 KM for a misdemeanour of st. 1.
* State Zakon o prekršajima (41/07 to 65/20), čl. 19 st. 3: a law may lay down at most 20.000 KM for a responsible person.

The limits of čl. 19 are written here once, over any facts `F`, and used by the cross-checks of BIH-2397 to 2400.

**Whom čl. 19 binds.** It says 'može se propisati', so its first addressee is whoever lays a fine down. It is read here as
a limit on the fine imposed too: čl. 1 says the law governs those who decide on misdemeanours of the laws of BiH, and čl. 8
st. 2 counts Poglavlje II, where čl. 19 stands, among the general substantive rules the court applies. No clause says this,
so it is an inference; `no_conflict_if_legislator_only` proves that nothing collides on the other reading.

**What is left out of every case**: mitigation, which čl. 8 st. 2 leaves to the law of the court, and the bodies čl. 15d
exempts.
-/

namespace BihLaw.Findings.Bih2396CrossCheck

open BihLaw.Patterns

/-- The kinds of offender čl. 19 distinguishes. -/
inductive Offender where
  /-- 'fizičko lice' -/
  | fizickoLice
  /-- 'pojedinac obavljajući samostalnu poslovnu djelatnost' (st. 5) -/
  | samostalniPoduzetnik
  /-- 'odgovorno lice u pravnom licu' -/
  | odgovornoLice
  /-- 'pravno lice' -/
  | pravnoLice
  deriving DecidableEq

/-- A misdemeanour of a rule of the institutions of BiH and the fine for it. No mitigating circumstances, and the offender
is none of the bodies that čl. 15d exempts. -/
structure Case (F : Type) where
  offender : Offender
  /-- A law lays the misdemeanour down (st. 3, 5), not a decision of the Council of Ministers (čl. 4; st. 4). -/
  byLaw : Bool
  /-- 'prekršaj iz oblasti poreza i carina' (st. 6). -/
  taxOrCustoms : Bool
  /-- A fine is imposed on an offender; false: a lawmaker lays a fine down. -/
  imposing : Bool
  /-- What the special law asks for. -/
  facts : F

/-- The fine. -/
abbrev Fine := Qty .fening

def limitSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20"
    article := article }

/-- čl. 19 st. 6: 'Za prekršaj iz oblasti poreza i carina, novčane kazne mogu se propisati u višestrukom iznosu … ali ne u
iznosu većem od 200.000,00 KM.' A rule of its own for tax and customs. -/
def taxFines {F : Type} : Exception (Case F) :=
  { source := limitSource "čl. 19 st. 6", holds := fun s => s.taxOrCustoms = true }

/-- The highest fines of st. 3 (the entrepreneur has st. 5, so that line is never used by `maxFine`). -/
def highest : Offender → Fine
  | .fizickoLice => km 10000
  | .samostalniPoduzetnik => km 20000
  | .odgovornoLice => km 20000
  | .pravnoLice => km 200000

/-- The lowest fines of st. 2. The entrepreneur is a natural person, and st. 2 has no other amount for one. -/
def lowest : Offender → Fine
  | .fizickoLice => km 30
  | .samostalniPoduzetnik => km 30
  | .odgovornoLice => km 50
  | .pravnoLice => km 500

/-- čl. 19 st. 3: 'Zakonom se može propisati fizičkom licu novčana kazna u najvećem iznosu od 10.000,00 KM, odgovornom licu
u pravnom licu novčana kazna u najvećem iznosu od 20.000,00 KM, a pravnom licu novčana kazna u najvećem iznosu od
200.000,00 KM.' Conditions: a law lays the fine down; the offender is not the entrepreneur of st. 5. In 41/07, published
4 June 2007, in force on the eighth day. -/
def maxFine {F : Type} : Norm (Case F) Fine :=
  { source := limitSource "čl. 19 st. 3"
    enacted := 20070612
    scope := fun s => s.byLaw = true ∧ s.offender ≠ .samostalniPoduzetnik
    exceptions := [taxFines]
    deontic := .duty fun s c => c ≤ highest s.offender }

/-- čl. 19 st. 5: 'Za prekršaj, koji počini pojedinac obavljajući samostalnu poslovnu djelatnost, zakonom se može propisati
novčana kazna u najvećem iznosu od 20.000,00 KM …'. Also in 41/07. -/
def maxFineBusiness {F : Type} : Norm (Case F) Fine :=
  { source := limitSource "čl. 19 st. 5"
    enacted := 20070612
    scope := fun s => s.byLaw = true ∧ s.offender = .samostalniPoduzetnik
    exceptions := [taxFines]
    deontic := .duty fun s c => c ≤ highest s.offender }

/-- čl. 19 st. 2: 'Fizičkom licu može se propisati novčana kazna u najmanjem iznosu od 30,00 KM, odgovornom licu u pravnom
licu u najmanjem iznosu od 50,00 KM, a pravnom licu u najmanjem iznosu od 500,00 KM.' For laws and other rules alike, and
for every offender: the paragraph is one rule with an amount for each. Its amounts are of 36/14, published 12 May 2014, in
force on the eighth day. -/
def minFine {F : Type} : Norm (Case F) Fine :=
  { source := limitSource "čl. 19 st. 2"
    enacted := 20140520
    scope := fun _ => True
    exceptions := [taxFines]
    deontic := .duty fun s c => lowest s.offender ≤ c }

/-- The other reading of čl. 19: the limit speaks only to whoever lays a fine down. -/
def legislatorOnly {F : Type} (n : Norm (Case F) Fine) : Norm (Case F) Fine :=
  { n with scope := fun s => n.scope s ∧ s.imposing = false }

/-- A rule for imposing fines meets no limit that speaks only to lawmakers. -/
theorem not_genuine_legislatorOnly {F : Type} {p n : Norm (Case F) Fine}
    (h : ∀ s, p.scope s → s.imposing = true) : ¬ GenuineConflict p (legislatorOnly n) := by
  intro ⟨s, ⟨hp, hn, _⟩, _⟩
  have h₁ := h s hp.1
  have h₂ : s.imposing = false := hn.1.2
  rw [h₁] at h₂
  cases h₂

/-- An earlier, narrower state law against a limit of the later general one: *specialis* and *posterior* point opposite
ways, so a collision is genuine. -/
theorem genuine_of_special_earlier {F : Type} {p n : Norm (Case F) Fine} (s : Case F) (hc : Collide p n s)
    (ho : SameOrder p n) (hr : SameRank p n) (ha : p.source.act ≠ n.source.act)
    (hs : MoreSpecific p n) (h0 : 0 < p.enacted) (hd : p.enacted < n.enacted) : GenuineConflict p n :=
  ⟨s, hc, unsettled_specialis_posterior ⟨ho, hr, hs⟩ ⟨ho.symm, hr.symm, ha.symm, h0, hd⟩⟩

/-! ## The veterinary law -/

/-- The fact čl. 93 st. 2 asks for. -/
structure Vet where
  /-- The legal person committed a misdemeanour of čl. 93 st. 1 ('za prekršaj iz stava 1. ovog člana'). -/
  misdemeanour93 : Bool

/-- čl. 93 st. 2: 'Novčanom kaznom od 1.740 KM do 43.000 KM, za prekršaj iz stava 1.ovog člana, kaznit će se odgovorno lice
pravnog lica.' Conditions: a responsible person of a legal person; a misdemeanour of st. 1; it stands in a law; a fine is
imposed. 34/02 was published on 22 November 2002 and came into force on the eighth day (čl. 103). -/
def vetFine : Norm (Case Vet) Fine :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Zakon o veterinarstvu u Bosni i Hercegovini"
        gazette := "Službeni glasnik BiH 34/02"
        article := "čl. 93 st. 2" }
    enacted := 20021130
    scope := fun s => s.offender = .odgovornoLice ∧ s.byLaw = true ∧ s.imposing = true ∧ s.facts.misdemeanour93 = true
    deontic := .permission fun _ c => km 1740 ≤ c ∧ c ≤ km 43000 }

/-- The director of a company that does not keep the prescribed records (čl. 93 st. 1 tač. 2). -/
def witness : Case Vet :=
  { offender := .odgovornoLice, byLaw := true, taxOrCustoms := false, imposing := true, facts := ⟨true⟩ }

theorem collide : Collide vetFine maxFine witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [vetFine]⟩, ⟨⟨rfl, by decide⟩, by simp [maxFine, taxFines, witness]⟩, ?_⟩
  exact ⟨km 43000, by decide, by show ¬ (km 43000 ≤ highest .odgovornoLice); decide⟩

theorem vet_narrower : MoreSpecific vetFine maxFine := by
  refine ⟨fun t h => ⟨h.2.1, by rw [h.1]; decide⟩, ⟨{ witness with offender := .pravnoLice }, ⟨rfl, by decide⟩, ?_⟩⟩
  intro h
  exact absurd h.1 (by decide)

/-- **The conflict.** The director of a company that keeps no prescribed records is fined for a misdemeanour of čl. 93
st. 1. St. 2 allows 43.000 KM; the misdemeanour law stops at 20.000 KM for a responsible person where a law lays the fine
down. The veterinary law is special and earlier, the misdemeanour law general and later, and neither says which prevails. -/
theorem conflict : GenuineConflict vetFine maxFine :=
  genuine_of_special_earlier witness collide rfl rfl (by decide) vet_narrower (by decide) (by decide)

/-- Control: if čl. 19 speaks only to whoever lays a fine down, nothing collides. -/
theorem no_conflict_if_legislator_only : ¬ GenuineConflict vetFine (legislatorOnly maxFine) :=
  not_genuine_legislatorOnly fun _ h => h.2.2.1

/-- Control: the collision is only in what the older law allows. A fine of 20.000 KM keeps both. -/
theorem fine_within_both : km 1740 ≤ km 20000 ∧ km 20000 ≤ km 43000 ∧ km 20000 ≤ highest .odgovornoLice := by decide

end BihLaw.Findings.Bih2396CrossCheck
