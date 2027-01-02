import BihLaw.Defeasible

/-!
# BIH-4013: declaration of property on an electronic form (Una-Sana law čl. 17a st. 1) vs forms signed by hand and brought or sent by registered post (decree on the Register čl. 8 st. 5)

Formalized in MH-3535.

* Law (17/22, 10/23, 20/24) čl. 17a st. 1, in force 3 August 2024: 'Kada se za to stvore tehničke pretpostavke, Ured će omogućiti da se prijava imovine može podnositi na elektronskom obrascu u skladu sa odredbama Zakona o elektronskom
  potpisu BiH.' St. 2: 'Uputstvo o načinu podnošenja elektronskih prijava donosi Ured.'
* Decree (20/22, 15/24) čl. 8 st. 5: 'Obrazac prijave imovine i Obrazac tabele moraju biti svojeručno potpisani i dostavljeni Uredu, neposredno ili preporučenom poštanskom pošiljkom.'

Čl. 17a orders the Office to open the way; once it is open the declaration 'se … može podnositi' electronically, which is the permission formalized here. The decree knows two ways of delivery, and electronic filing is neither. So the
result does not depend on whether an electronic signature counts as one made by hand (`collide_even_if_equal_signature`); the state law on electronic signature is not in `corpus/` and nothing is taken from it.

Whether the Office has opened electronic filing was not found. Until then nothing collides (`no_collision_before_opening`).
-/

namespace BihLaw.Findings.Bih4013

/-- An official who owes a declaration of property, on the day of filing. -/
structure Case where
  /-- čl. 17a st. 1: 'tehničke pretpostavke' exist -/
  technicalMeans : Bool
  /-- čl. 17a st. 1: the Office has made electronic filing possible -/
  opened : Bool
  deriving Repr, DecidableEq

inductive Signature where
  | byHand
  /-- electronic, in accordance with the law on electronic signature -/
  | electronic
  deriving Repr, DecidableEq

inductive Delivery where
  /-- 'neposredno' -/
  | inPerson
  /-- 'preporučenom poštanskom pošiljkom' -/
  | registeredPost
  | electronic
  deriving Repr, DecidableEq

/-- Conduct: how the official files the forms. Filing twice, electronically and on paper, is not electronic filing alone: see `no_collision_if_paper_too`. -/
structure Filing where
  signature : Signature
  delivery : Delivery
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24", article := "čl. 17a st. 1" }

def decreeSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca javnih funkcija u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/22, 15/24", article := "čl. 8 st. 5" }

/-- Law čl. 17a st. 1, quoted above. Conditions: the technical means exist and the Office has opened electronic filing. Allows: a declaration with an electronic signature, filed electronically. -/
def electronicFiling : Norm Case Filing :=
  { source := lawSource
    enacted := 20240803
    scope := fun s => s.technicalMeans = true ∧ s.opened = true
    deontic := .permission fun _ c => c.signature = .electronic ∧ c.delivery = .electronic }

/-- Decree čl. 8 st. 5, quoted above. It covers every declaration. Compliant: signed by hand, and delivered in person or by registered post. -/
def handSigned : Norm Case Filing :=
  { source := decreeSource
    enacted := 20220623
    scope := fun _ => True
    deontic := .duty fun _ c => c.signature = .byHand ∧ (c.delivery = .inPerson ∨ c.delivery = .registeredPost) }

/-- The Office has opened electronic filing and an official files the yearly declaration that way. -/
def witness : Case := { technicalMeans := true, opened := true }

def electronically : Filing := { signature := .electronic, delivery := .electronic }

/-- Electronic filing is open and an official uses it, and it alone. The law allows that; the decree requires a signature by hand and delivery in person or by registered post. A law and a bylaw, neither yields: the decree is unlawful where it
collides. -/
theorem conflict : GenuineConflict electronicFiling handSigned :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      electronically, ⟨rfl, rfl⟩, fun h => Signature.noConfusion h.1⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior electronicFiling handSigned :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- The decree if an electronic signature counted as one made by hand. -/
def handSignedOrEquivalent : Norm Case Filing :=
  { handSigned with deontic := .duty fun _ c => c.delivery = .inPerson ∨ c.delivery = .registeredPost }

/-- The two ways of delivery still leave electronic filing out. -/
theorem collide_even_if_equal_signature : Collide electronicFiling handSignedOrEquivalent witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    electronically, ⟨rfl, rfl⟩, fun h => h.elim (fun e => Delivery.noConfusion e) (fun e => Delivery.noConfusion e)⟩

theorem no_collision_before_opening (s : Case) (h : s.opened = false) : ¬ Collide electronicFiling handSigned s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

/-- The decree if it spoke only of forms on paper: whoever files electronically breaks nothing. The paragraph does not say so. -/
def handSignedPaperOnly : Norm Case Filing :=
  { handSigned with deontic := .duty fun _ c => c.delivery = .electronic ∨ (c.signature = .byHand ∧ (c.delivery = .inPerson ∨ c.delivery = .registeredPost)) }

theorem no_collision_if_paper_only (s : Case) : ¬ Collide electronicFiling handSignedPaperOnly s := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn (Or.inl hp.2)

/-- What an official can do to be safe: file both ways. Conduct: (filed electronically, filed on paper signed by hand). -/
def electronicRequired : Norm Case (Bool × Bool) :=
  { source := lawSource, scope := electronicFiling.scope, deontic := .duty fun _ c => c.1 = true }

def paperRequired : Norm Case (Bool × Bool) :=
  { source := decreeSource, scope := fun _ => True, deontic := .duty fun _ c => c.2 = true }

/-- Were čl. 17a a duty to file electronically instead of a permission, filing twice would meet both: the clash is between what may be done and what must. -/
theorem no_collision_if_paper_too (s : Case) : ¬ Collide electronicRequired paperRequired s :=
  fun h => h.2.2 (true, true) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4013
