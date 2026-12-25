import BihLaw.Defeasible

/-!
# BIH-1840, second formalization (MH-1700): the first of several entries of one person, made by a body without competence

Written without sight of the first module. Texts read in `corpus/`: Zakon o matičnim knjigama (37/12, 80/14);
Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15) tač. 1–5, 8, 14–28, 37–71, 82–85, 194–199;
Zakon o upravnom postupku (searched for incompetence and annulment) čl. 260, 264, 265.

* **Law**, čl. 51 st. 1: "Ako se utvrdi da je određeno lice u istoj općini ili gradu upisano u matičnu knjigu dva ili više puta
  u tom slučaju organ uprave općine i grada nadležan za matične knjige po službenoj dužnosti donosi rješenje kojim će poništiti
  sve posljednje upise, a ostaviti važeći samo prvi upis koji se može ažurirati podacima iz poništenih upisa."
* **Instruction**, tač. 68 st. 2: "Ako se utvrdi da je višestruki upis izvršio nenadležni organ, u tom slučaju taj upis mora se
  poništiti, nezavisno od toga da li je prvi ili kasniji, i podaci o tom upisu moraju se dostaviti nadležnom matičaru radi
  upisa u odgovarajuću matičnu knjigu."

**The situations meet.** Tač. 67 and 68 are the procedure for a person entered 'u istu matičnu knjigu iste općine ili grada dva
ili više puta', by čl. 51 st. 1 of the law. One municipality's registrar can lack competence for an entry in his own register:
the competence is by the mother's residence (čl. 13 st. 1; tač. 18), so the municipality where the child was born is not
competent when the mother has her residence elsewhere.

**No exception in the law.** Čl. 51 has none for the first entry of a body without competence, nor has any other article of the
law a rule on such entries. Čl. 6 applies the Zakon o upravnom postupku only where the law has no rule of its own; its čl. 260
and 264 are on decisions, and a basic entry is made without one (čl. 39a st. 2). The reading not adopted, that čl. 51 supposes
competent bodies, is `no_collision_if_competence_supposed`.

**Not used.** Čl. 51 st. 2, on entries in two or more municipalities, likewise leaves only the first entry valid; the claim cites st. 1.
-/

namespace BihLaw.Findings.Bih1840CrossCheck

/-- The entries of one person, numbered from 0 in the order they were made. -/
structure Entries where
  /-- they are in one register of one municipality or city -/
  sameRegister : Bool
  count : Nat
  /-- entry `i` was made by a body without competence -/
  withoutCompetence : Nat → Bool

/-- The decision: which entries it annuls. The others stay valid. -/
structure Decision where
  annuls : Nat → Bool

/-- Tač. 68 st. 2, with tač. 67. Conditions: a person entered twice or more in the same register of the same municipality or
city; an entry among them made by a body without competence. Compliance: every such entry is annulled, first or later. -/
def annulIncompetent : Norm Entries Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Uputstvo o načinu vođenja matičnih knjiga"
        gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15"
        article := "čl. 68 st. 2" }
    enacted := 20130704
    scope := fun s => s.sameRegister = true ∧ 2 ≤ s.count ∧ ∃ i, i < s.count ∧ s.withoutCompetence i = true
    deontic := .duty fun s c => ∀ i, i < s.count → s.withoutCompetence i = true → c.annuls i = true }

/-- Čl. 51 st. 1. Conditions: a person entered twice or more in the register in the same municipality or city. No exception.
Compliance: all later entries annulled, the first left valid. -/
def keepFirst : Norm Entries Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o matičnim knjigama"
        gazette := "Službene novine Federacije BiH 37/12, 80/14"
        article := "čl. 51 st. 1" }
    enacted := 20120511
    scope := fun s => s.sameRegister = true ∧ 2 ≤ s.count
    deontic := .duty fun s c => c.annuls 0 = false ∧ ∀ i, 0 < i → i < s.count → c.annuls i = true }

/-- Neither text gives way, and the ranks differ. -/
theorem unsettled : ¬ Settled annulIncompetent keepFirst ∧ ¬ Settled keepFirst annulIncompetent :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Where both apply, they collide exactly when the first entry is one made without competence. -/
theorem collide_iff (s : Entries) (hr : s.sameRegister = true) (hn : 2 ≤ s.count) :
    Collide annulIncompetent keepFirst s ↔ s.withoutCompetence 0 = true := by
  constructor
  · intro h
    cases h0 : s.withoutCompetence 0 with
    | true => rfl
    | false =>
      refine absurd ⟨?_, rfl, ?_⟩ (h.2.2 ⟨fun i => decide (0 < i)⟩)
      · intro i _ hi
        cases i with
        | zero => rw [h0] at hi; cases hi
        | succ k => simp
      · intro i hi _
        simp [hi]
  · intro h0
    have h0n : 0 < s.count := Nat.lt_of_lt_of_le (by decide) hn
    refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hn, 0, h0n, h0⟩, Norm.applies_of_no_exceptions rfl ⟨hr, hn⟩, ?_⟩
    intro c hc
    have h1 := hc.1 0 h0n h0
    rw [hc.2.1] at h1
    cases h1

/-- A child entered twice in the register of births of the municipality where it was born. At the first entry the mother had
her residence in another municipality, so this one was not competent (čl. 13 st. 1); at the second she had moved here. -/
def witness : Entries :=
  { sameRegister := true, count := 2, withoutCompetence := fun i => i == 0 }

/-- **Tač. 68 st. 2 of the instruction against čl. 51 st. 1 of the law.** In the witness the person is entered twice in one
register of one municipality, and the first entry was made without competence. The instruction has that entry annulled; the
law leaves exactly that one valid. -/
theorem conflict : GenuineConflict annulIncompetent keepFirst :=
  ⟨witness, (collide_iff witness rfl (by decide)).2 rfl, unsettled⟩

/-! ## Controls -/

/-- If only a later entry was made without competence, both are followed by annulling the later entries. -/
theorem no_collision_if_first_competent (s : Entries) (hr : s.sameRegister = true) (hn : 2 ≤ s.count)
    (h0 : s.withoutCompetence 0 = false) : ¬ Collide annulIncompetent keepFirst s := by
  intro h
  have := (collide_iff s hr hn).1 h
  rw [h0] at this
  cases this

/-- The reading not adopted: čl. 51 st. 1 speaks only of a first entry made by a competent body. -/
theorem no_collision_if_competence_supposed (s : Entries) :
    ¬ Collide annulIncompetent
      { keepFirst with scope := fun s => (s.sameRegister = true ∧ 2 ≤ s.count) ∧ s.withoutCompetence 0 = false } s := by
  intro h
  have hs := h.2.1.1
  exact no_collision_if_first_competent s hs.1.1 hs.1.2 hs.2
    ⟨h.1, Norm.applies_of_no_exceptions rfl hs.1, h.2.2⟩

end BihLaw.Findings.Bih1840CrossCheck
