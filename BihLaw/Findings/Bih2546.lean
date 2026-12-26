import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2546: a farmer with workers who does not register one, fined 2.000 to 20.000 KM as 'fizičko lice - poduzetnik' (FBiH law on the unified system of contributions čl. 30 st. 3) vs at most 10.000 KM for a natural person (FBiH Zakon o prekršajima čl. 22 st. 5)

Formalized in MH-1894.

**"ZJS"**: Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa, Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21.
* čl. 30 st. 1: the 'obveznik uplate doprinosa' is fined 'ako: 1) ne podnese prijave osiguranja, odjave osiguranja i prijave promjene u toku osiguranja (član
  12.); 2) unese netačne podatke u prijave …; 3) podnese prijave … po isteku propisanog roka (član 14.)'
* čl. 30 st. 3: 'Za prekršaj iz stava 1. ovog člana kaznit će se fizičko lice - poduzetnik novčanom kaznom u iznosu od 2.000,00 KM do 20.000,00 KM.'
* čl. 3 tač. 11: 'Fizičko lice - poduzetnik je lice koje obavlja djelatnost u svoje ime i za svoj račun radi sticanja dohotka'; tač. 7: 'Obveznik uplate
  doprinosa je svaki poslodavac, odnosno pravno ili fizičko lice, …'
* čl. 14 st. 1: the application for each new worker is filed at the latest the day before work starts.

**"ZP"**: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 changed čl. 18, 56, 75 and 97 only).
* čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice do 10.000,00 KM, …'; st. 6: for 'osoba koja obavlja samostalnu
  poslovnu djelatnost - obrt' up to 20.000,00 KM. St. 2 allows more in tax matters only for fines set as a multiple or a percentage; čl. 30 sets a range in KM.
