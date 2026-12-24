import BihLaw.Defeasible

/-!
# BIH-1696 (rejected): the records of replaced identity cards and the deletion of their data

State Zakon o ličnoj karti državljana Bosne i Hercegovine (Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08,
18/12). Examined in MH-1249.

* čl. 22 st. 1: "… vodi se i održava centralna evidencija putem elektronske obrade podataka … o izdatim, zamijenjenim
  i poništenim ličnim kartama." St. 3: "Nadležni organ vodi i održava mjesnu evidenciju … o ličnim kartama koje su u
  njegovoj jurisdikciji izdate, zamijenjene i poništene."
* čl. 23 st. 1: "Centralna, entitetske i mjesne evidencije sadrže sljedeće lične podatke: a) podaci sadržani u članu 6.
  st. 1. do 3. b) sve pojedinosti o nestanku lične karte … c) napomena o zabrani korištenja …"
* čl. 25 st. 2: "Podaci iz člana 23. ovog zakona brišu se pri izdavanju nove lične karte ili pet godina nakon isteka
  roka važenja lične karte."

**Why it is no conflict.** The candidate took čl. 22 to order that the data of a replaced card be kept. It does not say
so: it orders records *of* issued, replaced and cancelled cards. What personal data they hold is said by čl. 23, and
how long they hold them by čl. 25 st. 2, which names "podaci iz člana 23". An entry that a card was issued and has been
replaced, without the personal data of čl. 23, is a record of a replaced card and holds nothing čl. 25 st. 2 deletes
(`both_met`). This is proved on the reading of čl. 25 st. 2 that is hardest for the authority: deletion at the issue of
the new card in every case, not at a moment the authority may choose ('ili').

**čl. 23 against čl. 25 st. 2.** They do pull apart for a replaced card (the records 'contain' the data, the data 'are
deleted'), but the act orders them: čl. 25 st. 2 refers to čl. 23 and governs only the cards that have been followed by
a new one or expired five years ago. It is the special rule of one act (`deletion_settled_over_content`).

Not modelled: the note of čl. 23 st. 1 tač. c, which čl. 25 st. 3 keeps for its own period.
-/

namespace BihLaw.Findings.Bih1696

open BihLaw

/-- An identity card the authority has issued. -/
structure Card where
  /-- a new card has been issued to the holder, so this one is replaced -/
  newCardIssued : Bool
  /-- five years have passed since its term ran out -/
  fiveYearsExpired : Bool
  deriving Repr

/-- What the records hold about the card. -/
structure Entry where
  /-- the entry that the card was issued, replaced or cancelled -/
  status : Bool
  /-- the personal data of čl. 23 st. 1 tač. a and b -/
  personalData : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article }

/-- čl. 22 st. 1 and 3 (quoted above). Condition encoded: a card that was issued (every `Card`), replaced or not.
Compliant: the records have an entry of the card. -/
def keepRecord : Norm Card Entry :=
  { source := src "čl. 22 st. 1 i 3", enacted := 20020127,
    scope := fun _ => True,
    deontic := .duty fun _ e => e.status = true }

/-- čl. 23 st. 1 (quoted above): the records contain the personal data. -/
def content : Norm Card Entry :=
  { source := src "čl. 23 st. 1", enacted := 20020127,
    scope := fun _ => True,
    deontic := .duty fun _ e => e.personalData = true }

/-- čl. 25 st. 2 (quoted above). Conditions encoded: a new card has been issued, or five years have passed since the
term ran out. Compliant: the data of čl. 23 are not kept. -/
def deleteData : Norm Card Entry :=
  { source := src "čl. 25 st. 2", enacted := 20020127,
    scope := fun s => s.newCardIssued = true ∨ s.fiveYearsExpired = true,
    deontic := .duty fun _ e => e.personalData = false }

/-- For every card, one entry honours čl. 22 and čl. 25 st. 2: its status without the personal data. -/
theorem both_met (_s : Card) : ∃ e : Entry, e.status = true ∧ e.personalData = false :=
  ⟨⟨true, false⟩, rfl, rfl⟩

/-- The rejection: the two duties never collide. -/
theorem not_conflict : ¬ GenuineConflict keepRecord deleteData := by
  intro ⟨s, ⟨_, _, hclash⟩, _⟩
  obtain ⟨e, h⟩ := both_met s
  exact hclash e h

/-- The rule on deletion is the special rule against čl. 23, which it names. -/
theorem deletion_settled_over_content : Settled deleteData content :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨⟨false, false⟩, trivial, by simp [deleteData]⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1696
