import BihLaw.Defeasible

/-!
# BIH-4185: a juvenile's conviction for a sexual offence against a child, deleted a year after the sentence (RS juvenile justice law čl. 59 st. 1) vs kept in the Register for ever (RS law on the register of sexual offenders against children čl. 7 st. 3)

Formalized in MH-3672. Two questions no clause answers are kept as readings: whether the Register reaches juveniles, and whether čl. 11 of the juvenile law holds against a later law.

**The juvenile law** ("J", Službeni glasnik Republike Srpske 13/10, 61/13, 68/20; in force 1 January 2011, čl. 201):
* čl. 59 st. 1: 'Осуда на казну малољетничког затвора брише се из казнене евиденције у року од једне године од дана издржане, застарјеле или опроштене казне, ако за то вријеме осуђени малољетник не учини ново кривично дјело.'
* čl. 59 st. 2: 'Осуда се не може брисати док траје примјена мјере безбједности.' St. 3: no deletion where juvenile prison, or prison of over five years, was imposed in that time.
* čl. 11 (as written by 68/20, since it names gazettes of 2017 and 2018): the Krivični zakonik, two other laws 'и други прописи примјењују се ако овим законом није другачије прописано'.

**The register law** ("R", Službeni glasnik Republike Srpske 28/23; in force 31 March 2023, čl. 19):
* čl. 7 st. 3: 'Podaci iz Registra vode se trajno i ne brišu se.'
* čl. 3 st. 1: entered are 'lica koja se vode u kaznenoj evidenciji …, a koja su pravosnažno osuđena za krivična djela' listed there, among them tač. 2, 'obljuba sa djetetom mlađim od petnaest godina (član 172)'.

**One record or two.** Krivični zakonik čl. 92 st. 2: 'U okviru kaznene evidencije vodi se poseban registar'. So deletion from the criminal record reaches the Register. An inference; `no_collision_if_separate_record` is the other reading.

**Does the Register reach juveniles?** For it: R čl. 3 to 5 name persons finally convicted, without an age; J čl. 57 and 59 call the sentence an 'осуда' held in the criminal record. Against it: R čl. 6, 8 and 16 speak of serving a 'kazna zatvora',
where Krivični zakonik čl. 89 st. 4 names 'zatvora ili maloljetničkog zatvora' apart. `no_collision_if_adults_only` is that reading.

**Krivični zakonik čl. 89 st. 5** (no deletion of an offence against a child's sexual integrity) changes nothing: J čl. 11 names the code, and was written after it.
-/

namespace BihLaw.Findings.Bih4185

open BihLaw

/-- A conviction entered in the criminal record. -/
structure Conviction where
  /-- a sentence of juvenile prison; otherwise a sentence of an adult -/
  juvenilePrison : Bool
  /-- an offence of R čl. 3, 4 or 5 -/
  registerOffence : Bool
  /-- full years since the sentence was served, lapsed or was pardoned -/
  yearsSince : Nat
  /-- a new offence in that time (J čl. 59 st. 1) -/
  newOffence : Bool
  /-- a security measure still runs (J čl. 59 st. 2) -/
  securityMeasure : Bool
  /-- juvenile prison, or prison of over five years, imposed in the period for deletion (J čl. 59 st. 3) -/
  laterSentence : Bool
  deriving Repr

/-- What the keeper of the records holds on the conviction. -/
structure Keeping where
  inGeneralRecord : Bool
  inRegister : Bool
  deriving Repr

/-- Whom the Register reaches. -/
inductive Reach where
  | everyone
  | adultsOnly
  deriving Repr, DecidableEq

/-- Whether the Register is part of the criminal record. -/
inductive Record where
  | one
  | separate
  deriving Repr, DecidableEq

def juvenileSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

def registerSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
    gazette := "Službeni glasnik Republike Srpske 28/23", article }

