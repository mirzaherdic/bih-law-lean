import BihLaw.Defeasible

/-!
# BIH-4209 (rejected): limits on a juvenile's contact with the family leave the two weekly letters or calls of the law (RS house rules of the correctional home 31/12 čl. 48 st. 2 with čl. 5; RS law on children and juveniles in criminal proceedings čl. 151 st. 1 tač. з)

Decided in MH-3678.

* **House rules** čl. 48 st. 2: 'Малољетници имају право на контактирање са члановима својих породица, правним заступницима, као и установама и организацијама … Евентуална ограничења о овом питању могуће је предузети
  уколико се процијени да могу штетно утицати на спровођење процеса преваспитања.'
* **House rules** čl. 5: 'Према малољетницима на извршењу васпитне мјере упућивања у васпитно-поправни дом могу се примјењивати само она ограничења која су нужна за остварење сврхе извршења васпитне мјере, у складу са
  Законом.' 'Закон' is the law below (čl. 2).
* **Law** čl. 151 st. 1 tač. з: 'примање пошту и по сопственом избору комуницирање у писаној форми или телефоном најмање два пута седмично'.

Why nothing collides. Čl. 48 st. 2 names no measure and no extent; it opens a power to limit. Čl. 5 says of every limit on these juveniles that only those 'у складу са Законом' may be applied. The power therefore stops at the
two weekly contacts the law secures, and keeps a field of its own: the law secures two, so contact beyond them may be limited (`still_limits`). This is an inference from čl. 5, not a clause 'осим ако': read without čl. 5, the two
provisions collide (`conflict_if_unbounded`).
-/

namespace BihLaw.Findings.Bih4209

open BihLaw

/-- One contact in writing or by telephone that a juvenile in the correctional home wants to make. -/
structure Contact where
  /-- The other side is a member of the family, a legal representative, an institution or an organisation (čl. 48 st. 2). -/
  namedInRules : Bool
  /-- The contact is the juvenile's own choice ('по сопственом избору'). -/
  ownChoice : Bool
  /-- Contacts of this kind the juvenile has already had in the week. -/
  earlierThisWeek : Nat
  /-- The home has assessed that it can harm the re-education ('уколико се процијени'). -/
  assessedHarmful : Bool
  deriving Repr

/-- What the home does with the contact. -/
inductive Act where
  | letsThrough
  | stops
  deriving Repr, DecidableEq

/-- How far the power of čl. 48 st. 2 goes. -/
inductive Power where
  /-- only as far as the law allows a limit (čl. 5; taken) -/
  | withinLaw
  /-- čl. 48 st. 2 read alone -/
  | unbounded
  deriving Repr, DecidableEq

/-- The house rules of the correctional home (a bylaw). Read from the page of the prison in Banja Luka, not from the gazette page; paragraphs are counted by position. -/
def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом",
    gazette := "Službeni glasnik Republike Srpske 31/12", article }

/-- The law on children and juveniles in criminal proceedings, 13/10 with 61/13 and 68/20 applied in this project. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- The contacts the law secures: of the juvenile's own choice, and not yet two in the week. -/
def Secured (s : Contact) : Prop := s.ownChoice = true ∧ s.earlierThisWeek < 2

/-- Law čl. 151 st. 1 tač. з (quoted above). Conditions encoded: a contact in writing or by telephone, of the juvenile's own choice, within the first two of the week. Complying: the home lets it through. -/
def twoContacts : Norm Contact Act :=
  { source := law "čl. 151 st. 1"
    scope := Secured
    deontic := .duty fun _ c => c = .letsThrough }

/-- House rules čl. 48 st. 2 with čl. 5 (quoted above). Conditions encoded: contact with one of the persons or bodies named, and the home's assessment that it can harm the re-education. Allowed: stopping the contact; on
`.withinLaw` only where the law does not secure it. -/
def mayLimit (p : Power) : Norm Contact Act :=
  { source := rules "čl. 48 st. 2, čl. 5"
    scope := fun s => s.namedInRules = true ∧ s.assessedHarmful = true
    deontic := .permission fun s c => c = .stops ∧ (p = .withinLaw → ¬ Secured s) }

/-- With čl. 5 the power never reaches a contact the law secures, so no situation brings the two together. -/
theorem not_genuine : ¬ GenuineConflict (mayLimit .withinLaw) twoContacts := by
  intro ⟨_, ⟨_, hb, c, ⟨_, hp⟩, _⟩, _⟩
  exact hp rfl hb.1

/-- The power keeps a field: a third contact in the week may be stopped. -/
theorem still_limits : ∃ s, (mayLimit .withinLaw).applies s ∧
    ∃ c, c = Act.stops ∧ (c = .stops ∧ (Power.withinLaw = .withinLaw → ¬ Secured s)) :=
  ⟨⟨true, true, 2, true⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .stops, rfl, rfl, fun _ h => absurd h.2 (by decide)⟩

/-- Control, the reading not taken: the home stops the week's first call to a brother because it assesses the contact as harmful. Čl. 48 st. 2 read alone allows it; the law secures the call. -/
theorem conflict_if_unbounded : GenuineConflict (mayLimit .unbounded) twoContacts :=
  ⟨⟨true, true, 0, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      .stops, ⟨rfl, fun h => Power.noConfusion h⟩, fun h => Act.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) id id⟩

end BihLaw.Findings.Bih4209
