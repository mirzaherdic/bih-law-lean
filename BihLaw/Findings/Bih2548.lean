import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2548 (rejected): responsible person of an employer that does not file the application for a volunteer insured against injury at work, 500 to 2.000 KM (FBiH Zakon o penzijskom i invalidskom osiguranju čl. 138 st. 2 with čl. 18) vs 3.000 to 20.000 KM (FBiH law on the unified system of contributions čl. 30 st. 2)

Formalized in MH-1894.

**"ZPIO"**: Zakon o penzijskom i invalidskom osiguranju, Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26 (13/18 published 21. 2. 2018, in force on the
eighth day, čl. 153: 1. 3. 2018).
* čl. 138 st. 1: 'Novčanom kaznom od 2.000 KM do 10.000 KM kazniće se za prekršaj: a) poslodavac ako postupa suprotno odredbama ovog zakona, …' St. 2: 'Za prekršaj iz
  stava (1) tačka a) ovog člana, novčanom kaznom od 500 KM do 2.000 KM, kazniće se i odgovorno lice poslodavca.'
* čl. 18: 'Radi sticanja statusa osiguranika za lice iz člana 17. ovog zakona, obaveznik uplate doprinosa obavezan je da u Jedinstveni sistem dostavi prijavu lica koje se
  nalazi u tim okolnostima.' Čl. 17 tač. f: 'za vrijeme rada kod poslodavca bez zasnivanja radnog odnosa (volonterski rad), …'

**"ZJS"**: Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa, Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21.
* čl. 30 st. 1: the 'obveznik uplate doprinosa' is fined 'ako: 1) ne podnese prijave osiguranja, odjave osiguranja i prijave promjene u toku osiguranja (član 12.); 2) unese
  netačne podatke …; 3) podnese prijave … po isteku propisanog roka'. St. 2: 'Za prekršaj iz stava 1. ovog člana kaznit će se odgovorno lice u pravnom licu novčanom kaznom
  u iznosu od 3.000,00 KM do 20.000,00 KM.' Amounts from 86/15 (in force 7. 11. 2015); 96/21 changed čl. 3 only.

**One misdemeanour.** Both fine the same person for the same omission, the application not filed in the unified system. ZPIO čl. 18 and ZJS čl. 12 and 14 lay down one duty in two laws of one
body (`docs/method/conflicts.md`, "Two fine ranges for one act"), so both ranges bound the one fine, and they do not meet (`collide`).

**Why it is no defect: the later law prevails** (`settled`).
* *Posterior* points to the ZPIO: 2018 against 2015.
* *Specialis* points to neither: čl. 138 also reaches every other breach of the ZPIO, čl. 30 also the applications for ordinary employees, late and wrong ones, and payers who
  are no employers (`not_special`).
* No clause on priority in either.

**The blanket wording of čl. 138.** It may be said that čl. 30 names this omission and čl. 138 only 'postupa suprotno odredbama ovog zakona', so that the older rule is the special one. But čl. 138
does nothing without the duty it punishes, here čl. 18, which names the omission as closely as čl. 30 does, and for a narrower circle of persons. Compared for this one omission on both sides, the
two are equally narrow and the later still prevails (`settled_same_omission`). Only by cutting čl. 30 down to it and leaving čl. 138 whole would *specialis* point back
(`unsettled_if_only_one_side_cut`); a comparison has to cut both alike (MH-1247).
-/

namespace BihLaw.Findings.Bih2548

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- What the legal person did wrong. -/
inductive Breach where
  /-- the application for a person of ZPIO čl. 17 (a volunteer, a pupil in practice) not filed: ZPIO čl. 18, ZJS čl. 12 -/
  | circumstanceApplication
  /-- another application of ZJS čl. 12 not filed -/
  | otherApplication
  /-- an application filed late or with wrong data (ZJS čl. 30 st. 1 tač. 2, 3) -/
  | lateOrWrong
  /-- another breach of the ZPIO -/
  | otherPension
  deriving DecidableEq, Repr

/-- The responsible person of a legal person that broke the law. -/
structure Case where
  /-- the legal person is a 'poslodavac' -/
  employer : Bool
  /-- the legal person is an 'obveznik uplate doprinosa' -/
  payer : Bool
  breach : Breach
  deriving Repr