/-- J čl. 59 st. 1 (quoted above). Conditions: juvenile prison, a year since its end, no new offence. Exceptions: st. 2 and 3. Compliant: the conviction is gone from the criminal record, the Register included if it is part of it.
`overrides`: čl. 11, read as holding against every other regulation. -/
def delete (rec : Record) : Norm Conviction Keeping :=
  { source := juvenileSource "čl. 59 st. 1"
    enacted := 20110101
    scope := fun s => s.juvenilePrison = true ∧ 1 ≤ s.yearsSince ∧ s.newOffence = false
    exceptions := [
      { source := juvenileSource "čl. 59 st. 2", holds := fun s => s.securityMeasure = true },
      { source := juvenileSource "čl. 59 st. 3", holds := fun s => s.laterSentence = true }]
    overrides := fun src => src.act ≠ "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    deontic := .duty fun _ c => c.inGeneralRecord = false ∧ (rec = .one → c.inRegister = false) }

/-- R čl. 7 st. 3 (quoted above). Conditions: a conviction for an offence of čl. 3 to 5; on `.adultsOnly`, no juvenile prison. Compliant: the data stay in the Register. -/
def keep (r : Reach) : Norm Conviction Keeping :=
  { source := registerSource "čl. 7 st. 3"
    enacted := 20230331
    scope := fun s => s.registerOffence = true ∧ (r = .adultsOnly → s.juvenilePrison = false)
    deontic := .duty fun _ c => c.inRegister = true }

/-- Juvenile prison for an offence of čl. 172, served two years ago, nothing since. -/
def witness : Conviction := ⟨true, true, 2, false, false, false⟩

theorem delete_applies (rec : Record) : (delete rec).applies witness := by
  refine ⟨⟨rfl, by decide, rfl⟩, ?_⟩
  intro e he
  simp only [delete, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => Bool.noConfusion h

theorem keep_applies : (keep .everyone).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Reach.noConfusion h⟩

/-- J čl. 11 points to the juvenile law. -/
theorem clause_for_juvenile_law : PrevailsBy .express (delete .one) (keep .everyone) :=
  Or.inr ⟨fun h => absurd h (by decide), rfl, rfl⟩

/-- *Lex posterior* points to the register law. -/
theorem later_register_law : PrevailsBy .posterior (keep .everyone) (delete .one) :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: a person committed the offence of Krivični zakonik čl. 172 st. 3 at 17 and was sentenced to juvenile prison. The sentence was served two years ago; no new offence, no security measure, no other sentence. J čl. 59 st. 1 has the
conviction deleted from the criminal record; R čl. 7 st. 3 has the data on it kept for ever in the Register, which is part of that record. The clause of the earlier law and the later date point opposite ways. -/
theorem conflict : GenuineConflict (delete .one) (keep .everyone) :=
  ⟨witness, ⟨delete_applies .one, keep_applies, fun _ ⟨hd, hk⟩ => Bool.noConfusion ((hd.2 rfl).symm.trans hk)⟩,
    fun h => h.2 .posterior later_register_law, fun h => h.2 .express clause_for_juvenile_law⟩

/-! ## Controls -/

/-- Neither rule is the special one: juveniles convicted of other offences, and adults. -/
theorem not_special : ¬ MoreSpecific (delete .one) (keep .everyone) ∧ ¬ MoreSpecific (keep .everyone) (delete .one) :=
  ⟨fun h => Bool.noConfusion (h.1 { witness with registerOffence := false } ⟨rfl, by decide, rfl⟩).1,
    fun h => Bool.noConfusion (h.1 { witness with juvenilePrison := false } ⟨rfl, fun h => Reach.noConfusion h⟩).1⟩

/-- If the Register holds only persons sentenced as adults, nothing collides. -/
theorem no_collision_if_adults_only (rec : Record) (s : Conviction) : ¬ Collide (delete rec) (keep .adultsOnly) s :=
  fun h => Bool.noConfusion (h.1.1.1.symm.trans (h.2.1.1.2 rfl))

/-- If the Register is a record of its own, the keeper deletes the conviction from the criminal record and keeps it in the Register. -/
theorem no_collision_if_separate_record (r : Reach) (s : Conviction) : ¬ Collide (delete .separate) (keep r) s :=
  fun h => h.2.2 ⟨false, true⟩ ⟨⟨rfl, fun h => Record.noConfusion h⟩, rfl⟩

/-- The other reading of čl. 11: it orders the laws it found in force and does not bind a later legislator. -/
def deleteNoClause : Norm Conviction Keeping := { delete .one with overrides := fun _ => False }

/-- Then the later register law prevails and the pair is no defect. -/
theorem settled_if_clause_not_prospective : Settled (keep .everyone) deleteNoClause := by
  refine ⟨⟨.posterior, rfl, later_register_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih4185
