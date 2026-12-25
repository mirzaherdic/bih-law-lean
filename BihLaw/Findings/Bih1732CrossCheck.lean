import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1732, cross-check (MH-1532)

Second formalization, written without reading `BihLaw.Findings.Bih1732` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the texts in
`corpus/state/zakon-o-putnim-ispravama-bosne-i-hercegovine/` and
`corpus/fbih/pravilnik-o-dodjeljivanju-identifikacionih-brojeva-…/`.

**The state law.** Zakon o putnim ispravama Bosne i Hercegovine:

* čl. 2 st. 3: "Lični podaci u putnoj ispravi podliježu zaštiti. Kopija putne isprave može se tražiti samo u
  postupku revizije državljanstva, prestanka državljanstva i u drugim slučajevima kada je to izričito zakonom
  propisano."
* čl. 4 st. 1 and 3: the travel documents 'u smislu ovog Zakona' are those BiH issues. A foreign passport is not one.
* čl. 25b st. 1 tač. 3: a fine for whoever, contrary to čl. 2 st. 3, asks a citizen of BiH for a copy. It binds
  whoever asks, entity bodies included.

**The rulebook.** Pravilnik o dodjeljivanju identifikacionih brojeva …:

* čl. 41 st. 1: "Porezna uprava će formirati evidencije nerezidentnih fizičkih lica koji imaju otvoren račun kod
  banke, a nisu lica iz člana 16. ovog pravilnika."
* čl. 41 st. 3: "Nerezidento fizičko lice iz stava (1) ovog člana dostavlja nadležnoj organizacionoj jedinici
  Porezne uprave Obrazac EB – 506 i kopija putne isprave."
* čl. 2 tač. h): a 'nerezident' is a person whose 'prebivalište ili boravište' is not in BiH. The definition goes by
  residence, not citizenship, so a citizen of BiH who lives abroad is one.
* čl. 16 st. 1: persons who earn taxable income in the Federation, refugees and persons under subsidiary protection,
  foreigners with an approved stay.

**The collision.** A citizen of BiH living abroad, with a bank account in the Federation, no income there, and no
travel document but the BiH passport. The rulebook has the Tax Administration take a copy of it for the record; the
state law lets nobody ask for one.

**The way out in the state law.** "kada je to izričito zakonom propisano": a *zakon* must prescribe it expressly. A
rulebook is not a zakon. Searched in the corpus: the FBiH Zakon o Poreznoj upravi, under which the rulebook was
issued, says nothing of a copy of a travel document; the state law on money laundering has its obliged persons
(čl. 5: banks and others, not the Tax Administration) keep copies of identification documents. The FBiH law on foreign exchange, which governs nonresidents'
accounts, is not in the corpus and was not read. The case is kept as a
condition (`lawExpresslyPrescribes`), so a law that did prescribe it would remove the conflict
(`no_conflict_if_law_prescribes`).

**Priority.** Two legal orders and two ranks; neither text yields to the other.

**Reading.** čl. 41 st. 3 is worded as the person's duty to deliver the copy. A duty to deliver it to the office is
the office's demand for it: conduct is how the record is handled, and what is delivered under čl. 41 is asked for.
-/

namespace BihLaw.Findings.Bih1732CrossCheck

open BihLaw

/-- A person whose entry in a record or procedure is handled by a body. -/
structure Situation where
  naturalPerson : Bool
  /-- neither 'prebivalište' nor 'boravište' in BiH (rulebook čl. 2 tač. h) -/
  nonresident : Bool
  /-- has an open account with a bank (rulebook čl. 41 st. 1) -/
  bankAccount : Bool
  /-- a person of rulebook čl. 16 (taxable income, refugee, approved stay) -/
  personOfArt16 : Bool
  /-- holds a travel document of the state law (čl. 4) -/
  holdsBihDocument : Bool
  /-- holds a travel document of another state -/
  holdsForeignDocument : Bool
  /-- a procedure of revision of citizenship -/
  citizenshipRevision : Bool
  /-- a procedure of cessation of citizenship -/
  citizenshipCessation : Bool
  /-- a law expressly prescribes that a copy be asked for in this case -/
  lawExpresslyPrescribes : Bool
  deriving Repr, DecidableEq