* čl. 12 st. 2: penalties only 'u granicama koje određuje ovaj zakon'.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
St. 5 is worded for the legislator; through čl. 113 st. 2 it meets the power to fine (`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law"). The
other reading: `no_conflict_if_ceiling_does_not_reach`.

**The 'poduzetnik' of the ZJS is wider than the 'obrt' of the ZP.** Čl. 3 tač. 11 asks for an activity in one's own name and for one's own account to earn income.
A farmer who sells what the farm yields carries on one; the Zakon o penzijskom i invalidskom osiguranju (čl. 11 tač. e) knows workers 'kod nosioca poljoprivrednog
gazdinstva'. The Zakon o obrtu i srodnim djelatnostima (75/21) čl. 2 tač. f puts agriculture among activities 'koje se ne smatraju obrtom'. If ZP čl. 22 st. 6 took
in every independent activity, nothing would collide (`no_collision_if_every_activity`).

**The date of čl. 30 st. 3: 86/15, not 42/09.** `enacted` is the day of the act that wrote the provision. 86/15 čl. 1 replaced the words 'od 200,00 KM do 1.500,00
KM' by 'od 2.000,00 KM do 20.000,00 KM' (published 6. 11. 2015, in force the next day, its čl. 3). The amount is the very thing that collides: until 2015 the
range lay within the limit of čl. 22 st. 5. That is no change of a name (BIH-1695), which leaves the date alone. Dated by the act of 2009, the pair is settled for
the ZP (`settled_if_dated_by_first_text`).

**Priority.** *Posterior* points to the ZJS, the clause of ZP čl. 113 st. 2 to the ZP; the conditions cross (`not_special`). The rules point opposite ways, which
`docs/method/conflicts.md` keeps as a finding (BIH-1600). If the clause did not reach later laws, the ZJS would prevail (`settled_if_clause_not_prospective`).

Not used: an employer who is a natural person without any activity (a household with a helper). Whether st. 1 (5.000 to 100.000 KM) reaches such a person is doubtful.

Conduct: the amount of the fine, where one is imposed. The range is a permission: the court fixes the amount within it (ZP čl. 22 st. 3).
-/

namespace BihLaw.Findings.Bih2546

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- The offences of ZJS čl. 30 st. 1, by point. -/
inductive Offence where
  /-- tač. 1: applications for insurance, deregistrations or changes not filed -/
  | notFiled
  /-- tač. 2: wrong data in an application -/
  | wrongData
  /-- tač. 3: filed late -/
  | late
  | other
  deriving DecidableEq, Repr

/-- An offender on whom a fine is imposed. -/
structure Offender where
  naturalPerson : Bool
  /-- 'obveznik uplate doprinosa' (ZJS čl. 3 tač. 7); an employer is one -/
  payer : Bool
  /-- carries on an activity in their own name and for their own account to earn income (ZJS čl. 3 tač. 11: 'poduzetnik') -/
  independentActivity : Bool
  /-- runs a trade ('obrt') and is fined as such (ZP čl. 22 st. 6) -/
  craftsman : Bool
  offence : Offence
  deriving Repr

/-- ZJS čl. 30 st. 3 with st. 1 and čl. 3 tač. 7 and 11 (quoted above), dated `date`. Conditions: a natural person who is a 'poduzetnik' and a payer of
contributions, an offence of points 1 to 3. Allowed: 2.000 to 20.000 KM. -/
def range (date : Nat) : Norm Offender Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 30 st. 3" }
    enacted := date
    scope := fun s => s.naturalPerson = true ∧ s.payer = true ∧ s.independentActivity = true ∧ s.offence ≠ .other
    deontic := .permission fun _ f => km 2000 ≤ f ∧ f ≤ km 20000 }

/-- ZP čl. 22 st. 5 with čl. 12 st. 2 and 113 st. 2. Conditions: a natural person, not a craftsman fined as such (st. 6). Compliant: at most 10.000 KM. It
overrides contrary laws of the Federation (čl. 113 st. 2). -/
def ceiling : Norm Offender Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
        gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 5" }
    enacted := 20140814
    scope := fun s => s.naturalPerson = true ∧ s.craftsman = false
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => f ≤ km 10000 }

/-- A farmer who employs two workers and does not file their applications for insurance. -/
def farmer : Offender :=
  { naturalPerson := true, payer := true, independentActivity := true, craftsman := false, offence := .notFiled }

/-- The clause of čl. 113 st. 2 points to the ZP. -/
theorem clause_for_misdemeanour_law (date : Nat) : PrevailsBy .express ceiling (range date) :=
  Or.inr ⟨⟨rfl, rfl, by simp [range]⟩, rfl, rfl⟩

/-- *Lex posterior* points to the ZJS: its amounts are of 7. 11. 2015. -/
theorem later_amounts : PrevailsBy .posterior (range 20151107) ceiling :=
  ⟨rfl, rfl, by simp [range, ceiling], by decide, by decide⟩

/-- The rules point opposite ways, so neither norm is settled over the other. -/
theorem unsettled : ¬ Settled (range 20151107) ceiling ∧ ¬ Settled ceiling (range 20151107) :=
  ⟨fun h => h.2 .express (clause_for_misdemeanour_law _), fun h => h.2 .posterior later_amounts⟩

/-- Every 'poduzetnik' who is no craftsman, for every offence of čl. 30 st. 1. -/
theorem collide_of (date : Nat) (s : Offender) (hn : s.naturalPerson = true) (hp : s.payer = true) (ha : s.independentActivity = true)
    (ho : s.offence ≠ .other) (hc : s.craftsman = false) : Collide (range date) ceiling s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hn, hp, ha, ho⟩, Norm.applies_of_no_exceptions rfl ⟨hn, hc⟩,
    km 20000, ⟨by decide, by decide⟩, by show ¬ km 20000 ≤ km 10000; decide⟩

/-- The witness in words: a farmer with two workers does not file their applications for insurance and is fined 15.000 KM. ZJS čl. 30 st. 3 allows that
amount for a 'poduzetnik'; ZP čl. 22 st. 5 allows at most 10.000 KM for a natural person who runs no 'obrt'. -/
theorem conflict : GenuineConflict (range 20151107) ceiling :=
  ⟨farmer, collide_of _ farmer rfl rfl rfl (by decide) rfl, unsettled⟩

/-- Both laws allow 2.000 to 10.000 KM. -/
theorem shared_amounts (f : Fine) : (km 2000 ≤ f ∧ f ≤ km 20000) ∧ f ≤ km 10000 ↔ km 2000 ≤ f ∧ f ≤ km 10000 := by
  show (2000 * 100 + 0 ≤ f.val ∧ f.val ≤ 20000 * 100 + 0) ∧ f.val ≤ 10000 * 100 + 0 ↔ 2000 * 100 + 0 ≤ f.val ∧ f.val ≤ 10000 * 100 + 0
  omega

/-- Neither norm is the narrower: a craftsman with workers, and a natural person's other offence. -/
theorem not_special (date : Nat) : ¬ MoreSpecific (range date) ceiling ∧ ¬ MoreSpecific ceiling (range date) :=
  ⟨not_moreSpecific_of (t := { farmer with craftsman := true }) ⟨rfl, rfl, rfl, by decide⟩ (fun h => Bool.false_ne_true h.2.symm),
    not_moreSpecific_of (t := { farmer with offence := .other }) ⟨rfl, rfl⟩ (fun h => h.2.2.2 rfl)⟩

/-! ## Readings not taken -/

/-- Čl. 30 dated by the law of 2009 (published 6. 7. 2009, in force on the eighth day): the ZP is the later law and has the clause, so it prevails. -/
theorem settled_if_dated_by_first_text : Settled ceiling (range 20090714) := by
  refine ⟨⟨.express, rfl, clause_for_misdemeanour_law _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (not_special _).1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by simp [Rank.Above, range, ceiling])
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- Čl. 113 st. 2 not binding a later legislator. -/
def ceilingNoClause : Norm Offender Fine := { ceiling with overrides := fun _ => False }

/-- On that reading the later ZJS amounts prevail and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled (range 20151107) ceilingNoClause := by
  refine ⟨⟨.posterior, rfl, later_amounts⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (not_special _).2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by simp [Rank.Above, range, ceilingNoClause, ceiling])
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- The ceiling if it did not reach the power to fine (`reaches` false). -/
def ceilingIf (reaches : Bool) : Norm Offender Fine :=
  { ceiling with scope := fun s => ceiling.scope s ∧ reaches = true }

theorem no_conflict_if_ceiling_does_not_reach (date : Nat) : ¬ GenuineConflict (range date) (ceilingIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

/-- ZP čl. 22 st. 5 if st. 6 took every independent activity out of it, not only 'obrt'. -/
def ceilingNoActivity : Norm Offender Fine :=
  { ceiling with scope := fun s => ceiling.scope s ∧ s.independentActivity = false }

theorem no_collision_if_every_activity (date : Nat) (s : Offender) (h : s.independentActivity = true) :
    ¬ Collide (range date) ceilingNoActivity s :=
  fun hc => Bool.false_ne_true (hc.2.1.1.2.symm.trans h)

end BihLaw.Findings.Bih2546
