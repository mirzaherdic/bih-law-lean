import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3960 (rejected): right of use of urban building land carried over as a right to build (Brčko Zakon o registru zemljišta čl. 266 st. 2, 3) vs deleted ex officio (law 26/04 čl. 3)

Decided in MH-2777. Z = Zakon o registru zemljišta i prava na zemljištu (11/01 …; no amendment touches čl. 266); U = Zakon o upisu stvarnih prava na nekretninama u vlasništvu Brčko distrikta Bosne i Hercegovine (26/04).

* Z čl. 266 st. 2: 'Prilikom osnivanja Registra upisi prava korištenja izgrađenog gradskog građevinskog zemljišta dok na njemu postoji zgrada (trajno pravo korištenja zemljišta) po službenoj dužnosti će se provesti kao upisi prava građenja
  lica koja su bila upisana kao nosioci tog prava'; st. 3: for the temporary and the priority right of use, the holder of the right to build is whoever was entered 'u zemljišnoj knjizi koja se zatvara, odnosno u knjizi položenih ugovora'.
* U čl. 3: 'Upisi prava upravljanja, korišćenja i raspolaganja na nekretninama iz člana 2 ovog zakona, bez obzira na vrstu i oblik organizovanja titulara tih prava, brišu se po službenoj dužnosti'; čl. 2: 'na svim nekretninama, upisanim u
  zemljišnim knjigama tog suda, na kojima je do stupanja na snagu ovog zakona kao vlasništvo bila upisana općenarodna imovina, društveno vlasništvo, državno vlasništvo … ili bilo koji drugi oblik vlasništva osim privatnog'.

**The later law prevails.** The conditions cross. Z covers the entries of two books, U only property entered 'u zemljišnim knjigama'. The book of deposited contracts is another book (Z čl. 2 st. 2: it is kept 'u slučaju da nekretnina nije upisana u zemljišne knjige';
the heading of part A, čl. 6 and čl. 265 name both). U in turn covers every right of management, use or disposal on every kind of property. So *specialis* orders nothing, and U (2004) is later than Z (2001).

That 'zemljišne knjige' in U leaves out the book of deposited contracts is an inference from the terms of Z, and U does not define the words. `conflict_if_both_books` is the other reading, for which Z čl. 5 st. 2 (entries in both have the same legal effect) speaks.
-/

namespace BihLaw.Findings.Bih3960

open BihLaw

inductive Book where
  | landBook
  /-- 'knjiga položenih ugovora' -/
  | depositedContracts
  deriving DecidableEq, Repr

inductive Kind where
  /-- 'trajno pravo korištenja zemljišta' (built urban building land) -/
  | permanentUse
  /-- 'privremeno pravo korištenja zemljišta' (unbuilt) -/
  | temporaryUse
  /-- 'prvenstveno pravo korištenja zemljišta radi građenja' (unbuilt) -/
  | priorityUse
  /-- any other right of management, use or disposal -/
  | other
  deriving DecidableEq, Repr

/-- An entry of a right of management, use or disposal on property entered as social, state or other non-private ownership before U came into force. (The rights of Z čl. 266 st. 2 and 3 exist only on such land; Zakon o vlasništvu čl. 205 st. 3, 206.) -/
structure Entry where
  book : Book
  kind : Kind
  /-- the Register is being founded -/
  founding : Bool
  deriving DecidableEq, Repr

inductive Act where
  /-- the holder is entered as holder of a right to build -/
  | carriedOver
  /-- the entry is deleted and nothing entered for the holder -/
  | deleted
  deriving DecidableEq, Repr

/-- Which books U means by 'zemljišnim knjigama tog suda'. -/
inductive Reading where
  | landBookOnly
  | bothBooks
  deriving DecidableEq, Repr

def Reading.reaches : Reading → Entry → Prop
  | .landBookOnly, e => e.book = .landBook
  | .bothBooks, _ => True

/-- Z čl. 266 st. 2 and 3 (quoted above). Conditions encoded: the Register is being founded; one of the three rights; either book. In force with the Zakon o vlasništvu of the same issue, 14. 10. 2001. -/
def carryOver : Norm Entry Act :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o registru zemljišta i prava na zemljištu",
                gazette := "Službeni glasnik Brčko distrikta BiH 11/01, 1/03, 14/03, 19/07, 2/08 (čl. 161–224 repealed by 2/12)", article := "čl. 266 st. 2 i 3" }
    enacted := 20011014
    scope := fun e => e.founding = true ∧ e.kind ≠ .other
    deontic := .duty fun _ c => c = .carriedOver }

/-- U čl. 3 with čl. 2 (quoted above). Condition encoded: property entered in the books U means; the rest is in `Entry`. The day of publication was not read: the date is that of the adoption, 22. 7. 2004, which is earlier. -/
def deletion (r : Reading) : Norm Entry Act :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o upisu stvarnih prava na nekretninama u vlasništvu Brčko distrikta Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 26/04", article := "čl. 3" }
    enacted := 20040722
    scope := r.reaches
    deontic := .duty fun _ c => c = .deleted }

/-- A permanent right of use in the land book, still there when the Register is founded. -/
def witness : Entry := ⟨.landBook, .permanentUse, true⟩

/-- The two orders do collide where both reach the entry. -/
theorem collision : ∀ r, Collide carryOver (deletion r) witness := by
  intro r
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · cases r
    · rfl
    · trivial
  · intro c h
    exact Act.noConfusion (Eq.trans (Eq.symm h.1) h.2)

/-- The later law prevails: the conditions cross and no clause orders the two. -/
theorem settled : Settled (deletion .landBookOnly) carryOver := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := carryOver) (b := deletion .landBookOnly) (t := ⟨.depositedContracts, .temporaryUse, true⟩)
      ⟨rfl, by decide⟩ (fun h => Book.noConfusion h) h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩ <;> exact h

theorem not_genuine : ¬ GenuineConflict carryOver (deletion .landBookOnly) :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr settled) hg

/-- Control, the reading not taken: if U means both books, Z is the narrower and earlier rule, and nothing settles the pair. -/
theorem conflict_if_both_books : GenuineConflict carryOver (deletion .bothBooks) :=
  ⟨witness, collision _, unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ _ => trivial, ⟨.landBook, .other, true⟩, trivial, fun h => h.2 rfl⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3960