/-- What the body asks the person to deliver. -/
structure Conduct where
  /-- form EB-506 -/
  formEB506 : Bool
  /-- a copy of the BiH travel document -/
  copyOfBihDocument : Bool
  /-- a copy of a foreign travel document -/
  copyOfForeignDocument : Bool
  deriving Repr, DecidableEq

/-- čl. 2 st. 3 of the state law: "Kopija putne isprave može se tražiti samo u postupku revizije državljanstva,
prestanka državljanstva i u drugim slučajevima kada je to izričito zakonom propisano." Conditions: a travel document
of the law, and none of the three cases. Duty: no copy of it is asked for. -/
def noCopy : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := "čl. 2 st. 3" },
    scope := fun s => s.holdsBihDocument = true ∧ s.citizenshipRevision = false ∧
      s.citizenshipCessation = false ∧ s.lawExpresslyPrescribes = false,
    deontic := .duty fun _ c => c.copyOfBihDocument = false }

/-- čl. 41 st. 3 of the rulebook with st. 1 and čl. 2 tač. h). Conditions: a natural person, nonresident, with an open
bank account, not a person of čl. 16. Duty: form EB-506 and a copy of a travel document, of either kind the person
holds. -/
def copyRequired : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o dodjeljivanju identifikacionih brojeva, registraciji i identifikaciji i evidencijama poreznih obveznika na teritoriji Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 69/17, 17/18, 32/20, 89/22, 36/24, 27/25, 79/25, 19/26, 35/26",
        article := "čl. 41 st. 3" },
    scope := fun s => s.naturalPerson = true ∧ s.nonresident = true ∧ s.bankAccount = true ∧
      s.personOfArt16 = false,
    deontic := .duty fun s c => c.formEB506 = true ∧
      ((s.holdsBihDocument = true ∧ c.copyOfBihDocument = true) ∨
        (s.holdsForeignDocument = true ∧ c.copyOfForeignDocument = true)) }

/-- A citizen of BiH living abroad, with a bank account in the Federation and no income there, whose only travel
document is the BiH passport; no citizenship procedure and no law that prescribes a copy. -/
def witness : Situation :=
  { naturalPerson := true, nonresident := true, bankAccount := true, personOfArt16 := false,
    holdsBihDocument := true, holdsForeignDocument := false,
    citizenshipRevision := false, citizenshipCessation := false, lawExpresslyPrescribes := false }

theorem collide : Collide noCopy copyRequired witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, fun e he => by cases he⟩,
    ⟨⟨rfl, rfl, rfl, rfl⟩, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h1, _, h2⟩
  have h1' : c.copyOfBihDocument = false := h1
  rcases h2 with ⟨_, h⟩ | ⟨h, _⟩
  · rw [h1'] at h; cases h
  · cases h

theorem unsettled : ¬ Settled noCopy copyRequired ∧ ¬ Settled copyRequired noCopy :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- The person of `witness` falls under čl. 41 st. 1 of the rulebook (nonresident by residence, bank account, not of
čl. 16) and the passport under čl. 2 st. 3 of the state law (a travel document of čl. 4, none of the three cases).
The rulebook demands its copy, the state law forbids asking for it. -/
theorem conflict : GenuineConflict noCopy copyRequired :=
  ⟨witness, collide, unsettled⟩

/-- Control: where a law expressly prescribes the copy there is no conflict. -/
theorem no_conflict_if_law_prescribes (s : Situation) (h : s.lawExpresslyPrescribes = true) :
    ¬ GenuineConflictAt noCopy copyRequired s := by
  intro hg
  have h' := hg.1.1.1.2.2.2
  rw [h] at h'
  cases h'

/-- Control: a person who also holds a foreign travel document can deliver a copy of that one. -/
theorem no_conflict_with_foreign_document (s : Situation) (h : s.holdsForeignDocument = true) :
    ¬ GenuineConflictAt noCopy copyRequired s :=
  fun hg => hg.1.2.2 ⟨true, false, true⟩ ⟨rfl, rfl, Or.inr ⟨h, rfl⟩⟩

end BihLaw.Findings.Bih1732CrossCheck
