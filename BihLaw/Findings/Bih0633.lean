import BihLaw.Findings.Bih0632

/-!
# BIH-0633: the municipalities' 5% of the charge for the use of state forests: the municipality 'na čijoj teritoriji se ostvaruje prihod' (Uredba o šumama čl. 47 st. 1 tač. c) against the municipalities 'na kojima je izvršena sječa' (Naputak 44/10 point 14 st. 2)

**The Uredba.** Uredba o šumama (Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11; `corpus/`, no
official consolidated text; čl. 33 and 47 are 83/09's, unchanged).
* čl. 33 st. 1: "Korisnik državnih šuma dužan je plaćati naknadu u visini 7% od ostvarenog prihoda od drveta računajući
  cijenu drveta na panju i prihoda ostvarenog od nedrvnih šumskih proizvoda, u skladu sa odredbama člana 47. ove
  Uredbe."
* čl. 47 st. 1: "Naknada za korištenje državnih šuma iz člana 33. ove Uredbe obračunava se od prihoda od drveta
  računajući cijenu drveta na panju i prihoda ostvarenog od nedrvnih šumskih proizvoda i uplaćuje se u sljedećim
  iznosima: a) 1,0 % na poseban račun Budžeta Federacije; b) 1,0 % na poseban račun budžeta Kantona; c) 5,0 % na
  namjenski račun općine na čijoj teritoriji se ostvaruje prihod."
* čl. 47 st. 2: "Naknada iz stava 1. ovog člana uplaćuje se po ostvarenom prihodu, tromjesečno i po završnom godišnjem
  računovodstvenom izvještaju."
* čl. 22 st. 1: "Korisnik šuma i vlasnik privatnih šuma mogu uzgajati i iskorištavati nedrvne šumske proizvode …"

**The Naputak.** Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma
(Službene novine Federacije BiH 44/10; points cited as 'čl. N').
* point 10: "Obveznik uplate naknade za korištenje državnih šuma je korisnik šuma (kantonalno šumskogospodarsko
  društvo) kojem su ugovorom preneseni poslovi gospodarenja državnim šumama."
* point 11: "Mjesto nastanka obveze plaćanja naknade je općina gdje se nalazi šuma u kojoj je izvršena sječa, odnosno u
  kojoj su prikupljeni nedrvni šumski proizvodi."
* point 13: "Osnovica za obračun naknade je ostvareni prihod od drveta računajući cijenu drveta na panju i prihod
  ostvaren od nedrvnih šumskih proizvoda."
* point 14 st. 1: "Visina naknade iznosi ukupno 7 % od osnovice i uplaćuje se kako slijedi: … c) 5,0 % od osnovice na
  račune općina na kojima je ostvaren prihod."; st. 2: "Ukupna visina naknade koja se uplaćuje općinama se raspoređuje
  proporcionalno ostvarenom prihodu na području općina na kojima je izvršena sječa."

**The collision.** In one quarter a cantonal forest company earns revenue from non-wood forest products collected in
state forest in municipality A, where it fells nothing that quarter, and revenue from felling in municipality B. Under
čl. 47 st. 1 tač. c, A receives 5% of A's revenue and B 5% of B's; under point 14 st. 2 the municipal total, 5% of
both, is split among the municipalities where felling took place in proportion to their revenue: B receives all of it
and A nothing. One payment of the one charge cannot follow both keys.

Modelling choices.
* **Situation**: one quarterly payment (čl. 47 st. 2, point 12) of the charge of čl. 33 by the user of state forests
  (the payer of point 10), whose revenue (wood at the stumpage price and non-wood products, čl. 47 st. 1, point 13)
  was earned in two municipalities, A and B, with whether felling took place in each in the quarter. Revenue is in
  fening. The place where revenue from non-wood products is earned is read as the municipality where they were
  collected, as point 11 places the obligation (doubt (2) of the finding). More municipalities change nothing but
  the size of the model.