/-- ZPIO čl. 138 st. 2 with st. 1 tač. a and čl. 18 (quoted above). Conditions: the responsible person of an employer that acts against the ZPIO; the duty of čl. 18 binds the payer.
Whether it also reaches the breaches of the ZJS alone is not asked: they are not of the ZPIO. Compliant: a fine of 500 to 2.000 KM. -/
def pension : Norm Case Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
        gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article := "čl. 138 st. 2" }
    enacted := 20180301
    scope := fun s => s.employer = true ∧ ((s.breach = .circumstanceApplication ∧ s.payer = true) ∨ s.breach = .otherPension)
    deontic := within (fun _ => km 500) (fun _ => km 2000) }

/-- ZJS čl. 30 st. 2 with st. 1 (quoted above). Conditions: the responsible person of a legal person that is a payer of contributions and did not file an application, or filed it late or
with wrong data. Compliant: a fine of 3.000 to 20.000 KM. -/
def contributions : Norm Case Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 30 st. 2" }
    enacted := 20151107
    scope := fun s => s.payer = true ∧ s.breach ≠ .otherPension
    deontic := within (fun _ => km 3000) (fun _ => km 20000) }

/-- The director of a company that takes a volunteer and does not file the application. -/
def director : Case := { employer := true, payer := true, breach := .circumstanceApplication }

/-- The ranges do collide: at most 2.000 KM, at least 3.000 KM. -/
theorem collide : Collide pension contributions director :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    (clash_within_iff _ _ _ _ _).2 (Or.inl (by decide))⟩

/-- Neither is the narrower: another breach of the ZPIO; the application for an ordinary employee. -/
theorem not_special : ¬ MoreSpecific pension contributions ∧ ¬ MoreSpecific contributions pension :=
  ⟨not_moreSpecific_of (t := { director with breach := .otherPension }) ⟨rfl, Or.inr rfl⟩ (fun h => h.2 rfl),
    not_moreSpecific_of (t := { director with breach := .otherApplication }) ⟨rfl, by decide⟩
      (fun h => h.2.elim (fun e => Breach.noConfusion e.1) (fun e => Breach.noConfusion e))⟩

/-- A norm with the source, date and clauses of `pension` and one with those of `contributions`: the later prevails when the older is not strictly narrower. -/
theorem settled_of (p q : Case → Prop) (h : ¬ MoreSpecific { contributions with scope := q } { pension with scope := p }) :
    Settled { pension with scope := p } { contributions with scope := q } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [pension, contributions], (by decide : 0 < 20151107), (by decide : 20151107 < 20180301)⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact h hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ 20180301 < 20151107)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by simp [Rank.Above, pension, contributions])
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- The later pension law prevails. -/
theorem settled : Settled pension contributions := settled_of _ _ not_special.2

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict pension contributions :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The one omission both punish, of an employer that is the payer. -/
def SameOmission (s : Case) : Prop := s.employer = true ∧ s.payer = true ∧ s.breach = .circumstanceApplication

/-- Both sides cut down to that omission: equally narrow, and the later prevails. -/
theorem settled_same_omission : Settled { pension with scope := SameOmission } { contributions with scope := SameOmission } :=
  settled_of _ _ fun h => h.2.elim fun _ ht => ht.2 ht.1

/-- Only čl. 30 cut down to it, čl. 138 left whole: *specialis* would point back to the older law. -/
theorem unsettled_if_only_one_side_cut :
    ¬ Settled { contributions with scope := SameOmission } pension ∧ ¬ Settled pension { contributions with scope := SameOmission } := by
  refine unsettled_specialis_posterior
    ⟨rfl, rfl, fun t ht => ⟨ht.1, Or.inl ⟨ht.2.2, ht.2.1⟩⟩, { director with breach := .otherPension }, ⟨rfl, Or.inr rfl⟩, fun h => Breach.noConfusion h.2.2⟩
    ⟨rfl, rfl, by simp [pension, contributions], (by decide : 0 < 20151107), (by decide : 20151107 < 20180301)⟩

end BihLaw.Findings.Bih2548
