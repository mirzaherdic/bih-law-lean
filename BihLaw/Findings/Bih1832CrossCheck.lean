import BihLaw.Defeasible

/-!
# BIH-1832, cross-check (MH-1697): annual leave at exactly five years of working experience

Second formalization, written without reading `BihLaw.Findings.Bih1832` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1697 and the act in `corpus/fbih/`.

Zakon o policijskim službenicima FBiH (27/05, 70/08, 44/11, 13/18) čl. 101 st. 2: "Godišnji odmor na koji policijski
službenici imaju pravo određen je kako slijedi u tabeli: Godine radnog iskustva | Radni dani / od 6 mjeseci do 3 godine |
18 / od 3 do 5 godina | 20 / od 5 do 7 godina | 22 / od 7 do 10 godina | 23 / od 10 do 12 godina | 24 / od 12 do 15
godina | 25 / od 15 do 20 godina | 27 / od 20 do 25 godina | 29 / preko 25 godina | 30".

**Both ends belong to a row.** 'Od … do …' includes its ends, and the table itself needs that: its last row starts
'preko 25 godina', so 25 years belong to 'od 20 do 25 godina', the upper end included; and its first row starts at six
months, the lower end included. A row read without its upper end would leave 25 years with no leave at all
(`upper_end_excluded_leaves_gap`).

**One number.** St. 2 fixes the leave ('određen je kako slijedi'), within the 18 to 30 days of st. 1; the length for the
next year is set in advance (st. 6: "Trajanje i raspored godišnjih odmora za narednu godinu utvrđuju se prije kraja tekuće
godine."). The two reward days of st. 4 are 'dodatna slobodna radna dana', not leave of the table. The labour law's rule
for the more favourable right (Zakon o radu čl. 19 st. 3, applied through čl. 97) chooses between that law, a collective
agreement, a rulebook and a contract, not between two rows of one table.

**Exactly five years.** The act does not say on which day, or in what unit, the experience is taken. In completed years
the case is every officer with five completed years; counted in days it is the one whose leave is set on the day the five
years are completed. Months are used here; both counts contain the witness.
-/

namespace BihLaw.Findings.Bih1832CrossCheck

open BihLaw

/-- A federal employee whose annual leave for a year is being set. -/
structure Officer where
  /-- a police officer the act applies to: employed in the Federal Police Administration (čl. 2 st. 1), or in another
  body so far as its law says so (čl. 2 st. 2) -/
  policeOfficer : Bool
  /-- 'radno iskustvo', in months -/
  months : Nat
  deriving Repr, DecidableEq

/-- A row of the table: from `lo` to `hi` months of experience, `days` working days. -/
structure Row where
  lo : Nat
  hi : Nat
  days : Nat
  deriving Repr, DecidableEq

/-- The rows with two ends; 'preko 25 godina | 30' starts after the last. -/
def rows : List Row :=
  [⟨6, 36, 18⟩, ⟨36, 60, 20⟩, ⟨60, 84, 22⟩, ⟨84, 120, 23⟩, ⟨120, 144, 24⟩, ⟨144, 180, 25⟩, ⟨180, 240, 27⟩, ⟨240, 300, 29⟩]

def Row.Covers (r : Row) (months : Nat) : Prop := r.lo ≤ months ∧ months ≤ r.hi

/-- A row as a norm: a police officer whose experience lies in the row, ends included, gets exactly its days. -/
def Row.norm (r : Row) : Norm Officer Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o policijskim službenicima Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 27/05, 70/08, 44/11, 13/18"
        article := "čl. 101 st. 2" }
    enacted := 20050505
    scope := fun o => o.policeOfficer = true ∧ r.Covers o.months
    deontic := .duty fun _ days => days = r.days }

/-- "od 3 do 5 godina | 20" -/
def threeToFive : Row := ⟨36, 60, 20⟩

/-- "od 5 do 7 godina | 22" -/
def fiveToSeven : Row := ⟨60, 84, 22⟩

/-- Two rows that meet in one end and give different days are a genuine conflict there: rows of one act, neither narrower
than the other. -/
theorem conflict_of_shared_end {a b : Row} (ha : a.lo < a.hi) (hab : a.hi = b.lo) (hb : b.lo < b.hi)
    (hd : a.days ≠ b.days) : GenuineConflict a.norm b.norm := by
  refine ⟨⟨true, a.hi⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_of_lt ha, Nat.le_refl _⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_of_eq (Eq.symm hab), hab ▸ Nat.le_of_lt hb⟩,
    fun _ hc => hd (Eq.trans (Eq.symm hc.1) hc.2)⟩, ?_⟩
  refine unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, a.lo⟩) ⟨rfl, Nat.le_refl _, Nat.le_of_lt ha⟩ ?_)
    (not_moreSpecific_of (t := ⟨true, b.hi⟩) ⟨rfl, Nat.le_of_lt hb, Nat.le_refl _⟩ ?_)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    have : b.lo ≤ a.lo := h.2.1
    omega
  · intro h
    have : b.hi ≤ a.hi := h.2.2
    omega

/-- **The conflict.** A police officer with exactly five years (60 months) of experience is in the row 'od 3 do 5 godina'
(20 working days) and in the row 'od 5 do 7 godina' (22): no number of days is both. -/
theorem conflict : GenuineConflict threeToFive.norm fiveToSeven.norm :=
  conflict_of_shared_end (by decide) rfl (by decide) (by decide)

/-- The rows are those of the table. -/
theorem rows_of_table : threeToFive ∈ rows ∧ fiveToSeven ∈ rows := by decide

/-- The same at each shared end: 3, 5, 7, 10, 12, 15 and 20 years. -/
theorem conflict_at_every_shared_end :
    ∀ p ∈ rows.zip rows.tail, GenuineConflict p.1.norm p.2.norm := by
  intro p hp
  have h : ∀ p ∈ rows.zip rows.tail,
      p.1.lo < p.1.hi ∧ p.1.hi = p.2.lo ∧ p.2.lo < p.2.hi ∧ p.1.days ≠ p.2.days := by decide
  obtain ⟨h1, h2, h3, h4⟩ := h p hp
  exact conflict_of_shared_end h1 h2 h3 h4

/-! ## The readings not taken -/

/-- If a row ended before its upper end ('do' exclusive), 25 years would be in no row: not in these, and not 'preko 25'. -/
theorem upper_end_excluded_leaves_gap :
    (∀ r ∈ rows, ¬ (r.lo ≤ 300 ∧ 300 < r.hi)) ∧ ¬ (300 < 300) := by decide

/-- That reading would remove the collision of the two rows. -/
theorem upper_end_excluded_no_overlap (m : Nat) :
    ¬ ((threeToFive.lo ≤ m ∧ m < threeToFive.hi) ∧ (fiveToSeven.lo ≤ m ∧ m < fiveToSeven.hi)) := by
  simp only [threeToFive, fiveToSeven]
  omega

end BihLaw.Findings.Bih1832CrossCheck