* **Model restriction, both norms alike**: felling took place in at least one of the two in the quarter (point 14
  st. 2 gives no key otherwise). Kept in both scopes so that *lex specialis* sees equal conditions.
* **Conduct**: the amounts paid to A's and to B's account (fening). The Federation's and the canton's 1% agree in both
  acts and are left out.
* **čl. 47 st. 1 tač. c**: each municipality exactly 5% of the revenue earned on its territory (exact amounts: a
  payment above them would pay more than the 7% both acts fix, point 14 st. 1 'ukupno 7 %', and is not read as
  honouring both; doubt (3)).
* **Point 14 st. 2**: the municipal total, 5% of all the revenue (st. 1 tač. c, read as the total), shared among the
  felling municipalities in proportion to the revenue earned in each: municipality X receives
  total × felled(X)/Σ felled, written without division as `100 · toX · Σ felled = 5 · (revA + revB) · felled(X)`.
  It is read literally ('na kojima je izvršena sječa'); the reading that takes it as a loose description of the
  municipalities of st. 1 tač. c, only fixing the proportional key, removes the conflict (doubt (1) of the finding):
  `no_collision_on_harmonising_reading`.
* **Dates**: as in BIH-0632 (`BihLaw.Findings.Bih0632.naputakValidity`, the Uredba's from BIH-0619), placed by the day
  of the payment; the witness pays for the third quarter of 2010 on 15. 10. 2010, in both windows.
* **Priority**: as in BIH-0632. Both `.bylaw`, different acts: *lex posterior* points to the Naputak; the decree's
  priority over the instruction issued under its čl. 46 st. 5 (the preamble; Zakon o organizaciji organa uprave u
  FBiH 35/05 čl. 66 st. 1, 67 st. 1) is given as the Uredba norm's `outranks`, so *lex superior* points to the Uredba
  and neither is settled. Čl. 46 st. 5 delegates the 'način obračunavanja, rokovi i postupak plaćanja', not the
  municipality that receives the share, which čl. 47 st. 1 tač. c fixes; no yielding clause is set.
-/

namespace BihLaw.Findings.Bih0633

open BihLaw

/-- One quarterly payment of the charge for the use of state forests. -/
structure Payment where
  /-- The payer is the user of state forests ("Korisnik državnih šuma", čl. 33 st. 1; point 10). -/
  stateForestUser : Bool
  /-- The payment is of the charge of čl. 33, for one quarter (čl. 47 st. 2; point 12). -/
  useCharge : Bool
  /-- Revenue (wood at the stumpage price and non-wood forest products) earned on the territory of A, in fening. -/
  revA : Nat
  /-- The same for B. -/
  revB : Nat
  /-- Felling took place in state forest in A in the quarter. -/
  fellingA : Bool
  /-- The same for B. -/
  fellingB : Bool
  /-- The day of the payment. -/
  paidOn : Date

/-- What A's and B's accounts receive, in fening. -/
structure Split where
  toA : Nat
  toB : Nat

/-- The revenue of a municipality counted by point 14 st. 2: its revenue if felling took place there, else nothing. -/
def felled (rev : Nat) (felling : Bool) : Nat := if felling then rev else 0

def felledA (s : Payment) : Nat := felled s.revA s.fellingA
def felledB (s : Payment) : Nat := felled s.revB s.fellingB

/-- The conditions both norms share: the user of state forests pays the charge of čl. 33 for a quarter in which
felling took place in A or B (the model restriction). -/
def modelled (s : Payment) : Prop :=
  s.stateForestUser = true ∧ s.useCharge = true ∧ (s.fellingA = true ∨ s.fellingB = true)

/-- Uredba čl. 47 st. 1 tač. c with čl. 33 st. 1 (quoted above).

Conditions encoded: the user of state forests pays the charge of čl. 33 (model restriction: felling in A or B). No
exception to čl. 33 or 47 is written elsewhere (čl. 48 st. 3 exempts the users of state forests from the other
charge). Compliant: each municipality's account receives exactly 5% of the revenue earned on its territory.

Priority: `outranks` the instruction issued under čl. 46 st. 5, as in BIH-0632. -/
def uredba : Norm Payment Split :=
  { source := Bih0632.uredbaSrc "čl. 47 st. 1 tač. c",
    enacted := 20091231,
    scope := modelled,
    outranks := fun src => src.act = Bih0632.naputakAct,
    deontic := .duty fun s c => 100 * c.toA = 5 * s.revA ∧ 100 * c.toB = 5 * s.revB }

/-- Naputak point 14 st. 2 (stored as čl. 14 st. 2), with st. 1 tač. c and points 10 and 13 (quoted above).

Conditions encoded: the payer of point 10 pays the charge for the use of state forests (model restriction: felling in
A or B). Compliant: the municipal total, 5% of the base, shared among the felling municipalities in proportion to the
revenue earned in each. -/
def naputak : Norm Payment Split :=
  { source := Bih0632.naputakSrc "čl. 14 st. 2",
    enacted := 20100729,
    scope := modelled,
    deontic := .duty fun s c =>
      100 * c.toA * (felledA s + felledB s) = 5 * (s.revA + s.revB) * felledA s ∧
      100 * c.toB * (felledA s + felledB s) = 5 * (s.revA + s.revB) * felledB s }

/-! ## Dates -/

/-- The Uredba, dated by the day of the payment (BIH-0619's dates). -/
def uredbaTime : Temporal Payment :=
  { validity := Bih0619.uredbaValidity Payment, source := Bih0632.uredbaSrc "čl. 62", time := fun s => s.paidOn }

/-- The Naputak, dated by the same day (BIH-0632's dates). -/
def naputakTime : Temporal Payment :=
  { validity := Bih0632.naputakValidity Payment, source := Bih0632.naputakSrc "čl. 54", time := fun s => s.paidOn }

/-! ## The conflict -/

/-- The witness: in the third quarter of 2010 the company earned 10.000 KM from medicinal herbs and mushrooms collected
in A, where it felled nothing, and 90.000 KM from felling in B; it pays on 15. 10. 2010. -/
def witness : Payment :=
  { stateForestUser := true, useCharge := true, revA := 1000000, revB := 9000000,
    fellingA := false, fellingB := true, paidOn := ⟨2010, 10, 15⟩ }

/-- Under čl. 47 st. 1 tač. c A receives 500 KM; under point 14 st. 2 nothing (B receives all 5.000 KM). -/
theorem collide : Collide naputak uredba witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩, ?_⟩
  intro c ⟨⟨hn, _⟩, ⟨hu, _⟩⟩
  change 100 * c.toA * (0 + 9000000) = 5 * (1000000 + 9000000) * 0 at hn
  change 100 * c.toA = 5 * 1000000 at hu
  omega

theorem superior : PrevailsBy .superior uredba naputak :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

theorem posterior : PrevailsBy .posterior naputak uredba :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Neither is settled: the Uredba prevails by no reconciling rule, and the Naputak cannot be settled while *lex
superior* points to the Uredba. -/
theorem unsettled : ¬ Settled naputak uredba ∧ ¬ Settled uredba naputak := by
  refine ⟨fun h => h.2 .superior superior, ?_⟩
  rintro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis => obtain ⟨_, _, _, t, hb, ha⟩ := hp; exact ha hb
  | posterior => obtain ⟨_, _, _, _, h⟩ := hp; exact absurd h (by decide)
  | superior => cases hr
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

theorem governs_both : uredbaTime.Governs witness ∧ naputakTime.Governs witness := by
  refine ⟨⟨?_, Or.inl ?_⟩, ⟨?_, Or.inl trivial⟩⟩
  · show (⟨2009, 12, 31⟩ : Date) ≤ witness.paidOn; decide
  · show witness.paidOn < (⟨2011, 12, 7⟩ : Date); decide
  · show (⟨2010, 7, 29⟩ : Date) ≤ witness.paidOn; decide

/-- The witness in words: a cantonal forest company, the user of state forests, pays the charge for the third quarter
of 2010 on 15. 10. 2010: 7% of 100.000 KM. 10.000 KM of the revenue came from non-wood forest products collected in
state forest in municipality A, where nothing was felled that quarter, 90.000 KM from felling in municipality B. The
Uredba pays A 500 KM and B 4.500 KM; the Naputak's point 14 st. 2 shares the 5.000 KM among the municipalities where
felling took place, so B receives 5.000 KM and A nothing. No split meets both. Both governed on the day of payment;
*lex superior* names the Uredba without settling and *lex posterior* points to the later Naputak: no reconciling rule
decides. -/
theorem conflict : GenuineConflict (naputak.dated naputakTime) (uredba.dated uredbaTime) :=
  ⟨witness, (genuineAt_dated _ _ _ _ _).2 ⟨⟨collide, unsettled⟩, governs_both.2, governs_both.1⟩⟩

/-! ## The reading that removes it -/

/-- The arithmetic of a proportional share: 5% of a total `X` times a share `20 · k` is `100 · k · X`. -/
theorem share (k X : Nat) : 100 * k * X = 5 * X * (20 * k) := by
  have h : 5 * X * (20 * k) = (5 * 20) * (k * X) := by ac_rfl
  rw [h, Nat.mul_assoc]

/-- Control: where felling took place in both municipalities the two keys agree (each 5% of its own revenue): the
conflict needs a municipality with revenue and no felling. -/
theorem no_collision_if_felling_everywhere (s : Payment) (ha : s.fellingA = true) (hb : s.fellingB = true)
    (h5a : 20 ∣ s.revA) (h5b : 20 ∣ s.revB) : ¬ Collide naputak uredba s := by
  rintro ⟨_, _, hc⟩
  obtain ⟨ka, hka⟩ := h5a
  obtain ⟨kb, hkb⟩ := h5b
  apply hc ⟨ka, kb⟩
  simp only [felledA, felledB, felled, ha, hb, ↓reduceIte]
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩
  · have := share ka (s.revA + s.revB); rw [← hka] at this; exact this
  · have := share kb (s.revA + s.revB); rw [← hkb] at this; exact this
  · show 100 * ka = 5 * s.revA; rw [hka]; omega
  · show 100 * kb = 5 * s.revB; rw [hkb]; omega

/-- Point 14 st. 2 read with st. 1 tač. c, as sharing the total among the municipalities where revenue was earned in
proportion to it: each municipality receives 5% of its own revenue, the Uredba's amounts. -/
def naputakHarmonised : Norm Payment Split :=
  { naputak with
    deontic := .duty fun s c =>
      100 * c.toA * (s.revA + s.revB) = 5 * (s.revA + s.revB) * s.revA ∧
      100 * c.toB * (s.revA + s.revB) = 5 * (s.revA + s.revB) * s.revB }

/-- On that reading nothing collides wherever the amounts are whole fening. -/
theorem no_collision_on_harmonising_reading (s : Payment) (h5a : 20 ∣ s.revA) (h5b : 20 ∣ s.revB) :
    ¬ Collide naputakHarmonised uredba s := by
  rintro ⟨_, _, hc⟩
  obtain ⟨ka, hka⟩ := h5a
  obtain ⟨kb, hkb⟩ := h5b
  apply hc ⟨ka, kb⟩
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩
  · have := share ka (s.revA + s.revB); rw [← hka] at this; exact this
  · have := share kb (s.revA + s.revB); rw [← hkb] at this; exact this
  · show 100 * ka = 5 * s.revA; rw [hka]; omega
  · show 100 * kb = 5 * s.revB; rw [hkb]; omega

end BihLaw.Findings.Bih0633
