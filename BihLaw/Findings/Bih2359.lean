import BihLaw.Defeasible

/-!
# BIH-2359: the Ministry's record of its consents to naturalisation: a list of data without the personal number (records rulebook 7/14 čl. 9) and the law's order that the record contain it (Zakon o državljanstvu BiH čl. 35 st. 3 with čl. 36): no conflict

Formalized in MH-1772. **Rejected.**

* Rulebook 7/14 čl. 9: 'Evidencija o predmetima saglasnosti iz člana 4. sadrži sljedeće podatke: prezime i ime, spol, datum, mjesto i država rođenja, …, broj i datum
  protokola Ministarstva i eventualne primjedbe.' No personal number, which čl. 7, 8 and 10 list for the other records ('JMB ako je određen').
* Law čl. 35 st. 3: 'Evidencije iz ovog člana i evidencije iz člana 36. sadrže jedinstveni matični broj, ako je određen.' čl. 36: the records of the consents.

**The reading.** Čl. 9 says what the record contains and does not say that it contains nothing else.
1. No word of it excludes a further datum ('samo', 'isključivo'). The Ministry knows how to write that: 'Osim podataka predviđenih ovim uputstvom u centralnu evidenciju se
   ne mogu unositi drugi podaci' (Uputstvo 27/00 čl. 2 st. 3).
2. The list itself ends with an open item, 'eventualne primjedbe'.
3. The law's order needs no bylaw to be carried out, and a bylaw is read, where its words allow, so that both apply.
So the Ministry enters the data of čl. 9 and the number (`both_honoured`). What remains is an omission, which the law fills.

**What the rejection rests on.** Were the list closed, the conflict would be genuine (`conflict_if_closed`). For that speaks that the three neighbouring lists name the number:
its absence here may be meant. An omission that is meant is still no prohibition.
-/

namespace BihLaw.Findings.Bih2359

open BihLaw

/-- A case in which the Ministry consented to a naturalisation by an entity body. -/
structure ConsentCase where
  /-- a personal number was assigned to the person ('ako je određen') -/
  numberAssigned : Bool
  deriving DecidableEq, Repr

/-- What the Ministry enters. -/
structure Entry where
  /-- all data listed in čl. 9 are entered -/
  listed : Bool
  /-- the personal number is entered -/
  number : Bool
  deriving DecidableEq, Repr

inductive ListReading where
  | open
  /-- the reading not taken: nothing but the listed data -/
  | closed
  deriving DecidableEq, Repr

/-- Rulebook čl. 9 with čl. 4 (quoted above). Every case of the record. Compliant: the listed data are entered; on the reading `closed` nothing else is. -/
def rulebook (r : ListReading) : Norm ConsentCase Entry :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := "Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 7/14", article := "čl. 9" }
    enacted := 20140129
    scope := fun _ => True
    deontic := .duty fun _ c => c.listed = true ∧ (r = .closed → c.number = false) }

/-- Law čl. 35 st. 3 with čl. 36 (quoted above). Condition: a number was assigned. Compliant: the record contains it. -/
def law : Norm ConsentCase Entry :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
        article := "čl. 35 st. 3, čl. 36" }
    scope := fun s => s.numberAssigned = true
    deontic := .duty fun _ c => c.number = true }

/-- One entry meets both in every case: the listed data and the number. -/
theorem both_honoured (s : ConsentCase) : ¬ Collide (rulebook .open) law s :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨⟨rfl, fun e => nomatch e⟩, rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict (rulebook .open) law :=
  fun ⟨s, h, _⟩ => both_honoured s h

/-- Both govern one case, so the rejection is not for want of overlap: a foreigner with permanent residence and an assigned number. -/
theorem overlap : (rulebook .open).applies ⟨true⟩ ∧ law.applies ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl⟩

/-- The reading **not** taken, that of the candidate: a closed list. -/
theorem conflict_if_closed : GenuineConflict (rulebook .closed) law := by
  refine ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨_, h1⟩, h2⟩
  have h1' := h1 rfl
  have h2' : c.number = true := h2
  rw [h2'] at h1'
  cases h1'

end BihLaw.Findings.Bih2359
