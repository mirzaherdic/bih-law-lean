import BihLaw.Defeasible

/-!
# BIH-1921 (rejected): an item delivered to the wrong body in Zapadnohercegovački kanton: not entered in the record books (FBiH Pravilnik o kancelarijskom poslovanju čl. 26 st. 3) vs entered in the books for dispatching post (ŽZH Pravilnik o uredskom poslovanju čl. 43 st. 2)

Formalized in MH-1398. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

**Why it is rejected: the two rules speak of different books.** Federal čl. 26 st. 3 ends: "Ovakvi akti se ne zavode u knjige evidencije."
'Zavođenje' is the rulebook's word for opening a record of a received act: chapter VII, 'Zavođenje akata', begins with the received post being
entered 'u odgovarajuće knjige evidencija' (čl. 29 st. 1). For the books of dispatch it uses another word: acts "upisuju se u knjigu za
otpremu pošte putem kurira" (čl. 74 st. 2). And the sentence just before has the same act sent on 'kurirom ili putem pošte', the two ways
of dispatch that have their own books (čl. 74 and 75). So the item gets no number in the registers of the wrong body and is entered as
outgoing post, which is what cantonal čl. 43 st. 2 asks: "Pismena iz stavka (1) upisuju se u knjige za otpremu pošte."

**The reading not taken.** Čl. 6 st. 3 tač. g and h count the books of dispatch among the auxiliary 'knjige evidencija'. If čl. 26 st. 3 meant those too,
the rulebooks would collide (`conflict_if_all_books`), but the federal rulebook would then also contradict itself for an urgent act sent by courier
(`wide_reading_contradicts_74`).
-/

namespace BihLaw.Findings.Bih1921

open BihLaw

/-- An act meant for someone else that the body sends on to its addressee. -/
structure Item where
  /-- urgent, and the addressee is in the same place (federal čl. 74 st. 2) -/
  urgentSamePlace : Bool
  deriving Repr

/-- Where the item is written down. -/
structure Entry where
  /-- in a register of received acts and files (federal čl. 6 st. 2) -/
  register : Bool
  /-- in a book for dispatching post (federal čl. 6 st. 3 tač. g, h; cantonal čl. 10 st. 3 tač. e, f) -/
  dispatchBook : Bool
  deriving Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 26 st. 3, last sentence, as read here: the item is not registered as a received act. -/
def fbihNotRegistered : Norm Item Entry :=
  { source := fbih "čl. 26 st. 3"
    enacted := 20191228
    scope := fun _ => True
    deontic := .duty fun _ c => c.register = false }

/-- Cantonal čl. 43 st. 2: "Pismena iz stavka (1) upisuju se u knjige za otpremu pošte." -/
def cantonDispatchBook : Norm Item Entry :=
  { source := canton "čl. 43 st. 2"
    enacted := 20210214
    scope := fun _ => True
    deontic := .duty fun _ c => c.dispatchBook = true }

/-- **The rejection**: an item entered in the book of dispatch and in no register meets both. -/
theorem not_genuine : ¬ GenuineConflict fbihNotRegistered cantonDispatchBook :=
  fun ⟨_, hc, _⟩ => hc.2.2 ⟨false, true⟩ ⟨rfl, rfl⟩

/-- The reading not taken: the item is entered in no book of čl. 6 at all. -/
def fbihNoBook : Norm Item Entry :=
  { fbihNotRegistered with deontic := .duty fun _ c => c.register = false ∧ c.dispatchBook = false }

theorem conflict_if_all_books : GenuineConflict fbihNoBook cantonDispatchBook :=
  ⟨⟨false⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => Bool.false_ne_true (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Federal čl. 74 st. 2: "Akti i drugi materijali koje treba hitno otpremiti drugim organima ili pravnim i fizičkim osobama u istom mjestu, upisuju
se u knjigu za otpremu pošte putem kurira i odmah dostavljaju kurirom." -/
def fbihCourierBook : Norm Item Entry :=
  { source := fbih "čl. 74 st. 2"
    enacted := 20191228
    scope := fun i => i.urgentSamePlace = true
    deontic := .duty fun _ c => c.dispatchBook = true }

/-- On that reading the federal rulebook would forbid the entry its own čl. 74 st. 2 orders. -/
theorem wide_reading_contradicts_74 : Collide fbihNoBook fbihCourierBook ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.false_ne_true (h.1.2.symm.trans h.2)⟩

/-- On the reading taken the two federal rules agree. -/
theorem agrees_with_74 (i : Item) : ¬ Collide fbihNotRegistered fbihCourierBook i :=
  fun hc => hc.2.2 ⟨false, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1921
